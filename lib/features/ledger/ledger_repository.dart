import 'package:drift/drift.dart';
import 'package:sayin/core/database/app_database.dart';
import 'package:sayin/core/database/enums.dart';
import 'package:sayin/core/database/local_id.dart';
import 'package:sayin/core/error/ledger_exception.dart';
import 'package:sayin/core/formatting/dates.dart';
import 'package:sayin/core/formatting/validators.dart';
import 'package:sayin/core/models/ledger_models.dart';

/// All ledger writes go through here so a sale and its credit line
/// commit together and cannot leave a negative balance.
class LedgerRepository {
  LedgerRepository(this.db);

  final AppDatabase db;

  Future<void> updateShopName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed.length > 80) {
      throw const LedgerException(LedgerError.nameRequired);
    }
    await db.shopDao.updateName(trimmed);
  }

  Future<void> updateLocale(String code) {
    return db.shopDao.updateLocale(code == 'en' ? 'en' : 'my');
  }

  Future<void> updateCustomer({
    required int id,
    required String name,
    required String phone,
  }) async {
    final trimmedName = name.trim();
    final trimmedPhone = phone.trim();
    if (trimmedName.isEmpty || trimmedName.length > 80) {
      throw const LedgerException(LedgerError.nameRequired);
    }
    if (!isPlausiblePhone(trimmedPhone)) {
      throw const LedgerException(LedgerError.invalidPhone);
    }
    final existing = await db.customersDao.findActive(id);
    if (existing == null) {
      throw const LedgerException(LedgerError.notFound);
    }
    await db.customersDao.updateContact(
      id: id,
      name: trimmedName,
      phone: trimmedPhone,
    );
  }

  Future<void> deleteCustomer(int id) {
    return db.transaction(() async {
      final balance = await db.creditDao.balanceFor(id);
      final entries = await db.transactionsDao.countActiveForCustomer(id);
      if (balance != 0 || entries > 0) {
        throw const LedgerException(LedgerError.customerNotDeletable);
      }
      await db.customersDao.softDelete(id, DateTime.now());
    });
  }

  Future<int> saveEntry(EntryDraft draft) {
    return db.transaction(() => _save(draft));
  }

  Future<void> deleteEntry(int id) {
    return db.transaction(() => _delete(id));
  }

  /// Marks the local outbox as synced. A future upload worker calls this
  /// after the server accepts the pending rows.
  Future<void> markAllSynced() {
    return db.transaction(() async {
      await db.shopDao.markSynced();
      await db.customersDao.markSynced();
      await db.transactionsDao.markSynced();
      await db.creditDao.markSynced();
    });
  }

  Future<int> _save(EntryDraft draft) async {
    if (draft.amount <= 0 || draft.amount > maxKyats) {
      throw const LedgerException(LedgerError.invalidAmount);
    }

    final existing = draft.id == null
        ? null
        : await db.transactionsDao.findActive(draft.id!);
    if (draft.id != null && existing == null) {
      throw const LedgerException(LedgerError.notFound);
    }

    final type = existing?.entryType ?? draft.type;
    final channel = draft.channel;
    if (type != EntryType.sale && channel == PaymentChannel.credit) {
      throw const LedgerException(LedgerError.creditNotAllowed);
    }

    final occurredAt = _occurredAt(
      draft.occurredAt,
      previous: existing?.occurredAt,
    );
    final note = _note(draft.note);
    final category = type == EntryType.repayment
        ? TxCategory.repayment
        : draft.category;

    final int? customerId;
    if (type == EntryType.repayment ||
        (type == EntryType.sale && channel == PaymentChannel.credit)) {
      customerId = await _resolveCustomer(
        requestedId: draft.customerId,
        name: draft.newCustomerName,
        phone: draft.newCustomerPhone,
        fallbackId: existing?.customerId,
      );
    } else {
      customerId = null;
    }

    if (existing != null &&
        existing.entryType == EntryType.sale &&
        existing.channel == PaymentChannel.credit &&
        existing.customerId != null) {
      final sameCustomer =
          channel == PaymentChannel.credit && customerId == existing.customerId;
      await _ensureProjected(
        customerId: existing.customerId!,
        remove: existing.amount,
        add: sameCustomer ? draft.amount : 0,
      );
    }

    if (type == EntryType.repayment && customerId != null) {
      final balance = await db.creditDao.balanceFor(customerId);
      final alreadyCounted = existing?.entryType == EntryType.repayment
          ? existing!.amount
          : 0;
      if (draft.amount > balance + alreadyCounted) {
        throw const LedgerException(LedgerError.paymentExceedsBalance);
      }
    }

    final now = DateTime.now();
    final int transactionId;
    if (existing == null) {
      transactionId = await db.transactionsDao.insertEntry(
        TransactionsCompanion.insert(
          localId: createLocalId(),
          entryType: type,
          amount: draft.amount,
          paymentChannel: channel,
          category: category,
          note: Value(note),
          customerId: Value(customerId),
          occurredAt: occurredAt,
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
        ),
      );
    } else {
      transactionId = existing.id;
      await db.transactionsDao.updateEntry(
        existing.id,
        TransactionsCompanion(
          entryType: Value(type),
          amount: Value(draft.amount),
          paymentChannel: Value(channel),
          category: Value(category),
          note: Value(note),
          customerId: Value(customerId),
          occurredAt: Value(occurredAt),
          updatedAt: Value(now),
          syncStatus: const Value(SyncStatus.pending),
        ),
      );
    }

    await _syncCredit(
      transactionId: transactionId,
      customerId: customerId,
      type: type,
      channel: channel,
      amount: draft.amount,
      note: note,
      occurredAt: occurredAt,
      dueDate: channel == PaymentChannel.credit ? draft.dueDate : null,
      now: now,
    );
    return transactionId;
  }

  Future<void> _delete(int id) async {
    final existing = await db.transactionsDao.findActive(id);
    if (existing == null) {
      throw const LedgerException(LedgerError.notFound);
    }
    if (existing.channel == PaymentChannel.credit &&
        existing.customerId != null) {
      await _ensureProjected(
        customerId: existing.customerId!,
        remove: existing.amount,
        add: 0,
      );
    }
    final now = DateTime.now();
    await db.transactionsDao.softDelete(id, now);
    await db.creditDao.softDeleteByTransaction(id, now);
  }

  Future<int> _resolveCustomer({
    required int? requestedId,
    required String? name,
    required String? phone,
    required int? fallbackId,
  }) async {
    if (requestedId != null) {
      final found = await db.customersDao.findActive(requestedId);
      if (found == null) {
        throw const LedgerException(LedgerError.customerRequired);
      }
      return requestedId;
    }

    final trimmedName = name?.trim() ?? '';
    if (trimmedName.isEmpty && fallbackId != null) {
      final found = await db.customersDao.findActive(fallbackId);
      if (found == null) {
        throw const LedgerException(LedgerError.customerRequired);
      }
      return fallbackId;
    }
    if (trimmedName.isEmpty || trimmedName.length > 80) {
      throw const LedgerException(LedgerError.nameRequired);
    }
    final trimmedPhone = phone?.trim() ?? '';
    if (!isPlausiblePhone(trimmedPhone)) {
      throw const LedgerException(LedgerError.invalidPhone);
    }
    return db.customersDao.insertCustomer(
      name: trimmedName,
      phone: trimmedPhone,
    );
  }

  Future<void> _ensureProjected({
    required int customerId,
    required int remove,
    required int add,
  }) async {
    final balance = await db.creditDao.balanceFor(customerId);
    if (balance - remove + add < 0) {
      throw const LedgerException(LedgerError.creditBelowPayments);
    }
  }

  Future<void> _syncCredit({
    required int transactionId,
    required int? customerId,
    required EntryType type,
    required PaymentChannel channel,
    required int amount,
    required String? note,
    required DateTime occurredAt,
    required DateTime? dueDate,
    required DateTime now,
  }) async {
    final existing = await db.creditDao.findActiveByTransaction(transactionId);
    final direction = switch (type) {
      EntryType.sale when channel == PaymentChannel.credit =>
        CreditDirection.given,
      EntryType.repayment => CreditDirection.repayment,
      _ => null,
    };

    if (direction == null || customerId == null) {
      if (existing != null) {
        await db.creditDao.softDelete(existing.id, now);
      }
      return;
    }

    if (existing == null) {
      await db.creditDao.insertEntry(
        CreditEntriesCompanion.insert(
          localId: createLocalId(),
          customerId: customerId,
          transactionId: Value(transactionId),
          direction: direction,
          amount: amount,
          note: Value(note),
          occurredAt: occurredAt,
          dueDate: Value(dueDate),
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
        ),
      );
      return;
    }

    await db.creditDao.updateEntry(
      existing.id,
      CreditEntriesCompanion(
        customerId: Value(customerId),
        direction: Value(direction),
        amount: Value(amount),
        note: Value(note),
        occurredAt: Value(occurredAt),
        dueDate: Value(dueDate),
        updatedAt: Value(now),
        syncStatus: const Value(SyncStatus.pending),
      ),
    );
  }

  DateTime _occurredAt(DateTime input, {DateTime? previous}) {
    final day = dateOnly(input);
    final today = dateOnly(DateTime.now());
    if (day.isAfter(today)) {
      throw const LedgerException(LedgerError.futureDate);
    }
    if (previous != null && dateOnly(previous) == day) return previous;
    if (day == today) return DateTime.now();
    return DateTime(day.year, day.month, day.day, 12);
  }

  String? _note(String? note) {
    final trimmed = note?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (trimmed.length <= 200) return trimmed;
    return trimmed.substring(0, 200);
  }
}

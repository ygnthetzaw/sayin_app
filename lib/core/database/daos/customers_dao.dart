part of '../app_database.dart';

@DriftAccessor(tables: [Customers, CreditEntries, Transactions])
class CustomersDao extends DatabaseAccessor<AppDatabase>
    with _$CustomersDaoMixin {
  CustomersDao(super.db);

  Stream<List<CustomerSummary>> watchSummaries() {
    return customSelect(
      '''
      SELECT
        c.id,
        c.name,
        c.phone,
        COALESCE(SUM(CASE WHEN e.direction = 'given' THEN e.amount ELSE 0 END), 0)
          - COALESCE(SUM(CASE WHEN e.direction = 'repayment' THEN e.amount ELSE 0 END), 0)
          AS balance,
        MIN(CASE WHEN e.direction = 'given' THEN e.occurred_at END) AS oldest_credit,
        MIN(CASE WHEN e.direction = 'given' AND e.due_date IS NOT NULL THEN e.due_date END)
          AS oldest_due
      FROM customers c
      LEFT JOIN credit_entries e
        ON e.customer_id = c.id AND e.deleted_at IS NULL
      WHERE c.deleted_at IS NULL
      GROUP BY c.id, c.name, c.phone
      ''',
      readsFrom: {customers, creditEntries},
    ).watch().map((rows) => rows.map(_summary).toList());
  }

  Stream<CustomerDetail?> watchDetail(int id) {
    return customSelect(
      '''
      SELECT
        c.id AS customer_id,
        c.name,
        c.phone,
        e.id AS entry_id,
        e.transaction_id,
        e.direction,
        e.amount,
        e.note AS entry_note,
        e.occurred_at,
        e.due_date,
        t.payment_channel
      FROM customers c
      LEFT JOIN credit_entries e
        ON e.customer_id = c.id AND e.deleted_at IS NULL
      LEFT JOIN transactions t ON t.id = e.transaction_id
      WHERE c.id = ? AND c.deleted_at IS NULL
      ORDER BY e.occurred_at DESC, e.id DESC
      ''',
      variables: [Variable.withInt(id)],
      readsFrom: {customers, creditEntries, transactions},
    ).watch().map((rows) {
      if (rows.isEmpty) return null;
      return _detail(rows);
    });
  }

  Future<Customer?> findActive(int id) {
    return (select(customers)..where(
          (row) => row.id.equals(id) & row.deletedAt.isNull(),
        ))
        .getSingleOrNull();
  }

  Future<int> insertCustomer({
    required String name,
    required String phone,
  }) async {
    final now = DateTime.now();
    final row = await into(customers).insertReturning(
      CustomersCompanion.insert(
        localId: createLocalId(),
        name: name,
        phone: Value(phone),
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.pending,
      ),
    );
    return row.id;
  }

  Future<void> updateContact({
    required int id,
    required String name,
    required String phone,
  }) {
    return (update(customers)..where((row) => row.id.equals(id))).write(
      CustomersCompanion(
        name: Value(name),
        phone: Value(phone),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value(SyncStatus.pending),
      ),
    );
  }

  Future<void> softDelete(int id, DateTime now) {
    return (update(customers)..where((row) => row.id.equals(id))).write(
      CustomersCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        syncStatus: const Value(SyncStatus.pending),
      ),
    );
  }

  Future<void> markSynced() {
    return (update(customers)..where(
          (row) => row.syncStatus.equals(SyncStatus.pending.name),
        ))
        .write(const CustomersCompanion(syncStatus: Value(SyncStatus.synced)));
  }

  CustomerSummary _summary(QueryRow row) {
    return CustomerSummary(
      id: row.read<int>('id'),
      name: row.read<String>('name'),
      phone: row.readNullable<String>('phone'),
      balance: row.read<int>('balance'),
      oldestCreditAt: row.readNullable<DateTime>('oldest_credit'),
      oldestDueAt: row.readNullable<DateTime>('oldest_due'),
    );
  }

  CustomerDetail _detail(List<QueryRow> rows) {
    final first = rows.first;
    var given = 0;
    var repaid = 0;
    DateTime? oldestCredit;
    DateTime? oldestDue;
    final history = <CreditHistoryItem>[];

    for (final row in rows) {
      final entryId = row.readNullable<int>('entry_id');
      if (entryId == null) continue;
      final direction = CreditDirection.values.byName(
        row.read<String>('direction'),
      );
      final amount = row.read<int>('amount');
      final occurredAt = row.read<DateTime>('occurred_at');
      final dueDate = row.readNullable<DateTime>('due_date');
      if (direction == CreditDirection.given) {
        given += amount;
        if (oldestCredit == null || occurredAt.isBefore(oldestCredit)) {
          oldestCredit = occurredAt;
        }
        if (dueDate != null &&
            (oldestDue == null || dueDate.isBefore(oldestDue))) {
          oldestDue = dueDate;
        }
      } else {
        repaid += amount;
      }
      final channelName = row.readNullable<String>('payment_channel');
      history.add(
        CreditHistoryItem(
          id: entryId,
          transactionId: row.readNullable<int>('transaction_id'),
          direction: direction,
          amount: amount,
          note: row.readNullable<String>('entry_note'),
          occurredAt: occurredAt,
          dueDate: dueDate,
          channel: channelName == null
              ? null
              : PaymentChannel.values.byName(channelName),
        ),
      );
    }

    return CustomerDetail(
      customer: CustomerSummary(
        id: first.read<int>('customer_id'),
        name: first.read<String>('name'),
        phone: first.readNullable<String>('phone'),
        balance: given - repaid,
        oldestCreditAt: oldestCredit,
        oldestDueAt: oldestDue,
      ),
      history: history,
    );
  }
}

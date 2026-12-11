import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayin/core/database/app_database.dart';
import 'package:sayin/core/database/enums.dart';
import 'package:sayin/core/error/ledger_exception.dart';
import 'package:sayin/core/models/ledger_models.dart';
import 'package:sayin/features/ledger/ledger_repository.dart';

void main() {
  late AppDatabase database;
  late LedgerRepository ledger;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    await database.shopDao.ensureDefault();
    ledger = LedgerRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('credit sale, partial repayment, and overpay stay consistent', () async {
    await ledger.saveEntry(
      EntryDraft(
        type: EntryType.sale,
        amount: 15000,
        channel: PaymentChannel.credit,
        category: TxCategory.generalSale,
        occurredAt: DateTime.now(),
        newCustomerName: 'Ko Mg',
        newCustomerPhone: '09123456789',
      ),
    );

    final afterSale = await database.customersDao.watchSummaries().first;
    expect(afterSale, hasLength(1));
    expect(afterSale.single.balance, 15000);
    final customerId = afterSale.single.id;

    final dashboard = await database.transactionsDao
        .watchDashboard(DateTime.now())
        .first;
    expect(dashboard.todaySales, 15000);
    expect(dashboard.moneyIn, 0);
    expect(dashboard.netCash, 0);
    expect(dashboard.outstandingCredit, 15000);
    expect(dashboard.pendingSyncCount, greaterThan(0));

    await ledger.saveEntry(
      EntryDraft(
        type: EntryType.repayment,
        amount: 5000,
        channel: PaymentChannel.kbzPay,
        category: TxCategory.repayment,
        occurredAt: DateTime.now(),
        customerId: customerId,
      ),
    );

    final afterPay = await database.creditDao.balanceFor(customerId);
    expect(afterPay, 10000);

    final cash = await database.transactionsDao.watchDashboard(DateTime.now()).first;
    expect(cash.todaySales, 15000);
    expect(cash.moneyIn, 5000);
    expect(cash.kbzIn, 5000);
    expect(cash.netCash, 5000);
    expect(cash.outstandingCredit, 10000);

    await expectLater(
      ledger.saveEntry(
        EntryDraft(
          type: EntryType.repayment,
          amount: 20000,
          channel: PaymentChannel.cash,
          category: TxCategory.repayment,
          occurredAt: DateTime.now(),
          customerId: customerId,
        ),
      ),
      throwsA(
        isA<LedgerException>().having(
          (error) => error.code,
          'code',
          LedgerError.paymentExceedsBalance,
        ),
      ),
    );

    await ledger.markAllSynced();
    final synced = await database.transactionsDao.watchDashboard(DateTime.now()).first;
    expect(synced.pendingSyncCount, 0);
  });

  test('cannot delete a credit sale that was already partly repaid', () async {
    final id = await ledger.saveEntry(
      EntryDraft(
        type: EntryType.sale,
        amount: 8000,
        channel: PaymentChannel.credit,
        category: TxCategory.food,
        occurredAt: DateTime.now(),
        newCustomerName: 'Ma Hla',
        newCustomerPhone: '09987654321',
      ),
    );
    final customer = (await database.customersDao.watchSummaries().first).single;
    await ledger.saveEntry(
      EntryDraft(
        type: EntryType.repayment,
        amount: 3000,
        channel: PaymentChannel.cash,
        category: TxCategory.repayment,
        occurredAt: DateTime.now(),
        customerId: customer.id,
      ),
    );

    await expectLater(
      ledger.deleteEntry(id),
      throwsA(
        isA<LedgerException>().having(
          (error) => error.code,
          'code',
          LedgerError.creditBelowPayments,
        ),
      ),
    );
    expect(await database.creditDao.balanceFor(customer.id), 5000);
  });
}

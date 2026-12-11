part of '../app_database.dart';

@DriftAccessor(tables: [Transactions, Customers, CreditEntries, ShopProfiles])
class TransactionsDao extends DatabaseAccessor<AppDatabase>
    with _$TransactionsDaoMixin {
  TransactionsDao(super.db);

  Stream<DashboardSummary> watchDashboard(DateTime day) {
    final start = startOfDay(day);
    final end = endOfDay(day);
    return customSelect(
      '''
      SELECT
        COALESCE(SUM(CASE WHEN entry_type = 'sale' THEN amount ELSE 0 END), 0) AS today_sales,
        COALESCE(SUM(CASE WHEN entry_type = 'expense' THEN amount ELSE 0 END), 0) AS today_expenses,
        COALESCE(SUM(CASE
          WHEN entry_type = 'sale' AND payment_channel != 'credit' THEN amount
          WHEN entry_type = 'repayment' THEN amount
          ELSE 0 END), 0) AS money_in,
        COALESCE(SUM(CASE WHEN entry_type = 'expense' THEN amount ELSE 0 END), 0) AS money_out,
        COALESCE(SUM(CASE
          WHEN entry_type IN ('sale', 'repayment') AND payment_channel = 'cash' THEN amount
          ELSE 0 END), 0) AS cash_in,
        COALESCE(SUM(CASE
          WHEN entry_type IN ('sale', 'repayment') AND payment_channel = 'kbzPay' THEN amount
          ELSE 0 END), 0) AS kbz_in,
        COALESCE(SUM(CASE
          WHEN entry_type IN ('sale', 'repayment') AND payment_channel = 'waveMoney' THEN amount
          ELSE 0 END), 0) AS wave_in,
        COALESCE(SUM(CASE
          WHEN entry_type IN ('sale', 'repayment') AND payment_channel = 'ayaPay' THEN amount
          ELSE 0 END), 0) AS aya_in,
        (
          SELECT COALESCE(SUM(CASE WHEN direction = 'given' THEN amount ELSE -amount END), 0)
          FROM credit_entries
          WHERE deleted_at IS NULL
        ) AS outstanding,
        (
          SELECT COUNT(*) FROM transactions WHERE sync_status = 'pending'
        ) + (
          SELECT COUNT(*) FROM customers WHERE sync_status = 'pending'
        ) + (
          SELECT COUNT(*) FROM credit_entries WHERE sync_status = 'pending'
        ) + (
          SELECT COUNT(*) FROM shop_profiles WHERE sync_status = 'pending'
        ) AS pending_sync
      FROM transactions
      WHERE deleted_at IS NULL AND occurred_at >= ? AND occurred_at < ?
      ''',
      variables: [Variable.withDateTime(start), Variable.withDateTime(end)],
      readsFrom: {transactions, creditEntries, customers, shopProfiles},
    ).watch().map((rows) {
      final row = rows.single;
      return DashboardSummary(
        todaySales: row.read<int>('today_sales'),
        todayExpenses: row.read<int>('today_expenses'),
        moneyIn: row.read<int>('money_in'),
        moneyOut: row.read<int>('money_out'),
        cashIn: row.read<int>('cash_in'),
        kbzIn: row.read<int>('kbz_in'),
        waveIn: row.read<int>('wave_in'),
        ayaIn: row.read<int>('aya_in'),
        outstandingCredit: row.read<int>('outstanding'),
        pendingSyncCount: row.read<int>('pending_sync'),
      );
    });
  }

  Stream<List<TransactionItem>> watchRecent({int limit = 12}) {
    return customSelect(
      '$_transactionSelect WHERE t.deleted_at IS NULL ORDER BY t.occurred_at DESC, t.id DESC LIMIT ?',
      variables: [Variable.withInt(limit)],
      readsFrom: {transactions, customers},
    ).watch().map((rows) => rows.map(_mapTransaction).toList());
  }

  Stream<List<TransactionItem>> watchSince(DateTime from) {
    return customSelect(
      '''
      $_transactionSelect
      WHERE t.deleted_at IS NULL AND t.occurred_at >= ?
      ORDER BY t.occurred_at ASC, t.id ASC
      ''',
      variables: [Variable.withDateTime(from)],
      readsFrom: {transactions, customers},
    ).watch().map((rows) => rows.map(_mapTransaction).toList());
  }

  Future<TransactionItem?> findActive(int id) async {
    final rows = await customSelect(
      '$_transactionSelect WHERE t.deleted_at IS NULL AND t.id = ?',
      variables: [Variable.withInt(id)],
      readsFrom: {transactions, customers},
    ).get();
    if (rows.isEmpty) return null;
    return _mapTransaction(rows.single);
  }

  Future<int> insertEntry(TransactionsCompanion companion) {
    return into(transactions).insert(companion);
  }

  Future<void> updateEntry(int id, TransactionsCompanion companion) {
    return (update(transactions)..where((row) => row.id.equals(id))).write(
      companion,
    );
  }

  Future<void> softDelete(int id, DateTime now) {
    return (update(transactions)..where((row) => row.id.equals(id))).write(
      TransactionsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        syncStatus: const Value(SyncStatus.pending),
      ),
    );
  }

  Future<int> countActiveForCustomer(int customerId) async {
    final row = await customSelect(
      '''
      SELECT COUNT(*) AS total
      FROM transactions
      WHERE customer_id = ? AND deleted_at IS NULL
      ''',
      variables: [Variable.withInt(customerId)],
      readsFrom: {transactions},
    ).getSingle();
    return row.read<int>('total');
  }

  Future<void> markSynced() {
    return (update(transactions)..where(
          (row) => row.syncStatus.equals(SyncStatus.pending.name),
        ))
        .write(
          const TransactionsCompanion(syncStatus: Value(SyncStatus.synced)),
        );
  }
}

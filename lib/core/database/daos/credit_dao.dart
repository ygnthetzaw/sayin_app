part of '../app_database.dart';

@DriftAccessor(tables: [CreditEntries])
class CreditDao extends DatabaseAccessor<AppDatabase> with _$CreditDaoMixin {
  CreditDao(super.db);

  Future<int> balanceFor(int customerId) async {
    final row = await customSelect(
      '''
      SELECT
        COALESCE(SUM(CASE WHEN direction = 'given' THEN amount ELSE 0 END), 0)
        - COALESCE(SUM(CASE WHEN direction = 'repayment' THEN amount ELSE 0 END), 0)
        AS balance
      FROM credit_entries
      WHERE customer_id = ? AND deleted_at IS NULL
      ''',
      variables: [Variable.withInt(customerId)],
      readsFrom: {creditEntries},
    ).getSingle();
    return row.read<int>('balance');
  }

  Future<CreditEntry?> findActiveByTransaction(int transactionId) {
    return (select(creditEntries)..where(
          (row) =>
              row.transactionId.equals(transactionId) & row.deletedAt.isNull(),
        ))
        .getSingleOrNull();
  }

  Future<void> insertEntry(CreditEntriesCompanion companion) {
    return into(creditEntries).insert(companion);
  }

  Future<void> updateEntry(int id, CreditEntriesCompanion companion) {
    return (update(creditEntries)..where((row) => row.id.equals(id))).write(
      companion,
    );
  }

  Future<void> softDelete(int id, DateTime now) {
    return (update(creditEntries)..where((row) => row.id.equals(id))).write(
      CreditEntriesCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        syncStatus: const Value(SyncStatus.pending),
      ),
    );
  }

  Future<void> softDeleteByTransaction(int transactionId, DateTime now) {
    return (update(
      creditEntries,
    )..where(
          (row) =>
              row.transactionId.equals(transactionId) & row.deletedAt.isNull(),
        ))
        .write(
          CreditEntriesCompanion(
            deletedAt: Value(now),
            updatedAt: Value(now),
            syncStatus: const Value(SyncStatus.pending),
          ),
        );
  }

  Future<void> markSynced() {
    return (update(creditEntries)..where(
          (row) => row.syncStatus.equals(SyncStatus.pending.name),
        ))
        .write(
          const CreditEntriesCompanion(syncStatus: Value(SyncStatus.synced)),
        );
  }
}

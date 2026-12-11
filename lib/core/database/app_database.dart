import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:sayin/core/database/enums.dart';
import 'package:sayin/core/database/local_id.dart';
import 'package:sayin/core/formatting/dates.dart';
import 'package:sayin/core/models/ledger_models.dart';

part 'app_database.g.dart';
part 'tables.dart';
part 'daos/shop_dao.dart';
part 'daos/customers_dao.dart';
part 'daos/transactions_dao.dart';
part 'daos/credit_dao.dart';

/// Stored in `user_version`. Backups from a newer app are refused.
const sayinSchemaVersion = 1;

/// Offline ledger. Every mutable row carries [SyncStatus] so a later
/// outbox can push `pending` rows without a second schema migration.
@DriftDatabase(
  tables: [ShopProfiles, Customers, Transactions, CreditEntries],
  daos: [ShopDao, CustomersDao, TransactionsDao, CreditDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'sayin'));

  @override
  int get schemaVersion => sayinSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await customStatement(
        'CREATE INDEX idx_tx_occurred ON transactions (occurred_at)',
      );
      await customStatement(
        'CREATE INDEX idx_tx_customer ON transactions (customer_id)',
      );
      await customStatement(
        'CREATE INDEX idx_credit_customer ON credit_entries (customer_id)',
      );
      await customStatement(
        'CREATE INDEX idx_credit_tx ON credit_entries (transaction_id)',
      );
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

TransactionItem _mapTransaction(QueryRow row) {
  return TransactionItem(
    id: row.read<int>('id'),
    localId: row.read<String>('local_id'),
    entryType: EntryType.values.byName(row.read<String>('entry_type')),
    amount: row.read<int>('amount'),
    channel: PaymentChannel.values.byName(row.read<String>('payment_channel')),
    category: TxCategory.values.byName(row.read<String>('category')),
    note: row.readNullable<String>('note'),
    customerId: row.readNullable<int>('customer_id'),
    customerName: row.readNullable<String>('customer_name'),
    occurredAt: row.read<DateTime>('occurred_at'),
    syncStatus: SyncStatus.values.byName(row.read<String>('sync_status')),
  );
}

const _transactionSelect = '''
SELECT
  t.id,
  t.local_id,
  t.entry_type,
  t.amount,
  t.payment_channel,
  t.category,
  t.note,
  t.customer_id,
  t.occurred_at,
  t.sync_status,
  c.name AS customer_name
FROM transactions t
LEFT JOIN customers c ON c.id = t.customer_id
''';

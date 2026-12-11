part of 'app_database.dart';

class ShopProfiles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get localId => text().unique()();
  TextColumn get shopName => text().withDefault(const Constant(''))();
  TextColumn get localeCode => text().withDefault(const Constant('my'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get syncStatus => textEnum<SyncStatus>()();
}

class Customers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get localId => text().unique()();
  TextColumn get name => text()();
  TextColumn get phone => text().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  TextColumn get syncStatus => textEnum<SyncStatus>()();
}

@DataClassName('LedgerTransaction')
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get localId => text().unique()();
  TextColumn get entryType => textEnum<EntryType>()();
  IntColumn get amount => integer()();
  TextColumn get paymentChannel => textEnum<PaymentChannel>()();
  TextColumn get category => textEnum<TxCategory>()();
  TextColumn get note => text().nullable()();
  IntColumn get customerId => integer().nullable().references(Customers, #id)();
  DateTimeColumn get occurredAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  TextColumn get syncStatus => textEnum<SyncStatus>()();
}

class CreditEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get localId => text().unique()();
  IntColumn get customerId => integer().references(Customers, #id)();
  IntColumn get transactionId =>
      integer().nullable().references(Transactions, #id)();
  TextColumn get direction => textEnum<CreditDirection>()();
  IntColumn get amount => integer()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get occurredAt => dateTime()();
  DateTimeColumn get dueDate => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  TextColumn get syncStatus => textEnum<SyncStatus>()();
}

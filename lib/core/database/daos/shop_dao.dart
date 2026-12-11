part of '../app_database.dart';

@DriftAccessor(tables: [ShopProfiles])
class ShopDao extends DatabaseAccessor<AppDatabase> with _$ShopDaoMixin {
  ShopDao(super.db);

  Future<ShopProfileModel> ensureDefault() async {
    final existing = await select(shopProfiles).getSingleOrNull();
    if (existing != null) return _map(existing);
    final now = DateTime.now();
    final created = await into(shopProfiles).insertReturning(
      ShopProfilesCompanion.insert(
        localId: createLocalId(),
        shopName: const Value(''),
        localeCode: const Value('my'),
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.pending,
      ),
    );
    return _map(created);
  }

  Stream<ShopProfileModel> watchProfile() {
    return (select(shopProfiles)..limit(1)).watchSingle().map(_map);
  }

  Future<void> updateName(String shopName) {
    return update(shopProfiles).write(
      ShopProfilesCompanion(
        shopName: Value(shopName),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value(SyncStatus.pending),
      ),
    );
  }

  Future<void> updateLocale(String localeCode) {
    return update(shopProfiles).write(
      ShopProfilesCompanion(
        localeCode: Value(localeCode),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value(SyncStatus.pending),
      ),
    );
  }

  Future<void> markSynced() {
    return (update(shopProfiles)
          ..where((row) => row.syncStatus.equals(SyncStatus.pending.name)))
        .write(
          ShopProfilesCompanion(
            syncStatus: const Value(SyncStatus.synced),
            updatedAt: Value(DateTime.now()),
          ),
        );
  }

  ShopProfileModel _map(ShopProfile row) {
    return ShopProfileModel(
      id: row.id,
      shopName: row.shopName,
      localeCode: row.localeCode,
      syncStatus: row.syncStatus,
    );
  }
}

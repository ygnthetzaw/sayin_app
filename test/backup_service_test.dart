import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayin/core/database/app_database.dart';
import 'package:sayin/core/database/enums.dart';
import 'package:sayin/features/backup/backup_service.dart';
import 'package:sayin/features/ledger/providers.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Directory temp;

  setUpAll(() async {
    final primer = AppDatabase(NativeDatabase.memory());
    await primer.customStatement('SELECT 1');
    await primer.close();
  });

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('sayin_backup_');
  });

  tearDown(() async {
    if (await temp.exists()) {
      await temp.delete(recursive: true);
    }
  });

  test('snapshot restores the shop and drops a stale wal file', () async {
    final database = AppDatabase(NativeDatabase.memory());
    var sourceClosed = false;
    try {
      await database.shopDao.ensureDefault();
      await database.shopDao.updateName('Ma Hla');
      final now = DateTime.utc(2026, 1, 1);
      await database
          .into(database.customers)
          .insert(
            CustomersCompanion.insert(
              localId: 'cust-1',
              name: 'Ko Mg',
              createdAt: now,
              updatedAt: now,
              syncStatus: SyncStatus.pending,
            ),
          );

      final snapshot = File('${temp.path}/book.sqlite');
      await writeSnapshot(database, snapshot);
      await assertSayinBackup(snapshot);

      final live = File('${temp.path}/sayin.sqlite');
      await File('${live.path}-wal').writeAsString('stale-wal');
      await stageBackup(liveDatabase: live, backup: snapshot);
      await commitStagedBackup(live);

      expect(await File('${live.path}-wal').exists(), isFalse);
      expect(await File('${live.path}.incoming').exists(), isFalse);
      expect(await File('${live.path}.previous').exists(), isFalse);

      await database.close();
      sourceClosed = true;
      final restored = AppDatabase(NativeDatabase(live));
      try {
        final profile = await restored.shopDao.ensureDefault();
        expect(profile.shopName, 'Ma Hla');
        final customers = await restored.select(restored.customers).get();
        expect(customers.single.name, 'Ko Mg');
      } finally {
        await restored.close();
      }
    } finally {
      if (!sourceClosed) await database.close();
    }
  });

  test(
    'rejects a file that is not a Sayin book and leaves the live file',
    () async {
      final live = File('${temp.path}/sayin.sqlite');
      await live.writeAsString('original');
      final junk = File('${temp.path}/notes.txt');
      await junk.writeAsString('hello');

      await expectLater(
        stageBackup(liveDatabase: live, backup: junk),
        throwsA(
          isA<BackupRejected>().having(
            (error) => error.issue,
            'issue',
            BackupIssue.notADatabase,
          ),
        ),
      );

      expect(await live.readAsString(), 'original');
      expect(await File('${live.path}.incoming').exists(), isFalse);
    },
  );

  test('rejects a backup written by a newer app', () async {
    final file = File('${temp.path}/newer.sqlite');
    final db = sqlite3.open(file.path);
    db.execute('PRAGMA user_version = 99');
    db.execute('CREATE TABLE shop_profiles (id INTEGER)');
    db.execute('INSERT INTO shop_profiles (id) VALUES (1)');
    db.dispose();

    await expectLater(
      assertSayinBackup(file),
      throwsA(
        isA<BackupRejected>().having(
          (error) => error.issue,
          'issue',
          BackupIssue.newerThanApp,
        ),
      ),
    );
  });

  test('rejects a sqlite file that is not this book', () async {
    final file = File('${temp.path}/other.sqlite');
    final db = sqlite3.open(file.path);
    db.execute('PRAGMA user_version = $sayinSchemaVersion');
    db.execute('CREATE TABLE notes (id INTEGER)');
    db.dispose();

    await expectLater(
      assertSayinBackup(file),
      throwsA(
        isA<BackupRejected>().having(
          (error) => error.issue,
          'issue',
          BackupIssue.notSayinBook,
        ),
      ),
    );
  });

  test('adopt publishes the replacement database', () async {
    final first = AppDatabase(NativeDatabase.memory());
    await first.shopDao.ensureDefault();
    final container = ProviderContainer(
      overrides: [
        databaseControllerProvider.overrideWith(
          () => DatabaseController.seed(first),
        ),
      ],
    );
    await container.read(databaseControllerProvider.notifier).closeForRestore();
    final second = AppDatabase(NativeDatabase.memory());
    await second.shopDao.ensureDefault();
    await second.shopDao.updateName('Restored Shop');
    container.read(databaseControllerProvider.notifier).adopt(second);

    final current = container.read(appDatabaseProvider);
    expect(current, same(second));
    expect((await current.shopDao.ensureDefault()).shopName, 'Restored Shop');
    container.dispose();
  });
}

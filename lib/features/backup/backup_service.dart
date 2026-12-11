import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sayin/core/database/app_database.dart';
import 'package:sqlite3/sqlite3.dart';

/// Same file `driftDatabase(name: 'sayin')` opens in the documents directory.
const sayinDatabaseFileName = 'sayin.sqlite';

const _requiredTables = {
  'shop_profiles',
  'customers',
  'transactions',
  'credit_entries',
};

enum BackupIssue {
  notADatabase,
  notSayinBook,
  corrupt,
  newerThanApp,
  olderThanApp,
}

class BackupRejected implements Exception {
  const BackupRejected(this.issue);

  final BackupIssue issue;

  @override
  String toString() => 'BackupRejected(${issue.name})';
}

Future<File> sayinDatabaseFile() async {
  final directory = await getApplicationDocumentsDirectory();
  return File(p.join(directory.path, sayinDatabaseFileName));
}

String backupFileStamp(DateTime time) {
  String two(int value) => value.toString().padLeft(2, '0');
  final milliseconds = time.millisecond.toString().padLeft(3, '0');
  return '${time.year}${two(time.month)}${two(time.day)}-'
      '${two(time.hour)}${two(time.minute)}${two(time.second)}$milliseconds';
}

Future<File> temporaryBackupFile([DateTime? now]) async {
  final directory = await getTemporaryDirectory();
  final name = 'sayin-backup-${backupFileStamp(now ?? DateTime.now())}.sqlite';
  return File(p.join(directory.path, name));
}

/// Writes a consistent single-file copy. Safe while the ledger is open.
Future<File> writeSnapshot(AppDatabase database, File destination) async {
  final parent = destination.parent;
  if (!await parent.exists()) {
    await parent.create(recursive: true);
  }
  await _deleteIfExists(destination);
  final literal = _sqliteString(
    destination.absolute.path.replaceAll('\\', '/'),
  );
  try {
    await database.customStatement('VACUUM INTO $literal');
  } catch (_) {
    await _deleteIfExists(destination);
    rethrow;
  }
  if (!await destination.exists() || await destination.length() < 16) {
    await _deleteIfExists(destination);
    throw const BackupRejected(BackupIssue.notADatabase);
  }
  return destination;
}

/// Copies a checked backup next to the live database. Does not touch the live file.
Future<void> stageBackup({
  required File liveDatabase,
  required File backup,
}) async {
  await assertSayinBackup(backup);
  final incoming = _incomingFile(liveDatabase);
  await _deleteIfExists(incoming);
  try {
    await backup.copy(incoming.path);
    await assertSayinBackup(incoming);
  } catch (_) {
    await _deleteIfExists(incoming);
    rethrow;
  }
}

/// Replaces the live database. The caller must already have closed it.
///
/// SQLite would replay a leftover `-wal` from the old book onto the restored
/// file, so those sidecars are removed before the new file is opened.
Future<void> commitStagedBackup(File liveDatabase) async {
  final incoming = _incomingFile(liveDatabase);
  if (!await incoming.exists()) {
    throw StateError('No staged backup.');
  }
  final previous = _previousFile(liveDatabase);
  await _deleteIfExists(File('${liveDatabase.path}-wal'));
  await _deleteIfExists(File('${liveDatabase.path}-shm'));
  await _deleteIfExists(File('${liveDatabase.path}-journal'));
  await _deleteIfExists(previous);

  var movedLive = false;
  try {
    if (await liveDatabase.exists()) {
      await liveDatabase.rename(previous.path);
      movedLive = true;
    }
    await incoming.rename(liveDatabase.path);
  } catch (_) {
    if (movedLive && !await liveDatabase.exists() && await previous.exists()) {
      await previous.rename(liveDatabase.path);
    }
    await _deleteIfExists(incoming);
    rethrow;
  }
  await _deleteIfExists(previous);
}

Future<void> assertSayinBackup(File file) async {
  if (!await file.exists() || await file.length() < 16) {
    throw const BackupRejected(BackupIssue.notADatabase);
  }
  final header = await _readPrefix(file, 16);
  if (!_isSqliteHeader(header)) {
    throw const BackupRejected(BackupIssue.notADatabase);
  }

  Database? db;
  try {
    db = sqlite3.open(file.path, mode: OpenMode.readOnly);
    final version = _asInt(db.select('PRAGMA user_version').first.columnAt(0));
    if (version > sayinSchemaVersion) {
      throw const BackupRejected(BackupIssue.newerThanApp);
    }
    if (version != sayinSchemaVersion) {
      throw const BackupRejected(BackupIssue.olderThanApp);
    }
    final integrity = db.select('PRAGMA integrity_check').first.columnAt(0);
    if (integrity != 'ok') {
      throw const BackupRejected(BackupIssue.corrupt);
    }
    final tables = db
        .select("SELECT name FROM sqlite_master WHERE type = 'table'")
        .map((row) => row.columnAt(0) as String)
        .toSet();
    if (!tables.containsAll(_requiredTables)) {
      throw const BackupRejected(BackupIssue.notSayinBook);
    }
    final shops = _asInt(
      db.select('SELECT COUNT(*) FROM shop_profiles').first.columnAt(0),
    );
    if (shops < 1) {
      throw const BackupRejected(BackupIssue.notSayinBook);
    }
  } on BackupRejected {
    rethrow;
  } catch (_) {
    throw const BackupRejected(BackupIssue.notADatabase);
  } finally {
    db?.dispose();
  }
}

File _incomingFile(File liveDatabase) => File('${liveDatabase.path}.incoming');

File _previousFile(File liveDatabase) => File('${liveDatabase.path}.previous');

String _sqliteString(String value) => "'${value.replaceAll("'", "''")}'";

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is BigInt) return value.toInt();
  throw const BackupRejected(BackupIssue.notADatabase);
}

Future<List<int>> _readPrefix(File file, int length) async {
  final bytes = <int>[];
  await for (final chunk in file.openRead(0, length)) {
    bytes.addAll(chunk);
    if (bytes.length >= length) break;
  }
  return bytes;
}

bool _isSqliteHeader(List<int> bytes) {
  const magic = [
    0x53, 0x51, 0x4c, 0x69, 0x74, 0x65, 0x20, // SQLite
    0x66, 0x6f, 0x72, 0x6d, 0x61, 0x74, 0x20, 0x33, // format 3
    0x00,
  ];
  if (bytes.length < magic.length) return false;
  for (var i = 0; i < magic.length; i++) {
    if (bytes[i] != magic[i]) return false;
  }
  return true;
}

Future<void> _deleteIfExists(File file) async {
  if (await file.exists()) {
    await file.delete();
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sayin/core/database/app_database.dart';
import 'package:sayin/features/backup/backup_service.dart';
import 'package:sayin/features/ledger/providers.dart';

/// Closes the open book, swaps in the staged file, and opens it again.
///
/// On failure the previous file is put back when [commitStagedBackup] can,
/// and the app is left with a database it can read.
Future<void> replaceWithStagedBackup(WidgetRef ref) async {
  final controller = ref.read(databaseControllerProvider.notifier);
  final live = await sayinDatabaseFile();
  Object? failure;
  StackTrace? failureTrace;
  try {
    await controller.closeForRestore();
    await commitStagedBackup(live);
  } catch (error, stackTrace) {
    failure = error;
    failureTrace = stackTrace;
  }

  final next = AppDatabase();
  try {
    await next.shopDao.ensureDefault();
    controller.adopt(next);
  } catch (error, stackTrace) {
    await next.close();
    final fallback = AppDatabase();
    try {
      await fallback.shopDao.ensureDefault();
    } catch (_) {
      // The file may be unreadable. Still hand the app a database object.
    }
    controller.adopt(fallback);
    Error.throwWithStackTrace(failure ?? error, failureTrace ?? stackTrace);
  }
  if (failure != null) {
    Error.throwWithStackTrace(failure, failureTrace ?? StackTrace.current);
  }
}

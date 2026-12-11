import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:sayin/core/theme/app_theme.dart';
import 'package:sayin/features/backup/backup_service.dart';
import 'package:sayin/features/backup/restore_book.dart';
import 'package:sayin/features/ledger/providers.dart';
import 'package:sayin/l10n/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  var _exporting = false;
  var _restoring = false;

  bool get _busy => _exporting || _restoring;

  Future<void> _createBackup() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _exporting = true);
    try {
      final file = await temporaryBackupFile();
      await writeSnapshot(ref.read(appDatabaseProvider), file);
      final name = p.basename(file.path);
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile(file.path, mimeType: 'application/octet-stream', name: name),
          ],
          subject: l10n.backupTitle,
        ),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.backupFailed)));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _restore() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n.restoreBackupTitle),
          content: Text(l10n.restoreBackupBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: sayinExpense,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.restoreAction),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;

    final picked = await FilePicker.pickFiles(type: FileType.any);
    final path = picked?.files.single.path;
    if (path == null || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _restoring = true);
    try {
      await stageBackup(
        liveDatabase: await sayinDatabaseFile(),
        backup: File(path),
      );
    } on BackupRejected catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(_backupIssueText(l10n, error.issue))),
      );
      if (mounted) setState(() => _restoring = false);
      return;
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.restoreFailed)));
      if (mounted) setState(() => _restoring = false);
      return;
    }

    if (!mounted) return;
    var restoringVisible = false;
    try {
      navigator.push(
        PageRouteBuilder<void>(
          opaque: true,
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (_, _, _) => const _RestoringPage(),
        ),
      );
      restoringVisible = true;
      await WidgetsBinding.instance.endOfFrame;
      await replaceWithStagedBackup(ref);
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(l10n.backupRestored)));
      navigator.pop();
      restoringVisible = false;
      if (navigator.canPop()) navigator.pop();
    } catch (_) {
      if (restoringVisible && navigator.mounted) {
        navigator.pop();
        restoringVisible = false;
      }
      messenger.showSnackBar(SnackBar(content: Text(l10n.restoreFailed)));
    } finally {
      if (mounted) setState(() => _restoring = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.backupTitle)),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.backupTitle, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(l10n.backupBody),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _busy ? null : _createBackup,
                      icon: _exporting
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: theme.colorScheme.onPrimary,
                              ),
                            )
                          : const Icon(Icons.backup_outlined),
                      label: Text(l10n.createBackup),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.restoreTitle, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(l10n.restoreBody),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: sayinExpense,
                        minimumSize: const Size.fromHeight(52),
                        side: const BorderSide(color: sayinExpense),
                        textStyle: theme.textTheme.titleMedium,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: _busy ? null : _restore,
                      icon: const Icon(Icons.restore),
                      label: Text(l10n.restoreBackup),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RestoringPage extends StatelessWidget {
  const _RestoringPage();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(l10n.restoringBackup, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _backupIssueText(AppLocalizations l10n, BackupIssue issue) {
  return switch (issue) {
    BackupIssue.newerThanApp => l10n.backupTooNew,
    BackupIssue.corrupt => l10n.backupCorrupt,
    BackupIssue.notADatabase ||
    BackupIssue.notSayinBook ||
    BackupIssue.olderThanApp => l10n.backupNotValid,
  };
}

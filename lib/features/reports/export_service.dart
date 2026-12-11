import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sayin/core/formatting/csv.dart';
import 'package:sayin/core/formatting/dates.dart';
import 'package:sayin/core/models/ledger_models.dart';
import 'package:sayin/l10n/app_localizations.dart';
import 'package:sayin/shared/labels.dart';
import 'package:share_plus/share_plus.dart';

String buildLedgerCsv(AppLocalizations l10n, List<TransactionItem> entries) {
  final buffer = StringBuffer(
    'date,type,category,channel,amount_mmk,customer,note\n',
  );
  for (final entry in entries) {
    buffer.writeln(
      csvRow([
        formatDay(entry.occurredAt),
        entryTypeLabel(l10n, entry.entryType),
        categoryLabel(l10n, entry.category),
        channelLabel(l10n, entry.channel),
        entry.amount.toString(),
        entry.customerName ?? '',
        entry.note ?? '',
      ]),
    );
  }
  return buffer.toString();
}

Future<void> shareLedgerCsv(String csv) async {
  final directory = await getTemporaryDirectory();
  final stamp = DateTime.now().toIso8601String().replaceAll(':', '-');
  final name = 'sayin-ledger-$stamp.csv';
  final file = File(p.join(directory.path, name));
  await file.writeAsString(csv, flush: true);
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path, mimeType: 'text/csv', name: name)],
      subject: 'Sayin ledger',
    ),
  );
}

Future<void> shareTextSummary(String text, String subject) {
  return SharePlus.instance.share(ShareParams(text: text, subject: subject));
}

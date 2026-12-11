import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sayin/core/formatting/money.dart';
import 'package:sayin/core/models/ledger_models.dart';
import 'package:sayin/features/ledger/providers.dart';
import 'package:sayin/l10n/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

Future<void> sendCreditReminder(
  BuildContext context,
  WidgetRef ref,
  CustomerSummary customer,
) async {
  final l10n = AppLocalizations.of(context);
  final shop = ref.read(shopProvider).valueOrNull;
  final shopName = shop != null && shop.hasShopName
      ? shop.shopName
      : l10n.defaultShopName;
  final burmese = Localizations.localeOf(context).languageCode == 'my';
  final message = l10n.reminderMessage(
    shopName,
    customer.name,
    formatKyat(customer.balance, burmese: burmese),
  );
  try {
    await SharePlus.instance.share(
      ShareParams(text: message, subject: l10n.reminderSubject),
    );
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.shareFailed)));
    }
  }
}

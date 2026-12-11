import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sayin/core/error/ledger_exception.dart';
import 'package:sayin/features/ledger/providers.dart';
import 'package:sayin/l10n/app_localizations.dart';
import 'package:sayin/shared/labels.dart';

Future<void> showShopNameDialog(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final current = ref.read(shopProvider).valueOrNull?.shopName ?? '';
  final controller = TextEditingController(text: current);
  final saved = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(l10n.editShopName),
        content: TextField(
          controller: controller,
          autofocus: true,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: l10n.shopName,
            hintText: l10n.shopNameHint,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.save),
          ),
        ],
      );
    },
  );
  if (saved != true) {
    controller.dispose();
    return;
  }
  try {
    await ref.read(ledgerRepositoryProvider).updateShopName(controller.text);
  } on LedgerException catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ledgerErrorText(l10n, error.code))),
      );
    }
  } finally {
    controller.dispose();
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sayin/core/database/enums.dart';
import 'package:sayin/core/error/ledger_exception.dart';
import 'package:sayin/core/formatting/dates.dart';
import 'package:sayin/core/models/ledger_models.dart';
import 'package:sayin/core/theme/app_theme.dart';
import 'package:sayin/features/customers/payment_sheet.dart';
import 'package:sayin/features/customers/reminder.dart';
import 'package:sayin/features/ledger/providers.dart';
import 'package:sayin/features/transactions/add_transaction_sheet.dart';
import 'package:sayin/l10n/app_localizations.dart';
import 'package:sayin/shared/labels.dart';
import 'package:sayin/shared/widgets/money_text.dart';

class CustomerDetailScreen extends ConsumerWidget {
  const CustomerDetailScreen({super.key, required this.customerId});

  final int customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final detail = ref.watch(customerDetailProvider(customerId));

    return detail.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(body: Center(child: Text('$error'))),
      data: (data) {
        if (data == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(l10n.entryNotFound)),
          );
        }
        final customer = data.customer;
        return Scaffold(
          appBar: AppBar(
            title: Text(customer.name),
            actions: [
              IconButton(
                tooltip: l10n.edit,
                onPressed: () => _editCustomer(context, ref, customer),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: l10n.deleteCustomer,
                onPressed: () => _deleteCustomer(context, ref, customer),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.balance, style: Theme.of(context).textTheme.titleSmall),
                      MoneyText(
                        customer.balance,
                        style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          color: customer.balance > 0 ? sayinCredit : sayinSeed,
                        ),
                      ),
                      if (customer.phone != null && customer.phone!.isNotEmpty)
                        Text(customer.phone!),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => showPaymentSheet(context, customer: customer),
                      icon: const Icon(Icons.payments_outlined),
                      label: Text(l10n.recordPayment),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: customer.balance <= 0
                    ? null
                    : () => sendCreditReminder(context, ref, customer),
                icon: const Icon(Icons.share_outlined),
                label: Text(l10n.sendReminder),
              ),
              if (customer.balance <= 0)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(l10n.noOutstanding),
                ),
              const SizedBox(height: 20),
              Text(l10n.transactionHistory, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (data.history.isEmpty)
                Text(l10n.historyEmpty)
              else
                Card(
                  child: Column(
                    children: [
                      for (final item in data.history)
                        _HistoryTile(customer: customer, item: item),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _editCustomer(
    BuildContext context,
    WidgetRef ref,
    CustomerSummary customer,
  ) async {
    final l10n = AppLocalizations.of(context);
    final name = TextEditingController(text: customer.name);
    final phone = TextEditingController(text: customer.phone ?? '');
    final save = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.edit),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: InputDecoration(labelText: l10n.customerName),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: l10n.phoneNumber,
                hintText: l10n.phoneHint,
              ),
            ),
          ],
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
      ),
    );
    if (save == true) {
      try {
        await ref.read(ledgerRepositoryProvider).updateCustomer(
          id: customer.id,
          name: name.text,
          phone: phone.text,
        );
      } on LedgerException catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(ledgerErrorText(l10n, error.code))),
          );
        }
      }
    }
    name.dispose();
    phone.dispose();
  }

  Future<void> _deleteCustomer(
    BuildContext context,
    WidgetRef ref,
    CustomerSummary customer,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteCustomerTitle),
        content: Text(l10n.deleteCustomerBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(ledgerRepositoryProvider).deleteCustomer(customer.id);
      if (context.mounted) Navigator.of(context).pop();
    } on LedgerException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ledgerErrorText(l10n, error.code))),
        );
      }
    }
  }
}

class _HistoryTile extends ConsumerWidget {
  const _HistoryTile({required this.customer, required this.item});

  final CustomerSummary customer;
  final CreditHistoryItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final given = item.direction == CreditDirection.given;
    final color = given ? sayinCredit : sayinSeed;
    final channel = item.channel == null ? '' : channelLabel(l10n, item.channel!);
    return ListTile(
      onTap: () => _open(context),
      title: Row(
        children: [
          Expanded(child: Text(given ? l10n.creditGiven : l10n.repayment)),
          MoneyText(
            given ? item.amount : -item.amount,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: color),
          ),
        ],
      ),
      subtitle: Text(
        [
          formatDay(item.occurredAt),
          if (channel.isNotEmpty) channel,
          if (item.dueDate != null) l10n.dueOn(formatDay(item.dueDate!)),
          if (item.note != null) item.note!,
        ].join(' · '),
      ),
      trailing: IconButton(
        tooltip: l10n.delete,
        onPressed: () => _delete(context, ref),
        icon: const Icon(Icons.delete_outline),
      ),
    );
  }

  Future<void> _open(BuildContext context) async {
    final transactionId = item.transactionId;
    if (transactionId == null) return;
    final container = ProviderScope.containerOf(context);
    final transaction = await container
        .read(appDatabaseProvider)
        .transactionsDao
        .findActive(transactionId);
    if (transaction == null || !context.mounted) return;
    if (transaction.entryType == EntryType.repayment) {
      await showPaymentSheet(context, customer: customer, existing: transaction);
    } else {
      await showAddTransactionSheet(
        context,
        initialType: transaction.entryType,
        existing: transaction,
      );
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final transactionId = item.transactionId;
    if (transactionId == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteTransactionTitle),
        content: Text(l10n.deleteTransactionBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(ledgerRepositoryProvider).deleteEntry(transactionId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.deletedOffline)),
        );
      }
    } on LedgerException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ledgerErrorText(l10n, error.code))),
        );
      }
    }
  }
}

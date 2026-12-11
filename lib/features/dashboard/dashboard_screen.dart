import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sayin/core/database/enums.dart';
import 'package:sayin/core/formatting/dates.dart';
import 'package:sayin/core/models/ledger_models.dart';
import 'package:sayin/core/theme/app_theme.dart';
import 'package:sayin/features/customers/payment_sheet.dart';
import 'package:sayin/features/ledger/providers.dart';
import 'package:sayin/features/shell/shop_name_dialog.dart';
import 'package:sayin/features/transactions/add_transaction_sheet.dart';
import 'package:sayin/l10n/app_localizations.dart';
import 'package:sayin/shared/labels.dart';
import 'package:sayin/shared/widgets/empty_state.dart';
import 'package:sayin/shared/widgets/money_text.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final summary = ref.watch(dashboardProvider);
    final recent = ref.watch(recentTransactionsProvider);
    final shop = ref.watch(shopProvider).valueOrNull;
    final theme = Theme.of(context);

    return summary.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('$error')),
      data: (data) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
          children: [
            if (shop != null && !shop.hasShopName)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.storefront_outlined),
                  title: Text(l10n.setShopName),
                  subtitle: Text(l10n.setShopNameHint),
                  onTap: () => showShopNameDialog(context, ref),
                ),
              ),
            if (data.pendingSyncCount > 0) ...[
              const SizedBox(height: 12),
              _SyncBanner(count: data.pendingSyncCount),
            ],
            const SizedBox(height: 12),
            _HeroSales(amount: data.todaySales),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _MetricCard(
                    label: l10n.todayExpenses,
                    amount: data.todayExpenses,
                    color: sayinExpense,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricCard(
                    label: l10n.netCash,
                    amount: data.netCash,
                    color: data.netCash < 0 ? sayinExpense : sayinSeed,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l10n.includesCreditSales,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Text(l10n.paymentBreakdown, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _ChannelLine(label: l10n.cash, amount: data.cashIn),
                    _ChannelLine(label: l10n.kbzPay, amount: data.kbzIn),
                    _ChannelLine(label: l10n.waveMoney, amount: data.waveIn),
                    _ChannelLine(label: l10n.ayaPay, amount: data.ayaIn),
                    const Divider(height: 24),
                    _ChannelLine(
                      label: l10n.walletTotal,
                      amount: data.walletIn,
                      strong: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                leading: const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: sayinCredit,
                ),
                title: Text(l10n.outstandingCredit),
                subtitle: MoneyText(
                  data.outstandingCredit,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: sayinCredit,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => ref.read(shellTabProvider.notifier).select(1),
              ),
            ),
            const SizedBox(height: 20),
            Text(l10n.recent, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            recent.when(
              loading: () => const LinearProgressIndicator(),
              error: (error, _) => Text('$error'),
              data: (items) {
                if (items.isEmpty) {
                  return Card(
                    child: EmptyState(
                      icon: Icons.menu_book_outlined,
                      title: l10n.noTransactions,
                      message: l10n.emptyTransactionsHint,
                    ),
                  );
                }
                return Card(
                  child: Column(
                    children: [
                      for (final item in items)
                        _RecentTile(item: item),
                    ],
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _SyncBanner extends StatelessWidget {
  const _SyncBanner({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: Theme.of(context).colorScheme.secondaryContainer,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const Icon(Icons.cloud_off_outlined),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.pendingSync(count)),
                  Text(
                    l10n.syncDetail,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroSales extends StatelessWidget {
  const _HeroSales({required this.amount});

  final int amount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      color: sayinSeed,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.todaySales,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            MoneyText(
              amount,
              burmese: Localizations.localeOf(context).languageCode == 'my',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.amount,
    required this.color,
  });

  final String label;
  final int amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 6),
            MoneyText(
              amount,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChannelLine extends StatelessWidget {
  const _ChannelLine({
    required this.label,
    required this.amount,
    this.strong = false,
  });

  final String label;
  final int amount;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = strong
        ? Theme.of(context).textTheme.titleMedium
        : Theme.of(context).textTheme.bodyLarge;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          MoneyText(amount, style: style),
        ],
      ),
    );
  }
}

class _RecentTile extends ConsumerWidget {
  const _RecentTile({required this.item});

  final TransactionItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final color = switch (item.entryType) {
      EntryType.expense => sayinExpense,
      EntryType.repayment => sayinWallet,
      EntryType.sale => sayinSeed,
    };
    final title = item.customerName == null
        ? entryTypeLabel(l10n, item.entryType)
        : '${entryTypeLabel(l10n, item.entryType)} · ${item.customerName}';

    return ListTile(
      onTap: () {
        if (item.entryType == EntryType.repayment) {
          showPaymentSheet(context, existing: item);
        } else {
          showAddTransactionSheet(
            context,
            initialType: item.entryType,
            existing: item,
          );
        }
      },
      title: Text(title),
      subtitle: Text(
        '${formatDay(item.occurredAt)} · ${channelLabel(l10n, item.channel)}',
      ),
      trailing: MoneyText(
        item.entryType == EntryType.expense ? -item.amount : item.amount,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(color: color),
      ),
    );
  }
}

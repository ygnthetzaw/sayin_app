import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sayin/features/backup/backup_screen.dart';
import 'package:sayin/features/customers/customers_screen.dart';
import 'package:sayin/features/dashboard/dashboard_screen.dart';
import 'package:sayin/features/ledger/providers.dart';
import 'package:sayin/features/reports/reports_screen.dart';
import 'package:sayin/features/shell/shop_name_dialog.dart';
import 'package:sayin/features/transactions/add_transaction_sheet.dart';
import 'package:sayin/l10n/app_localizations.dart';
import 'package:sayin/shared/widgets/language_toggle.dart';
import 'package:sayin/core/database/enums.dart';

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(todayProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tab = ref.watch(shellTabProvider);
    final shop = ref.watch(shopProvider).valueOrNull;
    final shopName = shop?.hasShopName == true ? shop!.shopName : l10n.appTitle;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(shopName, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(
              l10n.offlineReady,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.backupTitle,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const BackupScreen()),
              );
            },
            icon: const Icon(Icons.settings_backup_restore),
          ),
          IconButton(
            tooltip: l10n.editShopName,
            onPressed: () => showShopNameDialog(context, ref),
            icon: const Icon(Icons.storefront_outlined),
          ),
          const Padding(
            padding: EdgeInsets.only(right: 12),
            child: LanguageToggle(),
          ),
        ],
      ),
      body: IndexedStack(
        index: tab,
        children: const [DashboardScreen(), CustomersScreen(), ReportsScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (index) {
          ref.read(shellTabProvider.notifier).select(index);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: l10n.home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.people_outline),
            selectedIcon: const Icon(Icons.people),
            label: l10n.creditLedger,
          ),
          NavigationDestination(
            icon: const Icon(Icons.bar_chart_outlined),
            selectedIcon: const Icon(Icons.bar_chart),
            label: l10n.reports,
          ),
        ],
      ),
      floatingActionButton: tab == 0
          ? SizedBox(
              width: MediaQuery.sizeOf(context).width - 24,
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 52),
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onPrimary,
                      ),
                      onPressed: () => showAddTransactionSheet(
                        context,
                        initialType: EntryType.sale,
                      ),
                      icon: const Icon(Icons.add),
                      label: Text(
                        l10n.addSale,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 52),
                        backgroundColor: const Color(0xFFC2413B),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => showAddTransactionSheet(
                        context,
                        initialType: EntryType.expense,
                      ),
                      icon: const Icon(Icons.remove),
                      label: Text(
                        l10n.addExpense,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

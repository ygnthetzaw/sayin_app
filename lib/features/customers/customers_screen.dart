import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sayin/core/database/enums.dart';
import 'package:sayin/core/formatting/dates.dart';
import 'package:sayin/core/theme/app_theme.dart';
import 'package:sayin/features/customers/customer_detail_screen.dart';
import 'package:sayin/features/ledger/providers.dart';
import 'package:sayin/l10n/app_localizations.dart';
import 'package:sayin/shared/widgets/empty_state.dart';
import 'package:sayin/shared/widgets/money_text.dart';

class CustomersScreen extends ConsumerWidget {
  const CustomersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final customers = ref.watch(visibleCustomersProvider);
    final sort = ref.watch(customerSortProvider);
    final onlyOutstanding = ref.watch(outstandingOnlyProvider);
    final theme = Theme.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: TextField(
            onChanged: (value) =>
                ref.read(customerSearchProvider.notifier).set(value),
            decoration: InputDecoration(
              hintText: l10n.searchCustomers,
              prefixIcon: const Icon(Icons.search),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: Text(l10n.highestDebt),
                selected: sort == CustomerSort.highestDebt,
                onSelected: (_) => ref
                    .read(customerSortProvider.notifier)
                    .set(CustomerSort.highestDebt),
              ),
              ChoiceChip(
                label: Text(l10n.oldestDue),
                selected: sort == CustomerSort.oldestDue,
                onSelected: (_) => ref
                    .read(customerSortProvider.notifier)
                    .set(CustomerSort.oldestDue),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              FilterChip(
                label: Text(l10n.withBalance),
                selected: onlyOutstanding,
                onSelected: (value) {
                  ref.read(outstandingOnlyProvider.notifier).set(value);
                },
              ),
              const Spacer(),
              customers.maybeWhen(
                data: (rows) => Text(l10n.customersCount(rows.length)),
                orElse: () => const SizedBox.shrink(),
              ),
            ],
          ),
        ),
        Expanded(
          child: customers.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(child: Text('$error')),
            data: (rows) {
              if (rows.isEmpty) {
                return EmptyState(
                  icon: Icons.people_outline,
                  title: onlyOutstanding ? l10n.noOutstanding : l10n.noCustomers,
                  message: l10n.emptyCustomersHint,
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                itemCount: rows.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final customer = rows[index];
                  final since = customer.oldestDueAt ?? customer.oldestCreditAt;
                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      title: Text(customer.name),
                      subtitle: Text(
                        [
                          if (customer.phone != null && customer.phone!.isNotEmpty)
                            customer.phone!,
                          if (since != null)
                            customer.oldestDueAt != null
                                ? l10n.dueOn(formatDay(since))
                                : l10n.owedSince(formatDay(since)),
                        ].join(' · '),
                      ),
                      trailing: MoneyText(
                        customer.balance,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: customer.balance > 0
                              ? sayinCredit
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                CustomerDetailScreen(customerId: customer.id),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

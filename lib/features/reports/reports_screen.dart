import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sayin/core/formatting/dates.dart';
import 'package:sayin/core/formatting/money.dart';
import 'package:sayin/core/theme/app_theme.dart';
import 'package:sayin/features/ledger/providers.dart';
import 'package:sayin/features/reports/export_service.dart';
import 'package:sayin/features/reports/report_math.dart';
import 'package:sayin/l10n/app_localizations.dart';
import 'package:sayin/shared/widgets/empty_state.dart';
import 'package:sayin/shared/widgets/money_text.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final period = ref.watch(reportPeriodProvider);
    final report = ref.watch(reportProvider);
    final theme = Theme.of(context);

    return report.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('$error')),
      data: (data) {
        final burmese = Localizations.localeOf(context).languageCode == 'my';
        final shop = ref.watch(shopProvider).valueOrNull;
        final shopName = shop != null && shop.hasShopName
            ? shop.shopName
            : l10n.defaultShopName;
        final rangeLabel = switch (data.period) {
          ReportPeriod.daily => l10n.daily,
          ReportPeriod.weekly => l10n.weekly,
          ReportPeriod.monthly => l10n.monthly,
        };
        final endDay = data.end.subtract(const Duration(days: 1));

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            SegmentedButton<ReportPeriod>(
              segments: [
                ButtonSegment(value: ReportPeriod.daily, label: Text(l10n.daily)),
                ButtonSegment(
                  value: ReportPeriod.weekly,
                  label: Text(l10n.weekly),
                ),
                ButtonSegment(
                  value: ReportPeriod.monthly,
                  label: Text(l10n.monthly),
                ),
              ],
              selected: {period},
              onSelectionChanged: (value) {
                ref.read(reportPeriodProvider.notifier).set(value.first);
              },
            ),
            const SizedBox(height: 16),
            Text(l10n.profitLoss, style: theme.textTheme.titleLarge),
            Text(
              '${formatDay(data.start)} – ${formatDay(endDay)}',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _Total(label: l10n.sales, amount: data.sales, color: sayinSeed),
                ),
                Expanded(
                  child: _Total(
                    label: l10n.expenses,
                    amount: data.expenses,
                    color: sayinExpense,
                  ),
                ),
                Expanded(
                  child: _Total(
                    label: data.net >= 0 ? l10n.profit : l10n.loss,
                    amount: data.net,
                    color: data.net >= 0 ? sayinSeed : sayinExpense,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (data.sales == 0 && data.expenses == 0)
              Card(
                child: EmptyState(
                  icon: Icons.bar_chart,
                  title: l10n.noReportData,
                  message: l10n.includesCreditSales,
                ),
              )
            else
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 20, 12, 8),
                  child: SizedBox(
                    height: 240,
                    child: _ProfitChart(buckets: data.buckets),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                _LegendDot(color: sayinSeed, label: l10n.sales),
                const SizedBox(width: 16),
                _LegendDot(color: sayinExpense, label: l10n.expenses),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () async {
                try {
                  await shareLedgerCsv(buildLedgerCsv(l10n, data.entries));
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.shareFailed)),
                    );
                  }
                }
              },
              icon: const Icon(Icons.table_chart_outlined),
              label: Text(l10n.exportCsv),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () async {
                final text = l10n.periodSummary(
                  shopName,
                  rangeLabel,
                  formatDay(data.start),
                  formatDay(endDay),
                  l10n.sales,
                  formatKyat(data.sales, burmese: burmese),
                  l10n.expenses,
                  formatKyat(data.expenses, burmese: burmese),
                  l10n.net,
                  formatKyat(data.net, burmese: burmese),
                );
                try {
                  await shareTextSummary(text, l10n.profitLoss);
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.shareFailed)),
                    );
                  }
                }
              },
              icon: const Icon(Icons.share_outlined),
              label: Text(l10n.shareSummary),
            ),
          ],
        );
      },
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({
    required this.label,
    required this.amount,
    required this.color,
  });

  final String label;
  final int amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        MoneyText(
          amount,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(color: color),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 6),
        Text(label),
      ],
    );
  }
}

class _ProfitChart extends StatelessWidget {
  const _ProfitChart({required this.buckets});

  final List<ReportBucket> buckets;

  @override
  Widget build(BuildContext context) {
    final maxValue = buckets.fold<int>(0, (max, bucket) {
      final local = bucket.sales > bucket.expenses ? bucket.sales : bucket.expenses;
      return local > max ? local : max;
    });
    final maxY = maxValue <= 0 ? 1.0 : maxValue * 1.2;
    final theme = Theme.of(context);

    return BarChart(
      BarChartData(
        minY: 0,
        maxY: maxY,
        groupsSpace: 12,
        alignment: BarChartAlignment.spaceAround,
        barTouchData: BarTouchData(enabled: false),
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 42,
              getTitlesWidget: (value, meta) {
                if (value < 0) return const SizedBox.shrink();
                return Text(
                  compactKyat(value),
                  style: theme.textTheme.labelSmall,
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= buckets.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    buckets[index].label,
                    style: theme.textTheme.labelSmall?.copyWith(height: 1.2),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: [
          for (var index = 0; index < buckets.length; index++)
            BarChartGroupData(
              x: index,
              barsSpace: 3,
              barRods: [
                BarChartRodData(
                  toY: buckets[index].sales.toDouble(),
                  width: 8,
                  color: sayinSeed,
                  borderRadius: BorderRadius.circular(4),
                ),
                BarChartRodData(
                  toY: buckets[index].expenses.toDouble(),
                  width: 8,
                  color: sayinExpense,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

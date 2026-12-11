import 'package:sayin/core/database/enums.dart';
import 'package:sayin/core/formatting/dates.dart';
import 'package:sayin/core/models/ledger_models.dart';

enum ReportPeriod { daily, weekly, monthly }

class ReportBucket {
  const ReportBucket({
    required this.start,
    required this.label,
    this.sales = 0,
    this.expenses = 0,
  });

  final DateTime start;
  final String label;
  final int sales;
  final int expenses;

  int get net => sales - expenses;

  ReportBucket addSale(int amount) {
    return ReportBucket(
      start: start,
      label: label,
      sales: sales + amount,
      expenses: expenses,
    );
  }

  ReportBucket addExpense(int amount) {
    return ReportBucket(
      start: start,
      label: label,
      sales: sales,
      expenses: expenses + amount,
    );
  }
}

class ProfitReport {
  const ProfitReport({
    required this.period,
    required this.start,
    required this.end,
    required this.buckets,
    required this.entries,
  });

  final ReportPeriod period;
  final DateTime start;

  /// Exclusive end of the range.
  final DateTime end;
  final List<ReportBucket> buckets;
  final List<TransactionItem> entries;

  int get sales => buckets.fold(0, (sum, bucket) => sum + bucket.sales);
  int get expenses => buckets.fold(0, (sum, bucket) => sum + bucket.expenses);
  int get net => sales - expenses;
}

/// Profit is sales minus expenses. Repayments are cash, not new profit.
ProfitReport buildProfitReport({
  required ReportPeriod period,
  required DateTime now,
  required List<TransactionItem> transactions,
}) {
  final buckets = _buckets(period, now);
  final matched = <TransactionItem>[];
  var built = buckets;

  for (final transaction in transactions) {
    final index = _index(period, transaction.occurredAt, built);
    if (index == null) continue;
    matched.add(transaction);
    final bucket = built[index];
    built = [
      for (var i = 0; i < built.length; i++)
        if (i != index)
          built[i]
        else if (transaction.entryType == EntryType.sale)
          bucket.addSale(transaction.amount)
        else if (transaction.entryType == EntryType.expense)
          bucket.addExpense(transaction.amount)
        else
          bucket,
    ];
  }

  return ProfitReport(
    period: period,
    start: built.first.start,
    end: _exclusiveEnd(period, built.last.start),
    buckets: built,
    entries: matched,
  );
}

List<ReportBucket> _buckets(ReportPeriod period, DateTime now) {
  return switch (period) {
    ReportPeriod.daily => [
      for (var offset = 6; offset >= 0; offset--)
        ReportBucket(
          start: dateOnly(now).subtract(Duration(days: offset)),
          label: formatShortDay(dateOnly(now).subtract(Duration(days: offset))),
        ),
    ],
    ReportPeriod.weekly => [
      for (var offset = 7; offset >= 0; offset--)
        ReportBucket(
          start: startOfWeek(now).subtract(Duration(days: 7 * offset)),
          label: formatShortDay(
            startOfWeek(now).subtract(Duration(days: 7 * offset)),
          ),
        ),
    ],
    ReportPeriod.monthly => [
      for (var offset = 5; offset >= 0; offset--)
        ReportBucket(
          start: DateTime(now.year, now.month - offset),
          label: formatShortMonth(DateTime(now.year, now.month - offset)),
        ),
    ],
  };
}

int? _index(ReportPeriod period, DateTime occurredAt, List<ReportBucket> buckets) {
  final day = dateOnly(occurredAt);
  final index = switch (period) {
    ReportPeriod.daily => day.difference(buckets.first.start).inDays,
    ReportPeriod.weekly => day.difference(buckets.first.start).inDays ~/ 7,
    ReportPeriod.monthly =>
      (day.year - buckets.first.start.year) * 12 +
          day.month -
          buckets.first.start.month,
  };
  if (index < 0 || index >= buckets.length) return null;
  return index;
}

DateTime _exclusiveEnd(ReportPeriod period, DateTime lastStart) {
  return switch (period) {
    ReportPeriod.daily => lastStart.add(const Duration(days: 1)),
    ReportPeriod.weekly => lastStart.add(const Duration(days: 7)),
    ReportPeriod.monthly => DateTime(lastStart.year, lastStart.month + 1),
  };
}

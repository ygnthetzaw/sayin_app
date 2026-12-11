import 'package:intl/intl.dart';

final NumberFormat _grouped = NumberFormat('#,##0', 'en_US');

/// Western digits with a thousands separator, then `ကျပ်` or `MMK`.
String formatKyat(int amount, {required bool burmese}) {
  final sign = amount < 0 ? '-' : '';
  final digits = _grouped.format(amount.abs());
  final suffix = burmese ? 'ကျပ်' : 'MMK';
  return '$sign$digits $suffix';
}

/// Compact axis labels. Keeps the chart readable on a small phone.
String compactKyat(num amount) {
  final value = amount.abs();
  final sign = amount < 0 ? '-' : '';
  if (value >= 1000000) {
    return '$sign${(value / 1000000).toStringAsFixed(value >= 10000000 ? 0 : 1)}M';
  }
  if (value >= 1000) {
    return '$sign${(value / 1000).toStringAsFixed(value >= 10000 ? 0 : 1)}k';
  }
  return '$sign${value.toStringAsFixed(0)}';
}

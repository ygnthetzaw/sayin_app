String formatDay(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

String formatShortDay(DateTime date) => '${date.day}/${date.month}';

String formatShortMonth(DateTime date) {
  final year = date.year % 100;
  return '${date.month}/${year.toString().padLeft(2, '0')}';
}

DateTime dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

DateTime startOfDay(DateTime value) => dateOnly(value);

DateTime endOfDay(DateTime value) => startOfDay(value).add(const Duration(days: 1));

/// Monday-start week, which matches how most Myanmar shops talk about "this week".
DateTime startOfWeek(DateTime value) {
  final day = dateOnly(value);
  return day.subtract(Duration(days: day.weekday - DateTime.monday));
}

DateTime startOfMonth(DateTime value) => DateTime(value.year, value.month);

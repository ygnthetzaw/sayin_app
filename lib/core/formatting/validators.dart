const int maxKyats = 999999999;

/// Myanmar shop books are whole kyat. Empty or zero is not a real entry.
int? parseKyats(String digits) {
  if (digits.isEmpty) return null;
  final value = int.tryParse(digits);
  if (value == null || value <= 0 || value > maxKyats) return null;
  return value;
}

bool isPlausiblePhone(String input) {
  final digits = input.replaceAll(RegExp(r'\D'), '');
  return digits.length >= 6 && digits.length <= 15;
}

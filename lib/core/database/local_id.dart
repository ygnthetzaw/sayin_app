import 'dart:math';

/// Stable id for a future sync outbox. Not a server id.
String createLocalId() {
  final micros = DateTime.now().microsecondsSinceEpoch.toRadixString(16);
  final salt = Random().nextInt(0x7fffffff).toRadixString(16);
  return '$micros-$salt';
}

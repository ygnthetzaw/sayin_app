import 'package:flutter_test/flutter_test.dart';
import 'package:sayin/core/formatting/money.dart';

void main() {
  test('keeps the shopkeeper example amount readable', () {
    expect(formatKyat(15000, burmese: true), '15,000 ကျပ်');
  });
}

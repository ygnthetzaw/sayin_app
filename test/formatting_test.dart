import 'package:flutter_test/flutter_test.dart';
import 'package:sayin/core/database/enums.dart';
import 'package:sayin/core/formatting/csv.dart';
import 'package:sayin/core/formatting/money.dart';
import 'package:sayin/core/formatting/validators.dart';
import 'package:sayin/core/models/ledger_models.dart';
import 'package:sayin/features/reports/report_math.dart';

void main() {
  test('formats kyat with western grouping', () {
    expect(formatKyat(15000, burmese: true), '15,000 ကျပ်');
    expect(formatKyat(15000, burmese: false), '15,000 MMK');
    expect(formatKyat(-2500, burmese: false), '-2,500 MMK');
    expect(formatKyat(0, burmese: true), '0 ကျပ်');
  });

  test('rejects empty, zero, and huge amounts', () {
    expect(parseKyats(''), isNull);
    expect(parseKyats('0'), isNull);
    expect(parseKyats('15000'), 15000);
    expect(parseKyats('1000000000'), isNull);
  });

  test('accepts a Myanmar mobile number with spaces', () {
    expect(isPlausiblePhone('09 123 456 789'), isTrue);
    expect(isPlausiblePhone('123'), isFalse);
  });

  test('escapes commas and quotes in csv fields', () {
    expect(csvField('Ma Hla'), 'Ma Hla');
    expect(csvField('a,b'), '"a,b"');
    expect(csvField('say "hi"'), '"say ""hi"""');
  });

  test('daily profit ignores repayments and old days', () {
    final now = DateTime(2026, 11, 17, 15);
    final report = buildProfitReport(
      period: ReportPeriod.daily,
      now: now,
      transactions: [
        _tx(
          type: EntryType.sale,
          amount: 15000,
          at: DateTime(2026, 11, 17, 9),
        ),
        _tx(
          type: EntryType.expense,
          amount: 5000,
          at: DateTime(2026, 11, 16, 12),
        ),
        _tx(
          type: EntryType.repayment,
          amount: 8000,
          at: DateTime(2026, 11, 17, 11),
        ),
        _tx(
          type: EntryType.sale,
          amount: 999,
          at: DateTime(2026, 11, 1, 12),
        ),
      ],
    );

    expect(report.buckets, hasLength(7));
    expect(report.sales, 15000);
    expect(report.expenses, 5000);
    expect(report.net, 10000);
    expect(report.entries, hasLength(3));
  });
}

TransactionItem _tx({
  required EntryType type,
  required int amount,
  required DateTime at,
}) {
  return TransactionItem(
    id: amount,
    localId: 'local-$amount',
    entryType: type,
    amount: amount,
    channel: type == EntryType.repayment
        ? PaymentChannel.cash
        : PaymentChannel.cash,
    category: type == EntryType.expense
        ? TxCategory.stockPurchase
        : TxCategory.generalSale,
    note: null,
    customerId: null,
    customerName: null,
    occurredAt: at,
    syncStatus: SyncStatus.pending,
  );
}

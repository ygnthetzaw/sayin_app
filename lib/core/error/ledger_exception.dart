enum LedgerError {
  invalidAmount,
  customerRequired,
  invalidPhone,
  nameRequired,
  paymentExceedsBalance,
  creditNotAllowed,
  futureDate,
  notFound,
  creditBelowPayments,
  customerNotDeletable,
}

class LedgerException implements Exception {
  const LedgerException(this.code);

  final LedgerError code;

  @override
  String toString() => 'LedgerException(${code.name})';
}

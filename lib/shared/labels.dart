import 'package:sayin/core/database/enums.dart';
import 'package:sayin/core/error/ledger_exception.dart';
import 'package:sayin/l10n/app_localizations.dart';

String entryTypeLabel(AppLocalizations l10n, EntryType type) {
  return switch (type) {
    EntryType.sale => l10n.sale,
    EntryType.expense => l10n.expense,
    EntryType.repayment => l10n.repayment,
  };
}

String channelLabel(AppLocalizations l10n, PaymentChannel channel) {
  return switch (channel) {
    PaymentChannel.cash => l10n.cash,
    PaymentChannel.kbzPay => l10n.kbzPay,
    PaymentChannel.waveMoney => l10n.waveMoney,
    PaymentChannel.ayaPay => l10n.ayaPay,
    PaymentChannel.credit => l10n.credit,
  };
}

String categoryLabel(AppLocalizations l10n, TxCategory category) {
  return switch (category) {
    TxCategory.generalSale => l10n.catGeneralSale,
    TxCategory.stockPurchase => l10n.catStock,
    TxCategory.food => l10n.catFood,
    TxCategory.utilities => l10n.catUtilities,
    TxCategory.transport => l10n.catTransport,
    TxCategory.repayment => l10n.repayment,
    TxCategory.other => l10n.catOther,
  };
}

String ledgerErrorText(AppLocalizations l10n, LedgerError error) {
  return switch (error) {
    LedgerError.invalidAmount => l10n.invalidAmount,
    LedgerError.customerRequired => l10n.customerRequired,
    LedgerError.invalidPhone => l10n.phoneRequired,
    LedgerError.nameRequired => l10n.nameRequired,
    LedgerError.paymentExceedsBalance => l10n.paymentExceedsBalance,
    LedgerError.creditNotAllowed => l10n.creditNotAllowed,
    LedgerError.futureDate => l10n.futureDate,
    LedgerError.notFound => l10n.entryNotFound,
    LedgerError.creditBelowPayments => l10n.creditBelowPayments,
    LedgerError.customerNotDeletable => l10n.deleteCustomerBlocked,
  };
}

List<TxCategory> categoriesFor(EntryType type) {
  if (type == EntryType.expense) {
    return const [
      TxCategory.stockPurchase,
      TxCategory.food,
      TxCategory.utilities,
      TxCategory.transport,
      TxCategory.other,
    ];
  }
  return const [TxCategory.generalSale, TxCategory.food, TxCategory.other];
}

List<PaymentChannel> channelsFor(EntryType type) {
  if (type == EntryType.sale) return PaymentChannel.values;
  return const [
    PaymentChannel.cash,
    PaymentChannel.kbzPay,
    PaymentChannel.waveMoney,
    PaymentChannel.ayaPay,
  ];
}

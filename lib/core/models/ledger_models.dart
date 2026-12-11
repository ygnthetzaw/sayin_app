import 'package:sayin/core/database/enums.dart';

class ShopProfileModel {
  const ShopProfileModel({
    required this.id,
    required this.shopName,
    required this.localeCode,
    required this.syncStatus,
  });

  final int id;
  final String shopName;
  final String localeCode;
  final SyncStatus syncStatus;

  bool get hasShopName => shopName.trim().isNotEmpty;
}

class CustomerSummary {
  const CustomerSummary({
    required this.id,
    required this.name,
    required this.phone,
    required this.balance,
    required this.oldestCreditAt,
    required this.oldestDueAt,
  });

  final int id;
  final String name;
  final String? phone;
  final int balance;
  final DateTime? oldestCreditAt;
  final DateTime? oldestDueAt;
}

class TransactionItem {
  const TransactionItem({
    required this.id,
    required this.localId,
    required this.entryType,
    required this.amount,
    required this.channel,
    required this.category,
    required this.note,
    required this.customerId,
    required this.customerName,
    required this.occurredAt,
    required this.syncStatus,
  });

  final int id;
  final String localId;
  final EntryType entryType;
  final int amount;
  final PaymentChannel channel;
  final TxCategory category;
  final String? note;
  final int? customerId;
  final String? customerName;
  final DateTime occurredAt;
  final SyncStatus syncStatus;
}

class CreditHistoryItem {
  const CreditHistoryItem({
    required this.id,
    required this.transactionId,
    required this.direction,
    required this.amount,
    required this.note,
    required this.occurredAt,
    required this.dueDate,
    required this.channel,
  });

  final int id;
  final int? transactionId;
  final CreditDirection direction;
  final int amount;
  final String? note;
  final DateTime occurredAt;
  final DateTime? dueDate;
  final PaymentChannel? channel;
}

class CustomerDetail {
  const CustomerDetail({required this.customer, required this.history});

  final CustomerSummary customer;
  final List<CreditHistoryItem> history;
}

class DashboardSummary {
  const DashboardSummary({
    required this.todaySales,
    required this.todayExpenses,
    required this.moneyIn,
    required this.moneyOut,
    required this.cashIn,
    required this.kbzIn,
    required this.waveIn,
    required this.ayaIn,
    required this.outstandingCredit,
    required this.pendingSyncCount,
  });

  final int todaySales;
  final int todayExpenses;

  /// Cash and wallet sales plus repayments. Credit sales are excluded.
  final int moneyIn;
  final int moneyOut;
  final int cashIn;
  final int kbzIn;
  final int waveIn;
  final int ayaIn;
  final int outstandingCredit;
  final int pendingSyncCount;

  int get netCash => moneyIn - moneyOut;
  int get walletIn => kbzIn + waveIn + ayaIn;

  static const empty = DashboardSummary(
    todaySales: 0,
    todayExpenses: 0,
    moneyIn: 0,
    moneyOut: 0,
    cashIn: 0,
    kbzIn: 0,
    waveIn: 0,
    ayaIn: 0,
    outstandingCredit: 0,
    pendingSyncCount: 0,
  );
}

class EntryDraft {
  const EntryDraft({
    required this.type,
    required this.amount,
    required this.channel,
    required this.category,
    required this.occurredAt,
    this.id,
    this.note,
    this.customerId,
    this.newCustomerName,
    this.newCustomerPhone,
    this.dueDate,
  });

  final int? id;
  final EntryType type;
  final int amount;
  final PaymentChannel channel;
  final TxCategory category;
  final String? note;
  final DateTime occurredAt;
  final int? customerId;
  final String? newCustomerName;
  final String? newCustomerPhone;
  final DateTime? dueDate;
}

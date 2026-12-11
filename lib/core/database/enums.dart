/// Values stored in SQLite so a later sync worker can round-trip them.
enum SyncStatus { pending, synced, error }

/// Sale is revenue. Expense is a cost. Repayment is cash in that is not a new sale.
enum EntryType { sale, expense, repayment }

enum PaymentChannel { cash, kbzPay, waveMoney, ayaPay, credit }

enum TxCategory {
  generalSale,
  stockPurchase,
  food,
  utilities,
  transport,
  repayment,
  other,
}

/// `given` increases what the customer owes. `repayment` reduces it.
enum CreditDirection { given, repayment }

enum CustomerSort { highestDebt, oldestDue }

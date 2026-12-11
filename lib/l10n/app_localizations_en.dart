// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Sayin';

  @override
  String get home => 'Home';

  @override
  String get creditLedger => 'Credit';

  @override
  String get reports => 'Reports';

  @override
  String get todaySales => 'Today\'s sales';

  @override
  String get todayExpenses => 'Today\'s expenses';

  @override
  String get netCash => 'Net cash';

  @override
  String get outstandingCredit => 'Outstanding credit';

  @override
  String get paymentBreakdown => 'Payments today';

  @override
  String get cash => 'Cash';

  @override
  String get digitalWallets => 'Digital wallets';

  @override
  String get kbzPay => 'KBZPay';

  @override
  String get waveMoney => 'Wave Money';

  @override
  String get ayaPay => 'AYA Pay';

  @override
  String get credit => 'Credit';

  @override
  String get addSale => 'Sale';

  @override
  String get addExpense => 'Expense';

  @override
  String get recent => 'Recent';

  @override
  String get noTransactions => 'No entries yet';

  @override
  String get emptyTransactionsHint =>
      'Tap Sale or Expense to write the first line in your book.';

  @override
  String get amount => 'Amount';

  @override
  String get sale => 'Sale';

  @override
  String get expense => 'Expense';

  @override
  String get repayment => 'Repayment';

  @override
  String get category => 'Category';

  @override
  String get note => 'Note';

  @override
  String get noteHint => 'Optional note';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get customer => 'Customer';

  @override
  String get selectCustomer => 'Select a customer';

  @override
  String get newCustomer => 'New customer';

  @override
  String get customerName => 'Name';

  @override
  String get phoneNumber => 'Phone';

  @override
  String get phoneHint => '09...';

  @override
  String get recordPayment => 'Record payment';

  @override
  String get sendReminder => 'Send reminder';

  @override
  String get balance => 'Balance';

  @override
  String get highestDebt => 'Highest debt';

  @override
  String get oldestDue => 'Oldest due';

  @override
  String get noCustomers => 'No customers yet';

  @override
  String get emptyCustomersHint => 'A credit sale will add the customer here.';

  @override
  String get transactionHistory => 'History';

  @override
  String get creditGiven => 'Credit given';

  @override
  String get shopName => 'Shop name';

  @override
  String get editShopName => 'Edit shop name';

  @override
  String get setShopName => 'Add your shop name';

  @override
  String get setShopNameHint => 'It is printed on payment reminders.';

  @override
  String get shopNameHint => 'e.g. Ma Hla Store';

  @override
  String get daily => 'Daily';

  @override
  String get weekly => 'Weekly';

  @override
  String get monthly => 'Monthly';

  @override
  String get profitLoss => 'Profit and loss';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get shareSummary => 'Share summary';

  @override
  String pendingSync(int count) {
    return '$count saved on this phone';
  }

  @override
  String get savedOffline => 'Saved on this phone';

  @override
  String get updatedOffline => 'Updated on this phone';

  @override
  String get deletedOffline => 'Removed from this phone';

  @override
  String get delete => 'Delete';

  @override
  String get deleteTransactionTitle => 'Delete this entry?';

  @override
  String get deleteTransactionBody =>
      'It will leave your ledger on this phone.';

  @override
  String get paymentExceedsBalance =>
      'That amount is more than the balance owed.';

  @override
  String get invalidAmount => 'Enter an amount greater than zero.';

  @override
  String get customerRequired =>
      'Choose a customer, or add a name and phone, for credit.';

  @override
  String get nameRequired => 'Enter a name.';

  @override
  String get phoneRequired => 'Enter a phone number with 6 to 15 digits.';

  @override
  String get searchCustomers => 'Search name or phone';

  @override
  String get withBalance => 'With balance';

  @override
  String get allCustomers => 'All';

  @override
  String get sales => 'Sales';

  @override
  String get expenses => 'Expenses';

  @override
  String get net => 'Net';

  @override
  String get noReportData => 'No sales or expenses in this period.';

  @override
  String get defaultShopName => 'My Shop';

  @override
  String get edit => 'Edit';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get pickDate => 'Choose date';

  @override
  String get dueDate => 'Due date';

  @override
  String get dueNone => 'No due date';

  @override
  String get due7 => '7 days';

  @override
  String get due14 => '14 days';

  @override
  String get due30 => '30 days';

  @override
  String get catGeneralSale => 'General sale';

  @override
  String get catStock => 'Stock purchase';

  @override
  String get catFood => 'Food';

  @override
  String get catUtilities => 'Utilities';

  @override
  String get catTransport => 'Transport';

  @override
  String get catOther => 'Other';

  @override
  String get recordSaleTitle => 'Record sale';

  @override
  String get recordExpenseTitle => 'Record expense';

  @override
  String get recordPaymentTitle => 'Record payment';

  @override
  String get editEntryTitle => 'Edit entry';

  @override
  String get reminderSubject => 'Payment reminder';

  @override
  String reminderMessage(String shop, String customer, String amount) {
    return 'Hello $customer,\n\nThis is a friendly reminder from $shop.\n\nOutstanding balance: $amount\n\nPlease settle this when you can. Thank you for your business.\n\n$shop';
  }

  @override
  String get shareFailed => 'Could not open the share sheet.';

  @override
  String get deleteCustomer => 'Delete customer';

  @override
  String get deleteCustomerBlocked =>
      'This customer still has a balance or ledger history.';

  @override
  String get deleteCustomerTitle => 'Delete this customer?';

  @override
  String get deleteCustomerBody => 'They will disappear from the credit list.';

  @override
  String get syncDetail =>
      'Works fully offline. These changes stay on this phone until you sync them later.';

  @override
  String owedSince(String date) {
    return 'Since $date';
  }

  @override
  String dueOn(String date) {
    return 'Due $date';
  }

  @override
  String get profit => 'Profit';

  @override
  String get loss => 'Loss';

  @override
  String periodSummary(
    String shop,
    String rangeLabel,
    String start,
    String end,
    String salesLabel,
    String sales,
    String expensesLabel,
    String expenses,
    String netLabel,
    String net,
  ) {
    return '$shop\n$rangeLabel: $start – $end\n\n$salesLabel: $sales\n$expensesLabel: $expenses\n$netLabel: $net';
  }

  @override
  String get noOutstanding => 'Nothing owed right now.';

  @override
  String get close => 'Close';

  @override
  String get paymentChannel => 'Payment';

  @override
  String get walletTotal => 'Wallets';

  @override
  String get includesCreditSales =>
      'Sales include credit. Net cash does not, until it is paid.';

  @override
  String get entryNotFound => 'That entry is no longer on this phone.';

  @override
  String get creditBelowPayments =>
      'This change would make the balance negative. Adjust the repayments first.';

  @override
  String get creditNotAllowed =>
      'Credit is only for a sale that is not paid yet.';

  @override
  String get futureDate => 'Choose today or an earlier date.';

  @override
  String get partialPaymentHint =>
      'Enter what you received. A partial payment is fine.';

  @override
  String maxPayable(String amount) {
    return 'Owed $amount';
  }

  @override
  String get historyEmpty => 'No credit history yet.';

  @override
  String get language => 'Language';

  @override
  String get offlineReady => 'Offline book';

  @override
  String customersCount(int count) {
    return '$count customers';
  }

  @override
  String get backupTitle => 'Backup';

  @override
  String get backupBody =>
      'Save a copy of this phone\'s book — shop name, customers, sales, expenses, and credit. When the share sheet opens, store the file somewhere else, such as Drive or another phone.';

  @override
  String get createBackup => 'Create backup';

  @override
  String get restoreTitle => 'Restore';

  @override
  String get restoreBody =>
      'Replace this phone\'s book with a backup file. Entries written after that backup are removed.';

  @override
  String get restoreBackup => 'Restore backup';

  @override
  String get restoreBackupTitle => 'Replace this phone\'s book?';

  @override
  String get restoreBackupBody =>
      'Everything on this phone will be replaced by the backup. This cannot be undone.';

  @override
  String get restoreAction => 'Restore';

  @override
  String get backupFailed => 'Could not create the backup.';

  @override
  String get restoreFailed => 'Could not restore that file.';

  @override
  String get backupNotValid => 'That file is not a Sayin backup.';

  @override
  String get backupTooNew =>
      'That backup was made by a newer Sayin. Update the app, then try again.';

  @override
  String get backupCorrupt => 'That backup file is damaged.';

  @override
  String get backupRestored => 'Book restored on this phone.';

  @override
  String get restoringBackup => 'Restoring your book…';
}

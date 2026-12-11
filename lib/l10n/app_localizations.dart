import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_my.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('my'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Sayin'**
  String get appTitle;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @creditLedger.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get creditLedger;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @todaySales.
  ///
  /// In en, this message translates to:
  /// **'Today\'s sales'**
  String get todaySales;

  /// No description provided for @todayExpenses.
  ///
  /// In en, this message translates to:
  /// **'Today\'s expenses'**
  String get todayExpenses;

  /// No description provided for @netCash.
  ///
  /// In en, this message translates to:
  /// **'Net cash'**
  String get netCash;

  /// No description provided for @outstandingCredit.
  ///
  /// In en, this message translates to:
  /// **'Outstanding credit'**
  String get outstandingCredit;

  /// No description provided for @paymentBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Payments today'**
  String get paymentBreakdown;

  /// No description provided for @cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get cash;

  /// No description provided for @digitalWallets.
  ///
  /// In en, this message translates to:
  /// **'Digital wallets'**
  String get digitalWallets;

  /// No description provided for @kbzPay.
  ///
  /// In en, this message translates to:
  /// **'KBZPay'**
  String get kbzPay;

  /// No description provided for @waveMoney.
  ///
  /// In en, this message translates to:
  /// **'Wave Money'**
  String get waveMoney;

  /// No description provided for @ayaPay.
  ///
  /// In en, this message translates to:
  /// **'AYA Pay'**
  String get ayaPay;

  /// No description provided for @credit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get credit;

  /// No description provided for @addSale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get addSale;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get addExpense;

  /// No description provided for @recent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recent;

  /// No description provided for @noTransactions.
  ///
  /// In en, this message translates to:
  /// **'No entries yet'**
  String get noTransactions;

  /// No description provided for @emptyTransactionsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap Sale or Expense to write the first line in your book.'**
  String get emptyTransactionsHint;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @sale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get sale;

  /// No description provided for @expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expense;

  /// No description provided for @repayment.
  ///
  /// In en, this message translates to:
  /// **'Repayment'**
  String get repayment;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'Optional note'**
  String get noteHint;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @selectCustomer.
  ///
  /// In en, this message translates to:
  /// **'Select a customer'**
  String get selectCustomer;

  /// No description provided for @newCustomer.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get newCustomer;

  /// No description provided for @customerName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get customerName;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phoneNumber;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'09...'**
  String get phoneHint;

  /// No description provided for @recordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get recordPayment;

  /// No description provided for @sendReminder.
  ///
  /// In en, this message translates to:
  /// **'Send reminder'**
  String get sendReminder;

  /// No description provided for @balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// No description provided for @highestDebt.
  ///
  /// In en, this message translates to:
  /// **'Highest debt'**
  String get highestDebt;

  /// No description provided for @oldestDue.
  ///
  /// In en, this message translates to:
  /// **'Oldest due'**
  String get oldestDue;

  /// No description provided for @noCustomers.
  ///
  /// In en, this message translates to:
  /// **'No customers yet'**
  String get noCustomers;

  /// No description provided for @emptyCustomersHint.
  ///
  /// In en, this message translates to:
  /// **'A credit sale will add the customer here.'**
  String get emptyCustomersHint;

  /// No description provided for @transactionHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get transactionHistory;

  /// No description provided for @creditGiven.
  ///
  /// In en, this message translates to:
  /// **'Credit given'**
  String get creditGiven;

  /// No description provided for @shopName.
  ///
  /// In en, this message translates to:
  /// **'Shop name'**
  String get shopName;

  /// No description provided for @editShopName.
  ///
  /// In en, this message translates to:
  /// **'Edit shop name'**
  String get editShopName;

  /// No description provided for @setShopName.
  ///
  /// In en, this message translates to:
  /// **'Add your shop name'**
  String get setShopName;

  /// No description provided for @setShopNameHint.
  ///
  /// In en, this message translates to:
  /// **'It is printed on payment reminders.'**
  String get setShopNameHint;

  /// No description provided for @shopNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ma Hla Store'**
  String get shopNameHint;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weekly;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// No description provided for @profitLoss.
  ///
  /// In en, this message translates to:
  /// **'Profit and loss'**
  String get profitLoss;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsv;

  /// No description provided for @shareSummary.
  ///
  /// In en, this message translates to:
  /// **'Share summary'**
  String get shareSummary;

  /// No description provided for @pendingSync.
  ///
  /// In en, this message translates to:
  /// **'{count} saved on this phone'**
  String pendingSync(int count);

  /// No description provided for @savedOffline.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone'**
  String get savedOffline;

  /// No description provided for @updatedOffline.
  ///
  /// In en, this message translates to:
  /// **'Updated on this phone'**
  String get updatedOffline;

  /// No description provided for @deletedOffline.
  ///
  /// In en, this message translates to:
  /// **'Removed from this phone'**
  String get deletedOffline;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteTransactionTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get deleteTransactionTitle;

  /// No description provided for @deleteTransactionBody.
  ///
  /// In en, this message translates to:
  /// **'It will leave your ledger on this phone.'**
  String get deleteTransactionBody;

  /// No description provided for @paymentExceedsBalance.
  ///
  /// In en, this message translates to:
  /// **'That amount is more than the balance owed.'**
  String get paymentExceedsBalance;

  /// No description provided for @invalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero.'**
  String get invalidAmount;

  /// No description provided for @customerRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a customer, or add a name and phone, for credit.'**
  String get customerRequired;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get nameRequired;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a phone number with 6 to 15 digits.'**
  String get phoneRequired;

  /// No description provided for @searchCustomers.
  ///
  /// In en, this message translates to:
  /// **'Search name or phone'**
  String get searchCustomers;

  /// No description provided for @withBalance.
  ///
  /// In en, this message translates to:
  /// **'With balance'**
  String get withBalance;

  /// No description provided for @allCustomers.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCustomers;

  /// No description provided for @sales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get sales;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @net.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get net;

  /// No description provided for @noReportData.
  ///
  /// In en, this message translates to:
  /// **'No sales or expenses in this period.'**
  String get noReportData;

  /// No description provided for @defaultShopName.
  ///
  /// In en, this message translates to:
  /// **'My Shop'**
  String get defaultShopName;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Choose date'**
  String get pickDate;

  /// No description provided for @dueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get dueDate;

  /// No description provided for @dueNone.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get dueNone;

  /// No description provided for @due7.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get due7;

  /// No description provided for @due14.
  ///
  /// In en, this message translates to:
  /// **'14 days'**
  String get due14;

  /// No description provided for @due30.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get due30;

  /// No description provided for @catGeneralSale.
  ///
  /// In en, this message translates to:
  /// **'General sale'**
  String get catGeneralSale;

  /// No description provided for @catStock.
  ///
  /// In en, this message translates to:
  /// **'Stock purchase'**
  String get catStock;

  /// No description provided for @catFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get catFood;

  /// No description provided for @catUtilities.
  ///
  /// In en, this message translates to:
  /// **'Utilities'**
  String get catUtilities;

  /// No description provided for @catTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get catTransport;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// No description provided for @recordSaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Record sale'**
  String get recordSaleTitle;

  /// No description provided for @recordExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Record expense'**
  String get recordExpenseTitle;

  /// No description provided for @recordPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get recordPaymentTitle;

  /// No description provided for @editEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get editEntryTitle;

  /// No description provided for @reminderSubject.
  ///
  /// In en, this message translates to:
  /// **'Payment reminder'**
  String get reminderSubject;

  /// No description provided for @reminderMessage.
  ///
  /// In en, this message translates to:
  /// **'Hello {customer},\n\nThis is a friendly reminder from {shop}.\n\nOutstanding balance: {amount}\n\nPlease settle this when you can. Thank you for your business.\n\n{shop}'**
  String reminderMessage(String shop, String customer, String amount);

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the share sheet.'**
  String get shareFailed;

  /// No description provided for @deleteCustomer.
  ///
  /// In en, this message translates to:
  /// **'Delete customer'**
  String get deleteCustomer;

  /// No description provided for @deleteCustomerBlocked.
  ///
  /// In en, this message translates to:
  /// **'This customer still has a balance or ledger history.'**
  String get deleteCustomerBlocked;

  /// No description provided for @deleteCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this customer?'**
  String get deleteCustomerTitle;

  /// No description provided for @deleteCustomerBody.
  ///
  /// In en, this message translates to:
  /// **'They will disappear from the credit list.'**
  String get deleteCustomerBody;

  /// No description provided for @syncDetail.
  ///
  /// In en, this message translates to:
  /// **'Works fully offline. These changes stay on this phone until you sync them later.'**
  String get syncDetail;

  /// No description provided for @owedSince.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String owedSince(String date);

  /// No description provided for @dueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueOn(String date);

  /// No description provided for @profit.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get profit;

  /// No description provided for @loss.
  ///
  /// In en, this message translates to:
  /// **'Loss'**
  String get loss;

  /// No description provided for @periodSummary.
  ///
  /// In en, this message translates to:
  /// **'{shop}\n{rangeLabel}: {start} – {end}\n\n{salesLabel}: {sales}\n{expensesLabel}: {expenses}\n{netLabel}: {net}'**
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
  );

  /// No description provided for @noOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Nothing owed right now.'**
  String get noOutstanding;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @paymentChannel.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get paymentChannel;

  /// No description provided for @walletTotal.
  ///
  /// In en, this message translates to:
  /// **'Wallets'**
  String get walletTotal;

  /// No description provided for @includesCreditSales.
  ///
  /// In en, this message translates to:
  /// **'Sales include credit. Net cash does not, until it is paid.'**
  String get includesCreditSales;

  /// No description provided for @entryNotFound.
  ///
  /// In en, this message translates to:
  /// **'That entry is no longer on this phone.'**
  String get entryNotFound;

  /// No description provided for @creditBelowPayments.
  ///
  /// In en, this message translates to:
  /// **'This change would make the balance negative. Adjust the repayments first.'**
  String get creditBelowPayments;

  /// No description provided for @creditNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Credit is only for a sale that is not paid yet.'**
  String get creditNotAllowed;

  /// No description provided for @futureDate.
  ///
  /// In en, this message translates to:
  /// **'Choose today or an earlier date.'**
  String get futureDate;

  /// No description provided for @partialPaymentHint.
  ///
  /// In en, this message translates to:
  /// **'Enter what you received. A partial payment is fine.'**
  String get partialPaymentHint;

  /// No description provided for @maxPayable.
  ///
  /// In en, this message translates to:
  /// **'Owed {amount}'**
  String maxPayable(String amount);

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No credit history yet.'**
  String get historyEmpty;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @offlineReady.
  ///
  /// In en, this message translates to:
  /// **'Offline book'**
  String get offlineReady;

  /// No description provided for @customersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} customers'**
  String customersCount(int count);

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backupTitle;

  /// No description provided for @backupBody.
  ///
  /// In en, this message translates to:
  /// **'Save a copy of this phone\'s book — shop name, customers, sales, expenses, and credit. When the share sheet opens, store the file somewhere else, such as Drive or another phone.'**
  String get backupBody;

  /// No description provided for @createBackup.
  ///
  /// In en, this message translates to:
  /// **'Create backup'**
  String get createBackup;

  /// No description provided for @restoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreTitle;

  /// No description provided for @restoreBody.
  ///
  /// In en, this message translates to:
  /// **'Replace this phone\'s book with a backup file. Entries written after that backup are removed.'**
  String get restoreBody;

  /// No description provided for @restoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore backup'**
  String get restoreBackup;

  /// No description provided for @restoreBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace this phone\'s book?'**
  String get restoreBackupTitle;

  /// No description provided for @restoreBackupBody.
  ///
  /// In en, this message translates to:
  /// **'Everything on this phone will be replaced by the backup. This cannot be undone.'**
  String get restoreBackupBody;

  /// No description provided for @restoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreAction;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create the backup.'**
  String get backupFailed;

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not restore that file.'**
  String get restoreFailed;

  /// No description provided for @backupNotValid.
  ///
  /// In en, this message translates to:
  /// **'That file is not a Sayin backup.'**
  String get backupNotValid;

  /// No description provided for @backupTooNew.
  ///
  /// In en, this message translates to:
  /// **'That backup was made by a newer Sayin. Update the app, then try again.'**
  String get backupTooNew;

  /// No description provided for @backupCorrupt.
  ///
  /// In en, this message translates to:
  /// **'That backup file is damaged.'**
  String get backupCorrupt;

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Book restored on this phone.'**
  String get backupRestored;

  /// No description provided for @restoringBackup.
  ///
  /// In en, this message translates to:
  /// **'Restoring your book…'**
  String get restoringBackup;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'my'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'my':
      return AppLocalizationsMy();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

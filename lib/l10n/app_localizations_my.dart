// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Burmese (`my`).
class AppLocalizationsMy extends AppLocalizations {
  AppLocalizationsMy([String locale = 'my']) : super(locale);

  @override
  String get appTitle => 'စာရင်း';

  @override
  String get home => 'ပင်မ';

  @override
  String get creditLedger => 'အကြွေးစာရင်း';

  @override
  String get reports => 'အစီရင်ခံစာ';

  @override
  String get todaySales => 'ယနေ့အရောင်း';

  @override
  String get todayExpenses => 'ယနေ့အသုံးစရိတ်';

  @override
  String get netCash => 'ယနေ့လက်ကျန်ငွေ';

  @override
  String get outstandingCredit => 'အကြွေးရရန်ရှိငွေ';

  @override
  String get paymentBreakdown => 'ယနေ့ငွေပေးချေမှု';

  @override
  String get cash => 'ငွေသား';

  @override
  String get digitalWallets => 'ဒစ်ဂျစ်တယ်ပိုက်ဆံအိတ်';

  @override
  String get kbzPay => 'KBZPay';

  @override
  String get waveMoney => 'Wave Money';

  @override
  String get ayaPay => 'AYA Pay';

  @override
  String get credit => 'အကြွေး';

  @override
  String get addSale => 'အရောင်း';

  @override
  String get addExpense => 'အသုံးစရိတ်';

  @override
  String get recent => 'မကြာသေးမီက';

  @override
  String get noTransactions => 'မှတ်တမ်းမရှိသေးပါ';

  @override
  String get emptyTransactionsHint =>
      'အရောင်း သို့မဟုတ် အသုံးစရိတ်ကို နှိပ်ပြီး ပထမဆုံးစာရင်းတင်ပါ။';

  @override
  String get amount => 'ငွေပမာဏ';

  @override
  String get sale => 'အရောင်း';

  @override
  String get expense => 'အသုံးစရိတ်';

  @override
  String get repayment => 'အကြွေးပြန်ဆပ်';

  @override
  String get category => 'အမျိုးအစား';

  @override
  String get note => 'မှတ်ချက်';

  @override
  String get noteHint => 'မှတ်ချက် (မထည့်လည်းရသည်)';

  @override
  String get save => 'သိမ်းမည်';

  @override
  String get cancel => 'မလုပ်တော့ပါ';

  @override
  String get customer => 'ဖောက်သည်';

  @override
  String get selectCustomer => 'ဖောက်သည်ရွေးပါ';

  @override
  String get newCustomer => 'ဖောက်သည်အသစ်';

  @override
  String get customerName => 'အမည်';

  @override
  String get phoneNumber => 'ဖုန်းနံပါတ်';

  @override
  String get phoneHint => '၀၉...';

  @override
  String get recordPayment => 'ငွေပြန်သွင်းမည်';

  @override
  String get sendReminder => 'သတိပေးစာပို့မည်';

  @override
  String get balance => 'လက်ကျန်';

  @override
  String get highestDebt => 'အကြွေးအများဆုံး';

  @override
  String get oldestDue => 'အကြာဆုံးအကြွေး';

  @override
  String get noCustomers => 'ဖောက်သည်မရှိသေးပါ';

  @override
  String get emptyCustomersHint =>
      'အကြွေးဖြင့်အရောင်းကို မှတ်လိုက်လျှင် ဖောက်သည်ကို ဤနေရာတွင် ပြပါမည်။';

  @override
  String get transactionHistory => 'မှတ်တမ်း';

  @override
  String get creditGiven => 'အကြွေးပေးထား';

  @override
  String get shopName => 'ဆိုင်အမည်';

  @override
  String get editShopName => 'ဆိုင်အမည်ပြင်မည်';

  @override
  String get setShopName => 'ဆိုင်အမည်ထည့်ပါ';

  @override
  String get setShopNameHint => 'အကြွေးသတိပေးစာတွင် ပါမည်။';

  @override
  String get shopNameHint => 'ဥပမာ — မလှကုန်စုံဆိုင်';

  @override
  String get daily => 'နေ့စဉ်';

  @override
  String get weekly => 'အပတ်စဉ်';

  @override
  String get monthly => 'လစဉ်';

  @override
  String get profitLoss => 'အမြတ်နှင့်အရှုံး';

  @override
  String get exportCsv => 'CSV ထုတ်မည်';

  @override
  String get shareSummary => 'အနှစ်ချုပ်မျှဝေမည်';

  @override
  String pendingSync(int count) {
    return 'ဖုန်းထဲတွင် သိမ်းထားသော ပြင်ဆင်ချက် $count ခု';
  }

  @override
  String get savedOffline => 'ဖုန်းထဲတွင် သိမ်းပြီးပါပြီ';

  @override
  String get updatedOffline => 'ဖုန်းထဲတွင် ပြင်ပြီးပါပြီ';

  @override
  String get deletedOffline => 'ဖုန်းထဲမှ ဖျက်ပြီးပါပြီ';

  @override
  String get delete => 'ဖျက်မည်';

  @override
  String get deleteTransactionTitle => 'ဤမှတ်တမ်းကို ဖျက်မလား';

  @override
  String get deleteTransactionBody => 'ဤစာရင်းကို ဖုန်းထဲမှ ဖယ်ပါမည်။';

  @override
  String get paymentExceedsBalance =>
      'ပေးချေမည့်ပမာဏသည် လက်ကျန်အကြွေးထက် များနေပါသည်။';

  @override
  String get invalidAmount => 'သုညထက်ကြီးသော ငွေပမာဏထည့်ပါ။';

  @override
  String get customerRequired =>
      'အကြွေးအတွက် ဖောက်သည်ရွေးပါ၊ သို့မဟုတ် အမည်နှင့် ဖုန်းထည့်ပါ။';

  @override
  String get nameRequired => 'အမည်ထည့်ပါ။';

  @override
  String get phoneRequired => 'ဂဏန်း ၆ လုံးမှ ၁၅ လုံးအထိ ဖုန်းနံပါတ်ထည့်ပါ။';

  @override
  String get searchCustomers => 'အမည် သို့မဟုတ် ဖုန်းဖြင့်ရှာပါ';

  @override
  String get withBalance => 'အကြွေးရှိသူ';

  @override
  String get allCustomers => 'အားလုံး';

  @override
  String get sales => 'အရောင်း';

  @override
  String get expenses => 'အသုံးစရိတ်';

  @override
  String get net => 'အသားတင်';

  @override
  String get noReportData => 'ဤကာလတွင် အရောင်း၊ အသုံးစရိတ် မရှိသေးပါ။';

  @override
  String get defaultShopName => 'ကျွန်ုပ်၏ဆိုင်';

  @override
  String get edit => 'ပြင်မည်';

  @override
  String get today => 'ယနေ့';

  @override
  String get yesterday => 'မနေ့';

  @override
  String get pickDate => 'ရက်ရွေးပါ';

  @override
  String get dueDate => 'ပေးရန်ရက်';

  @override
  String get dueNone => 'ပေးရန်ရက်မသတ်မှတ်ပါ';

  @override
  String get due7 => '၇ ရက်';

  @override
  String get due14 => '၁၄ ရက်';

  @override
  String get due30 => '၃၀ ရက်';

  @override
  String get catGeneralSale => 'အထွေထွေအရောင်း';

  @override
  String get catStock => 'ကုန်ပစ္စည်းဝယ်ယူခြင်း';

  @override
  String get catFood => 'စားသောက်ကုန်';

  @override
  String get catUtilities => 'မီး၊ ရေ၊ ဖုန်းဘေလ်';

  @override
  String get catTransport => 'သယ်ယူပို့ဆောင်ရေး';

  @override
  String get catOther => 'အခြား';

  @override
  String get recordSaleTitle => 'အရောင်းမှတ်ရန်';

  @override
  String get recordExpenseTitle => 'အသုံးစရိတ်မှတ်ရန်';

  @override
  String get recordPaymentTitle => 'ငွေပြန်သွင်းရန်';

  @override
  String get editEntryTitle => 'မှတ်တမ်းပြင်ရန်';

  @override
  String get reminderSubject => 'အကြွေးသတိပေးစာ';

  @override
  String reminderMessage(String shop, String customer, String amount) {
    return 'မင်္ဂလာပါ။\n\n$shop မှ $customer ထံ အကြွေးသတိပေးစာ ပေးပို့ပါသည်။\n\nလက်ကျန်အကြွေး — $amount\n\nအဆင်ပြေသည့်အချိန်တွင် ပြန်လည်ပေးချေပေးပါရန် လေးစားစွာ မေတ္တာရပ်ခံအပ်ပါသည်။\n\nကျေးဇူးတင်ပါသည်။\n$shop';
  }

  @override
  String get shareFailed => 'မျှဝေရန်စာမျက်နှာကို ဖွင့်၍မရပါ။';

  @override
  String get deleteCustomer => 'ဖောက်သည်ဖျက်မည်';

  @override
  String get deleteCustomerBlocked =>
      'အကြွေးကျန် သို့မဟုတ် စာရင်းမှတ်တမ်း ရှိသေးသောကြောင့် မဖျက်နိုင်ပါ။';

  @override
  String get deleteCustomerTitle => 'ဤဖောက်သည်ကို ဖျက်မလား';

  @override
  String get deleteCustomerBody => 'အကြွေးစာရင်းထဲမှ ပျောက်သွားပါမည်။';

  @override
  String get syncDetail =>
      'အင်တာနက်မလိုဘဲ သုံးနိုင်ပါသည်။ ပြင်ဆင်ချက်များကို ဖုန်းထဲတွင် သိမ်းထားပြီး နောက်မှ ပို့နိုင်ပါသည်။';

  @override
  String owedSince(String date) {
    return '$date ကတည်းက';
  }

  @override
  String dueOn(String date) {
    return 'ပေးရန် $date';
  }

  @override
  String get profit => 'အမြတ်';

  @override
  String get loss => 'အရှုံး';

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
  String get noOutstanding => 'လက်ကျန်အကြွေး မရှိပါ။';

  @override
  String get close => 'ပိတ်မည်';

  @override
  String get paymentChannel => 'ငွေပေးချေမှု';

  @override
  String get walletTotal => 'ပိုက်ဆံအိတ်';

  @override
  String get includesCreditSales =>
      'အရောင်းတွင် အကြွေးပါဝင်သည်။ ငွေသားလက်ကျန်တွင် ပြန်ဆပ်မှသာ ပါသည်။';

  @override
  String get entryNotFound => 'ဤမှတ်တမ်းကို ဖုန်းထဲတွင် မတွေ့တော့ပါ။';

  @override
  String get creditBelowPayments =>
      'ဤသို့ပြင်လျှင် လက်ကျန်အနုတ်ဖြစ်သွားပါမည်။ ပြန်ဆပ်မှတ်တမ်းကို အရင်ပြင်ပါ။';

  @override
  String get creditNotAllowed =>
      'အကြွေးကို မရှင်းရသေးသော အရောင်းအတွက်သာ သုံးပါ။';

  @override
  String get futureDate => 'ယနေ့ သို့မဟုတ် ယခင်ရက်ကို ရွေးပါ။';

  @override
  String get partialPaymentHint =>
      'လက်ခံရရှိသည့်ပမာဏထည့်ပါ။ တစ်စိတ်တစ်ပိုင်းလည်း ရပါသည်။';

  @override
  String maxPayable(String amount) {
    return 'ပေးရန် $amount';
  }

  @override
  String get historyEmpty => 'အကြွေးမှတ်တမ်းမရှိသေးပါ။';

  @override
  String get language => 'ဘာသာစကား';

  @override
  String get offlineReady => 'အော့ဖ်လိုင်းစာရင်း';

  @override
  String customersCount(int count) {
    return 'ဖောက်သည် $count ဦး';
  }

  @override
  String get backupTitle => 'အရန်သိမ်း';

  @override
  String get backupBody =>
      'ဤဖုန်းထဲရှိ စာရင်း — ဆိုင်အမည်၊ ဖောက်သည်၊ အရောင်း၊ အသုံးစရိတ်နှင့် အကြွေး — ကို ဖိုင်တစ်ခုအဖြစ် သိမ်းပါ။ မျှဝေစာမျက်နှာပွင့်လာလျှင် Drive သို့မဟုတ် အခြားဖုန်းတွင် သိမ်းထားပါ။';

  @override
  String get createBackup => 'အရန်ဖိုင်လုပ်မည်';

  @override
  String get restoreTitle => 'ပြန်ထားမည်';

  @override
  String get restoreBody =>
      'အရန်ဖိုင်ဖြင့် ဤဖုန်းစာရင်းကို အစားထိုးပါသည်။ အရန်သိမ်းပြီးနောက် ရေးထားသော မှတ်တမ်းများ ပျောက်ပါမည်။';

  @override
  String get restoreBackup => 'အရန်ဖိုင်မှ ပြန်ထားမည်';

  @override
  String get restoreBackupTitle => 'ဤဖုန်းစာရင်းကို အစားထိုးမလား';

  @override
  String get restoreBackupBody =>
      'ဖုန်းထဲရှိ စာရင်းအားလုံးကို အရန်ဖိုင်ဖြင့် အစားထိုးပါမည်။ ဤလုပ်ဆောင်ချက်ကို ပြန်ပြင်၍မရပါ။';

  @override
  String get restoreAction => 'ပြန်ထားမည်';

  @override
  String get backupFailed => 'အရန်ဖိုင် လုပ်၍မရပါ။';

  @override
  String get restoreFailed => 'ထိုဖိုင်ကို ပြန်ထား၍မရပါ။';

  @override
  String get backupNotValid => 'ထိုဖိုင်သည် စာရင်းအရန်ဖိုင် မဟုတ်ပါ။';

  @override
  String get backupTooNew =>
      'ထိုအရန်ဖိုင်ကို စာရင်းအက်ပ် ဗားရှင်းအသစ်ဖြင့် လုပ်ထားသည်။ အက်ပ်ကို အပ်ဒိတ်လုပ်ပြီးမှ ပြန်စမ်းပါ။';

  @override
  String get backupCorrupt => 'ထိုအရန်ဖိုင် ပျက်စီးနေပါသည်။';

  @override
  String get backupRestored => 'စာရင်းကို ဖုန်းထဲတွင် ပြန်ထားပြီးပါပြီ။';

  @override
  String get restoringBackup => 'စာရင်းကို ပြန်ထားနေပါသည်…';
}

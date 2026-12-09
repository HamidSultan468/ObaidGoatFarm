// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'Chawli Smart Farms';

  @override
  String get appTagline => 'ترقی · انتظام · زیادہ کمائیں';

  @override
  String get loginEmailLabel => 'ای میل';

  @override
  String get loginPasswordLabel => 'پاس ورڈ';

  @override
  String get loginButton => 'لاگ ان';

  @override
  String get loginEmailRequired => 'ای میل درکار ہے';

  @override
  String get loginEmailInvalid => 'درست ای میل درج کریں';

  @override
  String get loginPasswordRequired => 'پاس ورڈ درکار ہے';

  @override
  String get loginShowPassword => 'پاس ورڈ دکھائیں';

  @override
  String get loginHidePassword => 'پاس ورڈ چھپائیں';

  @override
  String get mfaPrompt => 'اپنی تصدیقی ایپ سے 6 ہندسوں کا کوڈ درج کریں';

  @override
  String get mfaVerifyButton => 'تصدیق کریں';

  @override
  String get mfaBackToLogin => 'لاگ ان پر واپس جائیں';

  @override
  String get navDashboard => 'ڈیش بورڈ';

  @override
  String get navHouseholdAccounts => 'گھریلو کھاتے';

  @override
  String get navMyRecords => 'میرے ریکارڈز';

  @override
  String get navGoatFarm => 'بکری فارم';

  @override
  String get navCrops => 'زراعت';

  @override
  String get navLandRecords => 'زمین کے ریکارڈز';

  @override
  String get navInventory => 'انوینٹری';

  @override
  String get navMilkRecords => 'دودھ کا ریکارڈ';

  @override
  String get navContacts => 'گاہک اور سپلائرز';

  @override
  String get navAccounts => 'بینک اور کھاتے';

  @override
  String get navInvoices => 'انوائسز';

  @override
  String get navReports => 'رپورٹس اور تجزیات';

  @override
  String get navSavedReports => 'محفوظ شدہ رپورٹس';

  @override
  String get navAiAssistant => 'مصنوعی ذہانت معاون';

  @override
  String get navNotifications => 'اطلاعات';

  @override
  String get navCalculator => 'کیلکولیٹر';

  @override
  String get navStaff => 'عملہ';

  @override
  String get navSettings => 'ترتیبات';

  @override
  String get navAdminConsole => 'ایڈمن کنسول';

  @override
  String get navHelp => 'مدد اور سپورٹ';

  @override
  String get navAbout => 'تعارف';

  @override
  String get searchHint => 'کچھ بھی تلاش کریں...';

  @override
  String searchNoResults(String query) {
    return '“$query” کے لیے کچھ نہیں ملا';
  }

  @override
  String get searchNoResultsHint => 'کوئی اور لفظ یا ہجے آزمائیں۔';

  @override
  String get openMenu => 'مینو کھولیں';

  @override
  String get logOut => 'لاگ آؤٹ';

  @override
  String get dashboardTitle => 'ڈیش بورڈ';

  @override
  String get settingsTitle => 'ترتیبات';

  @override
  String get settingsAccountSection => 'اکاؤنٹ';

  @override
  String get settingsSecuritySection => 'ملٹی فیکٹر تصدیق';

  @override
  String get settingsSessionsSection => 'فعال سیشنز';

  @override
  String get notBuiltYet => 'یہ ماڈیول ابھی تیار نہیں ہوا۔';

  @override
  String get createWorkspaceTitle => 'اپنا ورک اسپیس بنائیں';

  @override
  String get createWorkspaceSubtitle =>
      'ورک اسپیس میں آپ کے اکاؤنٹس، فارم اور زمین کے ریکارڈ محفوظ ہوتے ہیں۔ آپ بعد میں دوسروں کو بھی شامل کر سکتے ہیں۔';

  @override
  String get createWorkspaceNameLabel => 'ورک اسپیس کا نام';

  @override
  String get createWorkspaceButton => 'ورک اسپیس بنائیں';

  @override
  String get cancel => 'منسوخ کریں';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get confirm => 'تصدیق کریں';

  @override
  String get enable => 'فعال کریں';

  @override
  String get disable => 'غیر فعال کریں';

  @override
  String get revoke => 'منسوخ کریں';

  @override
  String get refresh => 'تازہ کریں';

  @override
  String get appSubtitle => 'بکریوں اور زراعت کا انتظام';

  @override
  String get roleOwner => 'مالک';

  @override
  String get roleAdmin => 'ایڈمن';

  @override
  String get roleManager => 'مینیجر';

  @override
  String get roleAccountant => 'اکاؤنٹنٹ';

  @override
  String get roleStaff => 'عملہ';

  @override
  String get roleViewer => 'ناظر';

  @override
  String get roleSuperAdmin => 'سپر ایڈمن';

  @override
  String get searchWorkspaceSuffix => 'ورک اسپیس';

  @override
  String get renameWorkspace => 'ورک اسپیس کا نام بدلیں';

  @override
  String get nameLabel => 'نام';

  @override
  String get couldNotRenameWorkspace => 'ورک اسپیس کا نام نہیں بدلا جا سکا۔';

  @override
  String get switchWorkspace => 'ورک اسپیس تبدیل کریں';

  @override
  String get syncOffline =>
      'ابھی انٹرنیٹ نہیں ہے۔ انٹرنیٹ آتے ہی یہ خود بخود بھیج دیے جائیں گے۔';

  @override
  String syncOfflinePending(int count) {
    return 'آف لائن · $count زیر التواء';
  }

  @override
  String syncNeedAttention(int count) {
    return '$count توجہ طلب';
  }

  @override
  String syncSyncing(int count) {
    return '$count ہم آہنگ ہو رہے ہیں…';
  }

  @override
  String get syncPendingTitle => 'زیر التواء ہم آہنگی';

  @override
  String get syncNow => 'ابھی ہم آہنگ کریں';

  @override
  String get syncNoConnection =>
      'اس وقت کنکشن نہیں ہے۔ انٹرنیٹ بحال ہوتے ہی یہ خود بخود بھیج دیے جائیں گے۔';

  @override
  String get syncNothingPending => 'کچھ زیر التواء نہیں — سب ہم آہنگ ہے۔';

  @override
  String get syncRetryNow => 'دوبارہ کوشش کریں';

  @override
  String get syncDiscard => 'مسترد کریں';

  @override
  String get testModeBanner =>
      'ٹیسٹ موڈ — لاگ ان چھوڑ دیا گیا ہے۔ اس ورژن کو اصل استعمال کے لیے ہرگز جاری نہ کریں۔';

  @override
  String confidentialFooter(String name) {
    return '$name · خفیہ · صرف اندرونی استعمال کے لیے';
  }

  @override
  String get bottomHome => 'ہوم';

  @override
  String get bottomGoats => 'بکریاں';

  @override
  String get quickActions => 'فوری اقدامات';

  @override
  String get timeJustNow => 'ابھی ابھی';

  @override
  String timeMinutesAgo(int count) {
    return '$count منٹ پہلے';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count گھنٹے پہلے';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count دن پہلے';
  }

  @override
  String get viewAll => 'سب دیکھیں';

  @override
  String get open => 'کھولیں';

  @override
  String get viewDetails => 'تفصیل دیکھیں';

  @override
  String get done => 'مکمل';

  @override
  String get close => 'بند کریں';

  @override
  String get unknown => 'نامعلوم';

  @override
  String get kpiTotalGoats => 'کل بکریاں';

  @override
  String kpiHealthy(int count) {
    return 'صحت مند: $count';
  }

  @override
  String kpiNeedsAttention(int count) {
    return 'توجہ طلب: $count';
  }

  @override
  String get kpiGrowing => 'زیرِ کاشت';

  @override
  String get kpiTotalIncome => 'کل آمدن';

  @override
  String get kpiTotalExpenses => 'کل اخراجات';

  @override
  String footerRights(String name, int year) {
    return '$name © $year۔ جملہ حقوق محفوظ ہیں۔';
  }

  @override
  String get footerTagline => 'محفوظ • قابلِ اعتماد • پیشہ ورانہ';

  @override
  String summaryHouseholdNet(String amount) {
    return '$amount خالص';
  }

  @override
  String get summaryLandManagement => 'زمین کا انتظام';

  @override
  String summaryPlots(int count) {
    return '$count پلاٹ';
  }

  @override
  String get summaryMilkRecord => 'دودھ کا ریکارڈ';

  @override
  String summaryLitersPerDay(String value) {
    return '$value لیٹر/دن';
  }

  @override
  String get summaryOpen => 'کھولیں';

  @override
  String summaryGrowing(int count) {
    return '$count زیرِ کاشت';
  }

  @override
  String get qaNewIncome => 'نئی آمدن';

  @override
  String get qaNewExpense => 'نیا خرچ';

  @override
  String get qaAddGoat => 'بکری شامل کریں';

  @override
  String get qaAddCrop => 'فصل شامل کریں';

  @override
  String get qaScanDocument => 'دستاویز اسکین کریں';

  @override
  String get qaInviteMember => 'رکن کو مدعو کریں';

  @override
  String get qaBackupNow => 'ابھی بیک اپ لیں';

  @override
  String get backupCompleted => 'بیک اپ مکمل ہو گیا۔';

  @override
  String get couldNotBackUp => 'اس وقت بیک اپ نہیں لیا جا سکا۔';

  @override
  String get couldNotLoadNotifications => 'اطلاعات لوڈ نہیں ہو سکیں۔';

  @override
  String get noUnreadNotifications => 'کوئی غیر پڑھی اطلاع نہیں۔';

  @override
  String get couldNotLoadMilkRecords => 'دودھ کا ریکارڈ لوڈ نہیں ہو سکا۔';

  @override
  String get noMilkRecords30d => 'پچھلے 30 دنوں میں دودھ کا کوئی ریکارڈ نہیں۔';

  @override
  String litersValue(String value) {
    return '$value لیٹر';
  }

  @override
  String get milkAvgPerDay => 'اوسط / دن';

  @override
  String get milkTotal30d => 'کل (30 دن)';

  @override
  String get topExpensesTitle => 'سب سے بڑے اخراجات';

  @override
  String get couldNotLoadExpenses => 'اخراجات لوڈ نہیں ہو سکے۔';

  @override
  String get noExpensesPeriod => 'اس مدت میں کوئی خرچ درج نہیں۔';

  @override
  String get couldNotLoadFarmData => 'فارم کا ڈیٹا لوڈ نہیں ہو سکا۔';

  @override
  String get gfStatTotal => 'کل';

  @override
  String get gfStatHealthy => 'صحت مند';

  @override
  String get gfStatAttention => 'توجہ طلب';

  @override
  String get gfStatBirths => 'پیدائشیں (ماہ)';

  @override
  String get gfNothingDue => 'اگلے 30 دنوں میں کچھ واجب نہیں۔';

  @override
  String gfKiddingTask(String dam) {
    return 'بچے کی پیدائش · $dam';
  }

  @override
  String get wTitle => 'موسم کی پیشگوئی';

  @override
  String get wSetFarmLocation => 'فارم کا مقام مقرر کریں';

  @override
  String get wCityCountry => 'شہر، ملک';

  @override
  String get wLocationHint => 'مثلاً لاہور، پاکستان';

  @override
  String get wSetLocation => 'مقام مقرر کریں';

  @override
  String get wCouldNotSet => 'یہ مقام مقرر نہیں ہو سکا۔';

  @override
  String get wCouldNotLoad => 'موسم کی معلومات لوڈ نہیں ہو سکیں۔';

  @override
  String get wNoLocation => 'ابھی تک کوئی مقام مقرر نہیں۔';

  @override
  String wHumidity(String condition, int percent) {
    return '$condition · نمی $percent%';
  }

  @override
  String get wTaglineStorm => 'شدید موسم — ریوڑ کو محفوظ کریں اور پناہ دیں';

  @override
  String get wTaglineRain => 'بارش متوقع ہے — اندرونی کام کی منصوبہ بندی کریں';

  @override
  String get wTaglineHot =>
      'شدید گرمی — ریوڑ کے لیے سایہ اور پانی یقینی بنائیں';

  @override
  String get wTaglineGood => 'کھیتی باڑی کے لیے اچھا موسم';

  @override
  String get wxClear => 'صاف';

  @override
  String get wxMostlyClear => 'زیادہ تر صاف';

  @override
  String get wxPartlyCloudy => 'جزوی ابر آلود';

  @override
  String get wxOvercast => 'ابر آلود';

  @override
  String get wxFog => 'دھند';

  @override
  String get wxLightDrizzle => 'ہلکی پھوار';

  @override
  String get wxDrizzle => 'پھوار';

  @override
  String get wxDenseDrizzle => 'گھنی پھوار';

  @override
  String get wxLightRain => 'ہلکی بارش';

  @override
  String get wxRain => 'بارش';

  @override
  String get wxHeavyRain => 'موسلا دھار بارش';

  @override
  String get wxLightSnow => 'ہلکی برف باری';

  @override
  String get wxSnow => 'برف باری';

  @override
  String get wxHeavySnow => 'شدید برف باری';

  @override
  String get wxRainShowers => 'بارش کی بوچھاڑیں';

  @override
  String get wxViolentShowers => 'شدید بوچھاڑیں';

  @override
  String get wxThunderstorm => 'آندھی طوفان';

  @override
  String get wxThunderstormHail => 'ژالہ باری کے ساتھ آندھی';

  @override
  String get wxUnknown => 'نامعلوم';

  @override
  String get financialOverviewTitle => 'مالی جائزہ';

  @override
  String get periodThisMonth => 'اس مہینے';

  @override
  String get periodLast3Months => 'پچھلے 3 مہینے';

  @override
  String get periodThisYear => 'اس سال';

  @override
  String get couldNotLoadFinancialReport => 'مالی رپورٹ لوڈ نہیں ہو سکی۔';

  @override
  String get noActivityPeriod => 'اس مدت میں ابھی کوئی سرگرمی نہیں۔';

  @override
  String get legendIncome => 'آمدن';

  @override
  String get legendExpenses => 'اخراجات';

  @override
  String get legendProfit => 'منافع';

  @override
  String get tipsTitle => 'مشورے';

  @override
  String get tipBiggestExpense => 'سب سے بڑا خرچ';

  @override
  String tipBiggestExpenseDetail(String name) {
    return 'اس مدت میں $name آپ کا سب سے بڑا خرچ ہے۔';
  }

  @override
  String get tipBiggestIncome => 'آمدن کا سب سے بڑا ذریعہ';

  @override
  String tipBiggestIncomeDetail(String name) {
    return 'اس مدت میں $name آپ کی آمدن کا سب سے بڑا ذریعہ ہے۔';
  }

  @override
  String get tipExpensesUp => 'اخراجات بڑھ گئے';

  @override
  String tipExpensesUpDetail(String percent) {
    return 'اخراجات پچھلے مہینے کے مقابلے میں $percent% بڑھ گئے۔';
  }

  @override
  String get tipExpensesDown => 'اخراجات کم ہو گئے';

  @override
  String tipExpensesDownDetail(String percent) {
    return 'اخراجات پچھلے مہینے کے مقابلے میں $percent% کم ہو گئے۔';
  }

  @override
  String get tipIncomeUp => 'آمدن بڑھ گئی';

  @override
  String tipIncomeUpDetail(String percent) {
    return 'آمدن پچھلے مہینے کے مقابلے میں $percent% بڑھ گئی۔';
  }

  @override
  String get tipIncomeDown => 'آمدن کم ہو گئی';

  @override
  String tipIncomeDownDetail(String percent) {
    return 'آمدن پچھلے مہینے کے مقابلے میں $percent% کم ہو گئی۔';
  }

  @override
  String get couldNotLoadCrops => 'فصلیں لوڈ نہیں ہو سکیں۔';

  @override
  String get noCropsGrowing => 'اس وقت کوئی فصل زیرِ کاشت نہیں۔';

  @override
  String agricultureGrowingCount(int count) {
    return '$count فصلیں زیرِ کاشت';
  }

  @override
  String get unitSquareFoot => 'مربع فٹ';

  @override
  String get unitSquareMeter => 'مربع میٹر';

  @override
  String get unitMarla => 'مرلہ';

  @override
  String get unitKanal => 'کنال';

  @override
  String get unitAcre => 'ایکڑ';

  @override
  String get unitHectare => 'ہیکٹر';

  @override
  String get couldNotLoadInventory => 'انوینٹری لوڈ نہیں ہو سکی۔';

  @override
  String get allStockHealthy => 'اسٹاک کی تمام سطحیں ٹھیک ہیں۔';

  @override
  String lowStockItemLow(String name) {
    return '$name کم ہے';
  }

  @override
  String lowStockSubtitle(String quantity, String unit, String threshold) {
    return '$quantity $unit باقی (حد $threshold $unit)';
  }

  @override
  String get csNotificationsTitle => 'گاہکوں اور سپلائرز کی اطلاعات';

  @override
  String get noContactActivity => 'گاہکوں یا سپلائرز کی کوئی نئی سرگرمی نہیں۔';

  @override
  String get staffNotificationsTitle => 'عملے کی اطلاعات';

  @override
  String get couldNotLoadTasks => 'کام لوڈ نہیں ہو سکے۔';

  @override
  String get noOpenTasks => 'کوئی کھلا کام نہیں۔';

  @override
  String staffDueStatus(String date, String status) {
    return 'آخری تاریخ $date · $status';
  }

  @override
  String get taskStatusPending => 'زیر التواء';

  @override
  String get taskStatusInProgress => 'جاری';

  @override
  String get taskStatusDone => 'مکمل';

  @override
  String get taskPriorityLow => 'کم';

  @override
  String get taskPriorityMedium => 'درمیانی';

  @override
  String get taskPriorityHigh => 'زیادہ';

  @override
  String get recentTransactionsTitle => 'حالیہ لین دین';

  @override
  String get couldNotLoadTransactions => 'لین دین لوڈ نہیں ہو سکا۔';

  @override
  String get noTransactionsYet => 'ابھی کوئی لین دین درج نہیں۔';

  @override
  String get colDate => 'تاریخ';

  @override
  String get colDescription => 'تفصیل';

  @override
  String get colAmount => 'رقم';

  @override
  String get etManual => 'دستی';

  @override
  String get etIncome => 'آمدن';

  @override
  String get etExpense => 'خرچ';

  @override
  String get etTransfer => 'منتقلی';

  @override
  String get etInvoice => 'انوائس';

  @override
  String get etPaymentReceived => 'موصول ادائیگی';

  @override
  String get etPaymentMade => 'کی گئی ادائیگی';

  @override
  String get etOpeningBalance => 'ابتدائی بیلنس';

  @override
  String get etRecurring => 'بار بار';

  @override
  String get topBusinessesTitle =>
      'سرفہرست 3 کاروبار — تازہ ترین بین الاقوامی اپ ڈیٹس';

  @override
  String get topBusinessesShortTitle => 'سرفہرست 3 کاروبار';

  @override
  String get couldNotLoadTips => 'مشورے لوڈ نہیں ہو سکے۔';

  @override
  String get noTipsYet => 'ابھی کوئی مشورہ شامل نہیں۔';

  @override
  String get readMore => 'مزید پڑھیں';

  @override
  String get catDairyFarm => 'ڈیری فارم';

  @override
  String get layoutEditing =>
      'ترتیب میں تبدیلی — ویجٹس کو گھسیٹ کر ترتیب بدلیں';

  @override
  String get layoutHideShow => 'چھپائیں / دکھائیں';

  @override
  String get layoutReset => 'ترتیب بحال کریں';

  @override
  String get layoutSetDefault => 'ڈیفالٹ بنائیں';

  @override
  String get layoutSavedDefault =>
      'سب کے لیے ڈیفالٹ ترتیب کے طور پر محفوظ ہو گئی۔';

  @override
  String get layoutHideShowTitle => 'ویجٹس چھپائیں / دکھائیں';

  @override
  String get couldNotLoadLayout => 'آپ کے ڈیش بورڈ کی ترتیب لوڈ نہیں ہو سکی۔';

  @override
  String get couldNotLoadWidgets => 'ویجٹس لوڈ نہیں ہو سکے۔';

  @override
  String get layoutResize => 'سائز بدلیں';

  @override
  String get layoutHide => 'چھپائیں';

  @override
  String layoutOptions(String title) {
    return '$title کے اختیارات';
  }

  @override
  String get sizeSmall => 'چھوٹا';

  @override
  String get sizeMedium => 'درمیانہ';

  @override
  String get sizeLarge => 'بڑا';

  @override
  String get sizeFullWidth => 'پوری چوڑائی';

  @override
  String get calcError => 'خرابی';

  @override
  String get gfRecordMating => 'جفتی درج کریں';

  @override
  String get gfAddAnimal => 'جانور شامل کریں';

  @override
  String get gfChooseSection => 'حصہ منتخب کریں';

  @override
  String get gfSectionHerd => 'ریوڑ';

  @override
  String get gfSectionBreeding => 'افزائشِ نسل';

  @override
  String get gfSectionVaccinations => 'ٹیکہ کاری';

  @override
  String get gfSectionTreatments => 'علاج';

  @override
  String get gfSectionKidding => 'پیدائش کا ریکارڈ';

  @override
  String get gfSectionDeworming => 'کیڑے مار دوا';

  @override
  String get gfSectionVetVisits => 'ڈاکٹر کے دورے';

  @override
  String get gfSectionMedications => 'ادویات';

  @override
  String get gfSectionKids => 'بچے';

  @override
  String get gfSectionNotes => 'اہم نوٹس';

  @override
  String get gfNoVaccinations => 'ابھی کوئی ٹیکہ درج نہیں۔';

  @override
  String get gfNoTreatments => 'ابھی کوئی علاج درج نہیں۔';

  @override
  String get gfNoDeworming => 'کیڑے مار دوا کا کوئی ریکارڈ نہیں۔';

  @override
  String get gfNoVetVisits => 'ڈاکٹر کا کوئی دورہ درج نہیں۔';

  @override
  String get gfNoMedications => 'ابھی کوئی دوا درج نہیں۔';

  @override
  String get gfCouldNotLoadRecords => 'ریکارڈ لوڈ نہیں ہو سکے۔';

  @override
  String get gfAddRecord => 'ریکارڈ شامل کریں';

  @override
  String gfVet(String name) {
    return 'ڈاکٹر: $name';
  }

  @override
  String gfNextDue(String date, String due) {
    return 'اگلی تاریخ $date ($due)';
  }

  @override
  String gfKiddedSummary(String date, int alive, int born) {
    return 'بچے پیدا ہوئے $date · $born میں سے $alive زندہ';
  }

  @override
  String get gfNoKiddings =>
      'ابھی کوئی پیدائش درج نہیں۔ اوپر سے جفتی درج کریں، پھر پیدائش ہونے پر اسے درج کریں۔';

  @override
  String get gfCouldNotLoadKidding => 'پیدائش کا ریکارڈ لوڈ نہیں ہو سکا۔';

  @override
  String get gfNoKids => 'اس وقت فارم پر 6 ماہ سے کم عمر کوئی بچہ نہیں۔';

  @override
  String get gfCouldNotLoadHerd => 'ریوڑ لوڈ نہیں ہو سکا۔';

  @override
  String get gfNoNotes =>
      'ابھی کوئی اہم نوٹ نہیں۔ کسی جانور کی پروفائل سے شامل کریں۔';

  @override
  String get gfCouldNotLoadNotes => 'نوٹس لوڈ نہیں ہو سکے۔';

  @override
  String get gfActiveAnimals => 'فعال جانور';

  @override
  String gfFemalesMales(int f, int m) {
    return '$f مادہ · $m نر';
  }

  @override
  String get gfNeedAttention => 'توجہ طلب';

  @override
  String gfHealthyCount(int count) {
    return '$count صحت مند';
  }

  @override
  String get gfPregnant => 'حاملہ';

  @override
  String gfDueIn30(int count) {
    return '$count اگلے 30 دنوں میں متوقع';
  }

  @override
  String get gfHealthTasks => 'صحت کے کام';

  @override
  String gfOverdueCount(int count) {
    return '$count تاخیر کا شکار';
  }

  @override
  String get gfCouldNotLoadOverview => 'فارم کا جائزہ لوڈ نہیں ہو سکا۔';

  @override
  String get gfSearchHint => 'ٹیگ، نام یا نسل تلاش کریں';

  @override
  String get gfFilterActive => 'فعال';

  @override
  String get gfFilterSold => 'فروخت شدہ';

  @override
  String get gfFilterDeceased => 'فوت شدہ';

  @override
  String get gfFilterAll => 'سب';

  @override
  String get gfNoAnimalsYet =>
      'ابھی کوئی جانور نہیں۔ اپنا پہلا جانور شامل کریں۔';

  @override
  String get gfNoAnimalsMatch => 'کوئی جانور نہیں ملا۔';

  @override
  String get gfCouldNotLoadAnimals => 'جانور لوڈ نہیں ہو سکے۔';

  @override
  String kgValue(String value) {
    return '$value کلو';
  }

  @override
  String get gfNoMatings => 'ابھی جفتی کا کوئی ریکارڈ نہیں۔';

  @override
  String get gfCouldNotLoadBreeding => 'افزائشِ نسل کا ریکارڈ لوڈ نہیں ہو سکا۔';

  @override
  String gfBreedingTitle(String dam, String status) {
    return '$dam · $status';
  }

  @override
  String gfMatedSummary(String date, String sire, String date2, String due) {
    return 'جفتی $date ($sire کے ساتھ) · متوقع $date2$due';
  }

  @override
  String get gfUpdate => 'تازہ کریں';

  @override
  String get gfConfirmPregnant => 'حمل کی تصدیق';

  @override
  String get gfNotPregnant => 'حاملہ نہیں';

  @override
  String get gfRecordKidding => 'پیدائش درج کریں';

  @override
  String get gfAborted => 'اسقاط';

  @override
  String get gfCouldNotUpdateRecord => 'ریکارڈ تازہ نہیں ہو سکا۔';

  @override
  String get hrCheckup => 'معائنہ';

  @override
  String get hrIllness => 'بیماری';

  @override
  String get hrTreatment => 'علاج';

  @override
  String get hrVaccination => 'ٹیکہ کاری';

  @override
  String get hrDeworming => 'کیڑے مار دوا';

  @override
  String get hrMedication => 'دوا';

  @override
  String get hrInjury => 'چوٹ';

  @override
  String get hrOther => 'دیگر';

  @override
  String get sexMale => 'نر';

  @override
  String get sexFemale => 'مادہ';

  @override
  String get hsHealthy => 'صحت مند';

  @override
  String get hsSick => 'بیمار';

  @override
  String get hsUnderTreatment => 'زیرِ علاج';

  @override
  String get hsQuarantined => 'قرنطینہ';

  @override
  String get asActive => 'فعال';

  @override
  String get asSold => 'فروخت شدہ';

  @override
  String get asDeceased => 'فوت شدہ';

  @override
  String get bsMated => 'جفتی ہوئی';

  @override
  String get bsPregnant => 'حاملہ';

  @override
  String get bsNotPregnant => 'حاملہ نہیں';

  @override
  String get bsKidded => 'بچے پیدا ہوئے';

  @override
  String get bsAborted => 'اسقاط';

  @override
  String get dueToday => 'آج';

  @override
  String get dueTomorrow => 'کل';

  @override
  String get dueOverdue1 => '1 دن کی تاخیر';

  @override
  String dueInDays(int count) {
    return '$count دن میں';
  }

  @override
  String dueOverdueDays(int count) {
    return '$count دن کی تاخیر';
  }

  @override
  String ageDays(int count) {
    return '$count دن';
  }

  @override
  String ageMonths(int count) {
    return '$count ماہ';
  }

  @override
  String ageYears(int count) {
    return '$count سال';
  }

  @override
  String ageYearsMonths(int years, int months) {
    return '$years سال $months ماہ';
  }

  @override
  String get acctCash => 'نقد';

  @override
  String get acctBank => 'بینک اکاؤنٹ';

  @override
  String get acctReceivable => 'قابلِ وصول رقوم';

  @override
  String get acctPayable => 'قابلِ ادائیگی رقوم';

  @override
  String get acctOwnersEquity => 'مالک کا سرمایہ';

  @override
  String get acctSalesIncome => 'فروخت کی آمدن';

  @override
  String get acctGeneralExpense => 'عمومی خرچ';

  @override
  String get calcClear => 'صاف';

  @override
  String bellUnread(int count) {
    return '$count غیر پڑھی اطلاعات';
  }

  @override
  String get markAllRead => 'سب پڑھی ہوئی کریں';

  @override
  String get allCaughtUp => 'آپ سب دیکھ چکے ہیں۔';

  @override
  String ntHealthDueTitle(String type, String animal) {
    return '$type واجب: $animal';
  }

  @override
  String ntHealthDueBody(String description, String date) {
    return '$description — واجب تاریخ $date۔';
  }

  @override
  String ntHealthOverdueTitle(String type, String animal) {
    return '$type میں تاخیر: $animal';
  }

  @override
  String ntKiddingSoonTitle(String dam) {
    return 'پیدائش جلد متوقع ہے: $dam';
  }

  @override
  String ntKiddingOverdueTitle(String dam) {
    return 'پیدائش میں تاخیر: $dam';
  }

  @override
  String ntKiddingBody(String date) {
    return 'متوقع پیدائش کی تاریخ $date۔';
  }

  @override
  String ntLeaseSoonTitle(String parcel) {
    return 'پٹہ جلد ختم ہو رہا ہے: $parcel';
  }

  @override
  String ntLeaseEndedTitle(String parcel) {
    return 'پٹہ ختم ہو گیا: $parcel';
  }

  @override
  String ntLeaseBody(String date) {
    return 'پٹے کی آخری تاریخ $date۔ اس کی تجدید کریں یا زمین کو \"پٹہ ختم\" نشان زد کریں۔';
  }

  @override
  String ntTaskOverdueTitle(String task) {
    return 'کام میں تاخیر: $task';
  }

  @override
  String ntTaskOverdueBody(String assignee, String date) {
    return '$assignee کو سونپا گیا، آخری تاریخ $date تھی۔';
  }

  @override
  String ntDeliveryLateTitle(String contact) {
    return 'ڈیلیوری میں تاخیر: $contact';
  }

  @override
  String ntDeliveryLateBody(String date) {
    return 'متوقع تاریخ $date۔';
  }

  @override
  String get ntApprovalTitle => 'لین دین منظوری کا منتظر ہے';

  @override
  String ntApprovalBody(String what) {
    return '$what کو مالک یا ایڈمن کی منظوری یا مسترد کرنے کی ضرورت ہے۔';
  }

  @override
  String ntTaskAssignedTitle(String task) {
    return 'نیا کام سونپا گیا: $task';
  }

  @override
  String ntTaskAssignedBody(String date, String priority) {
    return 'آخری تاریخ $date — $priority ترجیح۔';
  }

  @override
  String ntTaskDoneTitle(String assignee) {
    return '$assignee نے کام مکمل کیا';
  }

  @override
  String ntContactAddedCustomerTitle(String name) {
    return 'نیا گاہک شامل ہوا: $name';
  }

  @override
  String ntContactAddedCustomerBody(String name) {
    return 'گاہک \"$name\" ڈائریکٹری میں شامل کر دیا گیا۔';
  }

  @override
  String ntContactAddedSupplierTitle(String name) {
    return 'نیا سپلائر شامل ہوا: $name';
  }

  @override
  String ntContactAddedSupplierBody(String name) {
    return 'سپلائر \"$name\" ڈائریکٹری میں شامل کر دیا گیا۔';
  }

  @override
  String ntPaymentReceivedTitle(String name) {
    return '$name سے ادائیگی موصول ہوئی';
  }

  @override
  String ntPaymentReceivedBody(String amount) {
    return '$amount موصول ہوئے۔';
  }

  @override
  String get ntBackupRestoredTitle => 'بیک اپ بحال ہو گیا';

  @override
  String ntBackupRestoredBody(String workspace, String date) {
    return '\"$workspace\" $date کے بیک اپ سے بنایا گیا۔ آپ کا اصل ورک اسپیس تبدیل نہیں ہوا۔';
  }

  @override
  String get evAsset => 'اثاثہ';

  @override
  String get evLiability => 'واجبات';

  @override
  String get evEquity => 'سرمایہ';

  @override
  String get evCash => 'نقد';

  @override
  String get evBank => 'بینک';

  @override
  String get evReceivable => 'قابلِ وصول';

  @override
  String get evPayable => 'قابلِ ادائیگی';

  @override
  String get evGeneral => 'عمومی';

  @override
  String get evCustomer => 'گاہک';

  @override
  String get evSupplier => 'سپلائر';

  @override
  String get evBoth => 'گاہک اور سپلائر';

  @override
  String get evDelivered => 'پہنچا دی گئی';

  @override
  String get evPosted => 'درج شدہ';

  @override
  String get evPendingApproval => 'منظوری کا منتظر';

  @override
  String get evRejected => 'مسترد';

  @override
  String get evDraft => 'مسودہ';

  @override
  String get evIssued => 'جاری شدہ';

  @override
  String get evPaid => 'ادا شدہ';

  @override
  String get evDaily => 'روزانہ';

  @override
  String get evWeekly => 'ہفتہ وار';

  @override
  String get evMonthly => 'ماہانہ';

  @override
  String get evYearly => 'سالانہ';

  @override
  String get evBornOnFarm => 'فارم پر پیدا ہوا';

  @override
  String get evPurchased => 'خریدا گیا';

  @override
  String get evGifted => 'تحفے میں ملا';

  @override
  String get evNatural => 'قدرتی';

  @override
  String get evArtificialInsemination => 'مصنوعی نسل کشی';

  @override
  String get evSpeciesGoat => 'بکری';

  @override
  String get evOwned => 'ملکیتی';

  @override
  String get evLeasedIn => 'پٹے پر لی گئی';

  @override
  String get evLeasedOut => 'پٹے پر دی گئی';

  @override
  String get evRentedOut => 'کرائے پر دی گئی';

  @override
  String get evLeaseEnded => 'پٹہ ختم';

  @override
  String get evAnimal => 'جانور';

  @override
  String get evLand => 'زمین';

  @override
  String get evTransaction => 'لین دین';

  @override
  String get evContact => 'رابطہ';

  @override
  String get evHousehold => 'گھریلو';

  @override
  String get evPlanted => 'بویا گیا';

  @override
  String get evHarvested => 'کٹائی ہو گئی';

  @override
  String get evFailed => 'ناکام';

  @override
  String get evSent => 'بھیجا گیا';

  @override
  String get evSkipped => 'چھوڑ دیا گیا';

  @override
  String get evPending => 'زیر التواء';

  @override
  String get evScheduled => 'طے شدہ';

  @override
  String get evRunning => 'جاری';

  @override
  String get evCompleted => 'مکمل';

  @override
  String get evAiText => 'تحریر سے';

  @override
  String get evAiReceipt => 'رسید کی تصویر سے';

  @override
  String get evWhatsapp => 'واٹس ایپ سے';

  @override
  String get evAnimalHealth => 'جانور کی صحت';

  @override
  String get evAnimalWeight => 'جانور کا وزن';

  @override
  String get evApproved => 'منظور شدہ';

  @override
  String get evInbound => 'آنے والا';

  @override
  String get evOutbound => 'جانے والا';

  @override
  String get evReceived => 'موصول';

  @override
  String get evProcessed => 'عمل شدہ';

  @override
  String get evIgnored => 'نظر انداز';

  @override
  String get evUser => 'صارف';

  @override
  String get ncFarmHealth => 'جانوروں کی صحت کی یاددہانیاں';

  @override
  String get ncFarmBreeding => 'پیدائش کی یاددہانیاں';

  @override
  String get ncLandLease => 'پٹے کی یاددہانیاں';

  @override
  String get ncApprovals => 'منظوری کے منتظر لین دین';

  @override
  String get ncDrafts => 'جائزے کے منتظر مسودے';

  @override
  String get ncBackup => 'بیک اپ کے نتائج';

  @override
  String get ncAnnouncement => 'اعلانات';

  @override
  String get ncStaffTask => 'عملے کے کاموں کی اطلاعات';

  @override
  String get ncContactActivity => 'گاہکوں اور سپلائرز کی سرگرمی';

  @override
  String get commonSave => 'محفوظ کریں';

  @override
  String get commonCancel => 'منسوخ کریں';

  @override
  String get commonDelete => 'حذف کریں';

  @override
  String get commonEdit => 'ترمیم کریں';

  @override
  String get commonAdd => 'شامل کریں';

  @override
  String get commonUpdate => 'تازہ کریں';

  @override
  String get commonClose => 'بند کریں';

  @override
  String get commonOk => 'ٹھیک ہے';

  @override
  String get commonYes => 'ہاں';

  @override
  String get commonNo => 'نہیں';

  @override
  String get commonSearch => 'تلاش کریں';

  @override
  String get commonFilter => 'فلٹر';

  @override
  String get commonExport => 'برآمد کریں';

  @override
  String get commonPrint => 'پرنٹ کریں';

  @override
  String get commonRetry => 'دوبارہ کوشش کریں';

  @override
  String get commonConfirm => 'تصدیق کریں';

  @override
  String get commonBack => 'واپس';

  @override
  String get commonNext => 'اگلا';

  @override
  String get commonDone => 'مکمل';

  @override
  String get commonSend => 'بھیجیں';

  @override
  String get commonRemove => 'ہٹائیں';

  @override
  String get commonDownload => 'ڈاؤن لوڈ کریں';

  @override
  String get commonLoading => 'لوڈ ہو رہا ہے…';

  @override
  String get commonClear => 'صاف کریں';

  @override
  String get commonNotSet => 'مقرر نہیں';

  @override
  String get commonNone => 'کوئی نہیں';

  @override
  String get commonAll => 'سب';

  @override
  String get commonToday => 'آج';

  @override
  String get commonYesterday => 'کل (گزشتہ)';

  @override
  String get commonThisWeek => 'اس ہفتے';

  @override
  String get commonThisMonth => 'اس مہینے';

  @override
  String get commonThisYear => 'اس سال';

  @override
  String get commonNoData => 'کوئی ڈیٹا نہیں ملا۔';

  @override
  String get commonUnknown => 'نامعلوم';

  @override
  String get commonTotal => 'کل';

  @override
  String get commonNet => 'خالص';

  @override
  String get commonStatus => 'حالت';

  @override
  String get commonDate => 'تاریخ';

  @override
  String get commonNotes => 'نوٹس';

  @override
  String get commonName => 'نام';

  @override
  String get commonAmount => 'رقم';

  @override
  String get commonActions => 'اقدامات';

  @override
  String get commonDetails => 'تفصیلات';

  @override
  String get commonDescription => 'تفصیل';

  @override
  String get commonType => 'قسم';

  @override
  String get commonTags => 'ٹیگ';

  @override
  String get commonEmail => 'ای میل';

  @override
  String get commonPhone => 'فون';

  @override
  String get commonAddress => 'پتہ';

  @override
  String get couldNotSave => 'محفوظ نہیں ہو سکا۔ براہِ کرم دوبارہ کوشش کریں۔';

  @override
  String get errNoConnection =>
      'سرور سے رابطہ نہیں ہو سکا۔ اپنا انٹرنیٹ چیک کریں۔';

  @override
  String get errBadRequest => 'براہِ کرم درج کی گئی معلومات چیک کریں۔';

  @override
  String get errUnauthorized => 'براہِ کرم دوبارہ لاگ ان کریں۔';

  @override
  String get errForbidden => 'آپ کو یہ کام کرنے کی اجازت نہیں۔';

  @override
  String get errNotFound => 'یہ ریکارڈ نہیں ملا۔';

  @override
  String get errConflict =>
      'یہ پہلے سے موجود ریکارڈ سے ٹکراتا ہے، مثلاً وہی ٹیگ یا کوڈ پہلے سے استعمال میں ہے۔';

  @override
  String get errPrecondition =>
      'کسی اور نے یہ ریکارڈ بدل دیا ہے۔ اسے دوبارہ کھولیں اور پھر کوشش کریں۔';

  @override
  String get errTooMany =>
      'بہت زیادہ کوششیں۔ ذرا انتظار کریں اور دوبارہ کوشش کریں۔';

  @override
  String get errServer =>
      'سرور پر کوئی خرابی ہو گئی۔ براہِ کرم دوبارہ کوشش کریں۔';

  @override
  String get errRejected => 'سرور نے اسے قبول نہیں کیا۔';

  @override
  String get errOutboxRetry =>
      'سرور سے رابطہ نہیں ہو سکا۔ خود بخود دوبارہ کوشش ہو گی۔';

  @override
  String get nsTitle => 'اطلاعات';

  @override
  String get nsTabInbox => 'ان باکس';

  @override
  String get nsTabRules => 'خودکار اصول';

  @override
  String get nsTabDelivery => 'ترسیل کا ریکارڈ';

  @override
  String get nsSendButton => 'اطلاع بھیجیں';

  @override
  String get nsUnread => 'غیر پڑھی';

  @override
  String get nsMarkAllRead => 'سب پڑھی ہوئی نشان زد کریں';

  @override
  String get nsCouldNotLoad => 'اطلاعات لوڈ نہیں ہو سکیں۔';

  @override
  String get nsNoUnread => 'کوئی غیر پڑھی اطلاع نہیں۔';

  @override
  String get nsNoneYet => 'ابھی کوئی اطلاع نہیں۔';

  @override
  String get nsRulesSaved => 'اصول محفوظ ہو گئے۔';

  @override
  String get nsCouldNotSaveRules => 'اصول محفوظ نہیں ہو سکے۔';

  @override
  String get nsNoNewReminders => 'کوئی نئی یاددہانی نہیں۔';

  @override
  String nsSentReminders(int count) {
    return '$count نئی یاددہانیاں بھیجی گئیں۔';
  }

  @override
  String get nsCouldNotRun => 'اصول چلائے نہیں جا سکے۔';

  @override
  String get nsCouldNotLoadRules => 'اصول لوڈ نہیں ہو سکے۔';

  @override
  String get nsRulesHelp =>
      'یاددہانیاں ہر 10 منٹ بعد چیک ہوتی ہیں۔ ہر شخص کو ایک بار یاددہانی ملتی ہے؛ ای میل یا ایپ کے اندر کا انتخاب وہ ترتیبات میں کرتے ہیں۔';

  @override
  String get nsSaveRules => 'اصول محفوظ کریں';

  @override
  String get nsCheckNow => 'ابھی چیک کریں';

  @override
  String get nsCouldNotLoadLog => 'ترسیل کا ریکارڈ لوڈ نہیں ہو سکا۔';

  @override
  String get nsNoEmails => 'ابھی تک کوئی ای میل نہیں بھیجی گئی۔';

  @override
  String nsEmailTo(String recipient) {
    return 'ای میل بھیجی گئی: $recipient';
  }

  @override
  String nsAttempts(String status, int attempts, String when) {
    return '$status · $attempts کوششیں · $when';
  }

  @override
  String nsLastError(String error) {
    return 'آخری خرابی: $error';
  }

  @override
  String get nsSendTitle => 'اطلاع بھیجیں';

  @override
  String get nsSendFallback => 'اطلاع نہیں بھیجی جا سکی۔';

  @override
  String get nsEnterTitleMessage => 'عنوان اور پیغام درج کریں۔';

  @override
  String get nsChooseRole => 'کم از کم ایک کردار منتخب کریں۔';

  @override
  String nsSentTo(int count) {
    return '$count ارکان کو بھیجی گئی۔';
  }

  @override
  String get nsFieldTitle => 'عنوان *';

  @override
  String get nsFieldMessage => 'پیغام *';

  @override
  String get nsImportance => 'اہمیت';

  @override
  String get nsImpNormal => 'عام';

  @override
  String get nsImpImportant => 'اہم';

  @override
  String get nsImpUrgent => 'فوری';

  @override
  String get nsSendTo => 'بھیجیں بنام';

  @override
  String get adAddTitle => 'جانور شامل کریں';

  @override
  String get adAddFallback => 'جانور شامل نہیں ہو سکا۔';

  @override
  String get adTagInvalid => 'ٹیگ نمبر درج کریں (حروف، ہندسے، - / .)۔';

  @override
  String get adTagField => 'ٹیگ نمبر *';

  @override
  String get adSexField => 'جنس *';

  @override
  String get adBreedField => 'نسل (مثلاً بیٹل، ٹیڈی)';

  @override
  String get adDobField => 'تاریخِ پیدائش';

  @override
  String get adAcquiredBy => 'حاصل کرنے کا طریقہ';

  @override
  String get adAcquisitionDate => 'حاصل کرنے کی تاریخ';

  @override
  String get adSire => 'باپ (نر)';

  @override
  String get adDam => 'ماں (مادہ)';

  @override
  String get adColor => 'رنگ / نشانات';

  @override
  String get adOwner => 'مالک (اگر کسی اور کے لیے رکھا ہو)';

  @override
  String get adDiet => 'خوراک کی پابندیاں';

  @override
  String adEditTitle(String tag) {
    return '$tag میں ترمیم';
  }

  @override
  String get adEditFallback => 'پروفائل محفوظ نہیں ہو سکا۔';

  @override
  String get adConflict =>
      'ابھی کسی اور نے اس جانور کا ریکارڈ بدل دیا۔ تازہ ترین ریکارڈ لوڈ کر لیا گیا ہے، براہِ کرم دوبارہ کوشش کریں۔';

  @override
  String get adTplCdt => 'سی ڈی ٹی ویکسین';

  @override
  String get adTplCdtDesc => 'سی ڈی ٹی (انٹروٹاکسیمیا/ٹیٹنس) ویکسین';

  @override
  String get adTplCdtMed => 'سی ڈی ٹی ویکسین';

  @override
  String get adTplDeworm => 'کیڑے مار دوا';

  @override
  String get adTplDewormDesc => 'معمول کی کیڑے مار دوا';

  @override
  String get adTplDewormMed => 'کیڑے مار دوا';

  @override
  String get adTplCheckup => 'معمول کا معائنہ';

  @override
  String get adTplCheckupDesc => 'معمول کا صحت معائنہ';

  @override
  String get adTplHoof => 'کھر تراشی';

  @override
  String get adTplHoofDesc => 'کھر تراشی';

  @override
  String get adHealthTitle => 'صحت کا ریکارڈ شامل کریں';

  @override
  String get adHealthFallback => 'صحت کا ریکارڈ محفوظ نہیں ہو سکا۔';

  @override
  String get adSelectAnimal => 'جانور منتخب کریں۔';

  @override
  String get adEnterDescription => 'تفصیل درج کریں۔';

  @override
  String get adNextDueBefore =>
      'اگلی تاریخ ریکارڈ کی تاریخ سے پہلے نہیں ہو سکتی۔';

  @override
  String adHealthSummary(String type) {
    return 'صحت کا ریکارڈ: $type';
  }

  @override
  String get adQueued =>
      'انٹرنیٹ نہیں ہے — ریکارڈ محفوظ ہو گیا ہے اور انٹرنیٹ آتے ہی خود بخود بھیج دیا جائے گا۔';

  @override
  String get adAnimalField => 'جانور *';

  @override
  String get adQuickTemplates => 'فوری سانچے';

  @override
  String get adDescriptionField => 'تفصیل *';

  @override
  String get adMedicineField => 'دوا / ویکسین';

  @override
  String get adDosageField => 'خوراک کی مقدار';

  @override
  String get adVetField => 'ڈاکٹر';

  @override
  String get adNextDueField => 'اگلی تاریخ (فالو اپ / بوسٹر)';

  @override
  String get adWeightTitle => 'وزن درج کریں';

  @override
  String get adWeightFallback => 'وزن محفوظ نہیں ہو سکا۔';

  @override
  String get adWeightInvalid => 'وزن کلوگرام میں درج کریں، مثلاً 32.5';

  @override
  String adWeightSummary(String value) {
    return 'وزن: $value کلوگرام';
  }

  @override
  String get adWeightField => 'وزن (کلوگرام) *';

  @override
  String get adKg => 'کلوگرام';

  @override
  String adExitTitle(String tag) {
    return '$tag کو فروخت شدہ یا فوت شدہ لکھیں';
  }

  @override
  String get adExitFallback => 'جانور کا ریکارڈ تازہ نہیں ہو سکا۔';

  @override
  String get adExitWarning =>
      'یہ عمل واپس نہیں ہو سکتا۔ جانور کی پوری تاریخ محفوظ رہے گی۔ فروخت کی رقم الگ سے آمدنی کے طور پر درج کریں۔';

  @override
  String get adReasonField => 'وجہ / خریدار (اختیاری)';

  @override
  String get brRecordMating => 'ملاپ درج کریں';

  @override
  String get brMatingFallback => 'ملاپ کا ریکارڈ محفوظ نہیں ہو سکا۔';

  @override
  String get brChooseDam => 'بکری (ماں) منتخب کریں۔';

  @override
  String get brNotBoth =>
      'فارم کا بکرا منتخب کریں یا باہر کے نر کا نام لکھیں، دونوں نہیں۔';

  @override
  String get brDamField => 'بکری (ماں) *';

  @override
  String get brSireField => 'اس فارم کا بکرا (باپ)';

  @override
  String get brOutsideSire => '…یا باہر کا نر / مصنوعی نسل کشی کا مادہ';

  @override
  String get brMethod => 'طریقہ';

  @override
  String get brMatingDate => 'ملاپ کی تاریخ';

  @override
  String brExpectedKidding(String date) {
    return 'متوقع پیدائش: $date (150 دن)';
  }

  @override
  String get brMoreKids => 'زندہ بچوں کی تعداد پیدا ہونے والوں سے زیادہ ہے۔';

  @override
  String get brTagEveryKid => 'ہر بچے کو ٹیگ نمبر دیں۔';

  @override
  String get brTagsDifferent => 'بچوں کے ٹیگ نمبر الگ الگ ہونے چاہییں۔';

  @override
  String brRecordKidding(String dam) {
    return 'پیدائش درج کریں · $dam';
  }

  @override
  String get brKiddingFallback => 'پیدائش درج نہیں ہو سکی۔';

  @override
  String get brKiddingDate => 'پیدائش کی تاریخ';

  @override
  String get brTotalKids => 'کل پیدا ہونے والے بچے (مردہ سمیت)';

  @override
  String get brLiveKids => 'رجسٹر کرنے کے لیے زندہ بچے';

  @override
  String brKidTag(int n) {
    return 'بچہ $n کا ٹیگ *';
  }

  @override
  String get brAddKid => 'بچہ شامل کریں';

  @override
  String get brComplications => 'پیچیدگیاں (اختیاری)';

  @override
  String get dtBackToHerd => 'ریوڑ پر واپس';

  @override
  String get dtCouldNotLoad => 'یہ جانور لوڈ نہیں ہو سکا۔';

  @override
  String get dtHealthFailed => 'صحت کی حالت تازہ نہیں ہو سکی۔';

  @override
  String get dtEditProfile => 'پروفائل میں ترمیم';

  @override
  String get dtActions => 'اقدامات';

  @override
  String get dtMarkExit => 'فروخت شدہ / فوت شدہ لکھیں';

  @override
  String get dtChangeHealth => 'صحت کی حالت بدلیں';

  @override
  String get dtProfile => 'پروفائل';

  @override
  String get dtTagNumber => 'ٹیگ نمبر';

  @override
  String get dtSpeciesBreed => 'جانور کی قسم / نسل';

  @override
  String get dtBorn => 'پیدائش';

  @override
  String get dtAcquired => 'حاصل کیا';

  @override
  String get dtColor => 'رنگ';

  @override
  String get dtOwner => 'مالک';

  @override
  String get dtSire => 'باپ';

  @override
  String get dtDam => 'ماں';

  @override
  String get dtDiet => 'خوراک';

  @override
  String get dtExit => 'اخراج';

  @override
  String dtOffspring(int n) {
    return 'اولاد ($n)';
  }

  @override
  String get dtFinances => 'مالیات';

  @override
  String get dtFinancesFailed => 'مالیات لوڈ نہیں ہو سکی۔';

  @override
  String get dtIncome => 'آمدنی';

  @override
  String get dtExpenses => 'اخراجات';

  @override
  String get dtFinanceNote =>
      'بینک اور کھاتوں میں اس جانور کے ساتھ درج آمدنی اور اخراجات سے۔';

  @override
  String get dtWeight => 'وزن';

  @override
  String get dtRecord => 'درج کریں';

  @override
  String get dtWeightsFailed => 'وزن لوڈ نہیں ہو سکے۔';

  @override
  String get dtNoWeights => 'کوئی وزن درج نہیں۔';

  @override
  String dtKgValue(String value) {
    return '$value کلوگرام';
  }

  @override
  String get dtHealthVet => 'صحت اور ڈاکٹر کے ریکارڈ';

  @override
  String get dtHealthFailedLoad => 'صحت کے ریکارڈ لوڈ نہیں ہو سکے۔';

  @override
  String get dtNoHealth => 'ابھی صحت کا کوئی ریکارڈ نہیں۔';

  @override
  String dtVet(String name) {
    return 'ڈاکٹر: $name';
  }

  @override
  String dtNextDue(String date, String when) {
    return 'اگلی تاریخ $date ($when)';
  }

  @override
  String get lnTitle => 'زمین کا ریکارڈ';

  @override
  String get lnAdd => 'زمین شامل کریں';

  @override
  String lnAllLandSummary(String income, String expense, String net) {
    return 'تمام زمین: آمدنی $income · اخراجات $expense · خالص $net';
  }

  @override
  String get lnFilterActive => 'فعال';

  @override
  String get lnFilterLeaseEnded => 'پٹہ ختم';

  @override
  String get lnFilterSold => 'فروخت شدہ';

  @override
  String get lnCouldNotLoad => 'زمین کا ریکارڈ لوڈ نہیں ہو سکا۔';

  @override
  String get lnEmpty =>
      'ابھی کوئی زمین درج نہیں۔ اپنا پہلا کھیت یا پلاٹ شامل کریں۔';

  @override
  String get lnNoMatch => 'کوئی زمین نہیں ملی۔';

  @override
  String lnNetValue(String value) {
    return 'خالص $value';
  }

  @override
  String lnAreaAcre(int n) {
    return '$n ایکڑ';
  }

  @override
  String lnAreaKanal(int n) {
    return '$n کنال';
  }

  @override
  String lnAreaMarla(int n) {
    return '$n مرلہ';
  }

  @override
  String lnAreaSqFt(String n) {
    return '$n مربع فٹ';
  }

  @override
  String get lnNameRequired => 'اس زمین کا نام درج کریں۔';

  @override
  String get lnAreaInvalid => 'رقبہ درج کریں، مثلاً 12 یا 2.5';

  @override
  String get lnLeaseEndBefore => 'پٹے کا اختتام شروع سے پہلے نہیں ہو سکتا۔';

  @override
  String get lnAddFallback => 'زمین کا ریکارڈ شامل نہیں ہو سکا۔';

  @override
  String get lnNameField => 'نام *  (مثلاً شمالی کھیت)';

  @override
  String get lnAreaField => 'رقبہ *';

  @override
  String get lnUnitField => 'اکائی';

  @override
  String get lnUnitHint =>
      '1 کنال = 20 مرلہ · 1 ایکڑ = 8 کنال · 1 مرلہ = 272.25 مربع فٹ';

  @override
  String get lnLocationField => 'مقام (گاؤں / تحصیل / ضلع)';

  @override
  String get lnSurveyField => 'خسرہ / سروے نمبر';

  @override
  String get lnTenureField => 'ملکیت کی قسم';

  @override
  String get lnOwnerField => 'مالک کا نام (ریکارڈ کے مطابق)';

  @override
  String get lnUseField => 'زمین کا استعمال (مثلاً گندم، چارہ، باغ)';

  @override
  String get lnLandlord => 'زمین دار (رابطہ)';

  @override
  String get lnTenant => 'کرایہ دار (رابطہ)';

  @override
  String get lnLeaseStart => 'پٹے کا آغاز';

  @override
  String get lnLeaseEnd => 'پٹے کا اختتام';

  @override
  String get lnLeaseTerms => 'پٹے کی شرائط (کرایہ، ادائیگی کا شیڈول)';

  @override
  String lnEditTitle(String name) {
    return '$name میں ترمیم';
  }

  @override
  String get lnEditFallback => 'زمین کا ریکارڈ محفوظ نہیں ہو سکا۔';

  @override
  String get lnConflict =>
      'ابھی کسی اور نے یہ زمین کا ریکارڈ بدل دیا۔ تازہ ترین ریکارڈ لوڈ کر لیا گیا ہے، براہِ کرم دوبارہ کوشش کریں۔';

  @override
  String lnLandlordCurrent(String name) {
    return 'زمین دار (موجودہ: $name)';
  }

  @override
  String lnTenantCurrent(String name) {
    return 'کرایہ دار (موجودہ: $name)';
  }

  @override
  String get lnNoneName => 'کوئی نہیں';

  @override
  String get lnLeaveUnchanged => 'جیسا ہے ویسا رہنے دیں';

  @override
  String get lnStatusFailed => 'حالت تازہ نہیں ہو سکی۔';

  @override
  String get lnDetailFailed => 'یہ زمین کا ریکارڈ لوڈ نہیں ہو سکا۔';

  @override
  String get lnBackToLand => 'زمین پر واپس';

  @override
  String get lnChangeStatus => 'حالت بدلیں';

  @override
  String lnMarkStatus(String status) {
    return '$status کے طور پر نشان زد کریں';
  }

  @override
  String get lnDetails => 'تفصیلات';

  @override
  String get lnLocation => 'مقام';

  @override
  String get lnSurveyShort => 'خسرہ / سروے نمبر';

  @override
  String get lnOwner => 'مالک';

  @override
  String get lnLandUse => 'زمین کا استعمال';

  @override
  String get lnAcquired => 'حاصل کی';

  @override
  String get lnLeasePeriod => 'پٹے کی مدت';

  @override
  String get lnLeaseTermsShort => 'پٹے کی شرائط';

  @override
  String get lnLocationOnMap => 'نقشے پر مقام';

  @override
  String get lnNoPin => 'ابھی مقام کا نشان مقرر نہیں۔';

  @override
  String get lnChangeLocation => 'مقام بدلیں';

  @override
  String get lnSetLocation => 'مقام مقرر کریں';

  @override
  String get lnArea => 'رقبہ';

  @override
  String get lnAsRecorded => 'درج شدہ';

  @override
  String get lnBreakdown => 'تفصیلی تقسیم';

  @override
  String get lnMarlaNote => 'مرلہ = 272.25 مربع فٹ (محکمہ مال کا معیار)۔';

  @override
  String get lnFinances => 'مالیات';

  @override
  String get lnFinancesNote =>
      'فصل کی فروخت، کرایہ، مزدوری، آبپاشی، کھاد: انہیں بینک اور کھاتوں میں درج کریں اور یہ زمین منتخب کریں۔';

  @override
  String lnSetLocationTitle(String name) {
    return 'مقام مقرر کریں — $name';
  }

  @override
  String get lnTapMapOrType =>
      'نقشے پر ٹیپ کر کے نشان لگائیں، یا نیچے عرض بلد / طول بلد لکھیں';

  @override
  String get lnTapMapShort =>
      'نقشے پر ٹیپ کر کے نشان لگائیں، یا نیچے نقاط لکھیں۔';

  @override
  String get lnLatitude => 'عرض بلد';

  @override
  String get lnLongitude => 'طول بلد';

  @override
  String get lnUseCoords => 'یہ نقاط استعمال کریں';

  @override
  String get dtLandlordShort => 'زمین دار';

  @override
  String get dtTenantShort => 'کرایہ دار';

  @override
  String get crTitle => 'زراعت';

  @override
  String get crAdd => 'فصل شامل کریں';

  @override
  String get crSubtitle =>
      'زراعت — بوائی سے کٹائی تک، آپ کی زمین کے ٹکڑوں سے جڑی ہوئی۔';

  @override
  String get crLoadFailed => 'فصلیں لوڈ نہیں ہو سکیں۔';

  @override
  String get crEmpty => 'ابھی کوئی فصل نہیں۔';

  @override
  String crHarvestTitle(String name) {
    return 'کٹائی مکمل لکھیں — $name';
  }

  @override
  String get crYieldQty => 'پیداوار کی مقدار';

  @override
  String get crYieldUnit => 'پیداوار کی اکائی';

  @override
  String get crUpdateFailed => 'اس فصل کی معلومات تازہ نہیں ہو سکیں۔';

  @override
  String get crDeleteFailed => 'یہ فصل حذف نہیں ہو سکی۔';

  @override
  String crYield(String qty, String unit) {
    return 'پیداوار: $qty $unit';
  }

  @override
  String get crMarkHarvested => 'کٹائی مکمل لکھیں';

  @override
  String get crNeedName => 'فصل کا نام درج کریں';

  @override
  String get crNeedArea => 'بوئے گئے رقبے کا اندراج کریں';

  @override
  String get crNameField => 'فصل کا نام (مثلاً گندم)';

  @override
  String get crAreaField => 'رقبہ';

  @override
  String get crParcelField => 'زمین کا ٹکڑا (اختیاری)';

  @override
  String get ivTitle => 'ذخیرہ';

  @override
  String get ivAddItem => 'چیز شامل کریں';

  @override
  String get ivSubtitle =>
      'چارہ، دوا اور سامان کا ذخیرہ — کم ذخیرے کی اطلاع ختم کرنے کے لیے حد سے اوپر مقدار بھریں۔';

  @override
  String get ivAllCategories => 'تمام اقسام';

  @override
  String get ivLoadFailed => 'ذخیرہ لوڈ نہیں ہو سکا۔';

  @override
  String get ivEmpty => 'ابھی ذخیرے میں کوئی چیز نہیں۔';

  @override
  String ivUpdateTitle(String name) {
    return 'مقدار تازہ کریں — $name';
  }

  @override
  String ivQuantityUnit(String unit) {
    return 'مقدار ($unit)';
  }

  @override
  String get ivUpdateFailed => 'مقدار تازہ نہیں ہو سکی۔';

  @override
  String get ivDeleteFailed => 'یہ چیز حذف نہیں ہو سکی۔';

  @override
  String ivRowSubtitle(
    String category,
    String qty,
    String unit,
    String threshold,
  ) {
    return '$category · $qty $unit (حد $threshold $unit)';
  }

  @override
  String get ivAddTitle => 'ذخیرے میں چیز شامل کریں';

  @override
  String get ivNeedName => 'نام درج کریں';

  @override
  String get ivNeedCategory => 'قسم درج کریں';

  @override
  String get ivNeedQuantity => 'مقدار درج کریں';

  @override
  String get ivNeedUnit => 'اکائی درج کریں';

  @override
  String get ivCategoryField => 'قسم';

  @override
  String get ivPresetFeed => 'چارہ';

  @override
  String get ivPresetMedicine => 'دوا';

  @override
  String get ivPresetSupplies => 'سامان';

  @override
  String get ivPresetEquipment => 'آلات';

  @override
  String get ivQuantityField => 'مقدار';

  @override
  String get ivUnitField => 'اکائی (مثلاً کلو، بوریاں)';

  @override
  String get ivThresholdField => 'کم ذخیرے کی حد';

  @override
  String get mkTitle => 'دودھ کا ریکارڈ';

  @override
  String get mkAdd => 'ریکارڈ شامل کریں';

  @override
  String get mkSubtitle =>
      'ہر جانور کا دودھ کا روزنامچہ — تاریخ اور مقدار لیٹر میں۔';

  @override
  String get mkTotal30 => 'کل (30 دن)';

  @override
  String get mkAvgDay => 'اوسط / دن';

  @override
  String get mkRecords => 'ریکارڈ';

  @override
  String mkLiters(String v) {
    return '$v لیٹر';
  }

  @override
  String get mkAllAnimals => 'تمام جانور';

  @override
  String get mkLoadFailed => 'دودھ کا ریکارڈ لوڈ نہیں ہو سکا۔';

  @override
  String get mkEmpty => 'ابھی دودھ کا کوئی ریکارڈ نہیں۔';

  @override
  String get mkDeleteFailed => 'یہ ریکارڈ حذف نہیں ہو سکا۔';

  @override
  String mkRowTitle(String qty, String animal) {
    return '$qty لیٹر — $animal';
  }

  @override
  String get mkAddTitle => 'دودھ کا ریکارڈ شامل کریں';

  @override
  String get mkNeedAnimal => 'جانور منتخب کریں';

  @override
  String get mkNeedQty => 'مقدار لیٹر میں درج کریں';

  @override
  String get mkHerdFailed => 'ریوڑ لوڈ نہیں ہو سکا۔';

  @override
  String get mkAnimalField => 'جانور';

  @override
  String get mkQtyField => 'مقدار (لیٹر)';

  @override
  String get mkNotesOptional => 'نوٹس (اختیاری)';

  @override
  String get acTitle => 'بینک اور کھاتے';

  @override
  String get acAddAccount => 'کھاتہ شامل کریں';

  @override
  String get acTabAccounts => 'کھاتے';

  @override
  String get acTabBudgets => 'بجٹ';

  @override
  String get acTabRecurring => 'بار بار ہونے والے';

  @override
  String get acLoadFailed => 'کھاتے لوڈ نہیں ہو سکے۔';

  @override
  String get acRecordTx => 'لین دین درج کریں';

  @override
  String get acRecordIncome => 'آمدنی درج کریں';

  @override
  String get acRecordExpense => 'خرچ درج کریں';

  @override
  String get acTransfer => 'کھاتوں کے درمیان منتقلی';

  @override
  String get acNoAccounts => 'ابھی کوئی کھاتہ نہیں۔';

  @override
  String get acSystemAccount => 'نظام کا کھاتہ';

  @override
  String get acCreateFailed => 'کھاتہ نہیں بن سکا۔';

  @override
  String get acCodeField => 'کوڈ (مثلاً 1050)';

  @override
  String get acTypeField => 'قسم';

  @override
  String get acCreate => 'بنائیں';

  @override
  String get acStatement => 'گوشوارہ';

  @override
  String get acReconFailed => 'مطابقت کی حالت تازہ نہیں ہو سکی۔';

  @override
  String get acStatementFailed => 'گوشوارہ لوڈ نہیں ہو سکا۔';

  @override
  String get acNoActivity => 'اس کھاتے میں ابھی کوئی سرگرمی نہیں۔';

  @override
  String acReconciledOf(int done, int total) {
    return '$total میں سے $done مطابقت شدہ';
  }

  @override
  String acBalance(String value) {
    return 'بقیہ: $value';
  }

  @override
  String get acAddBudget => 'بجٹ شامل کریں';

  @override
  String get acBudgetsFailed => 'بجٹ لوڈ نہیں ہو سکے۔';

  @override
  String get acNoBudgets =>
      'ابھی کوئی بجٹ نہیں۔ ہر کھاتے اور مدت کے لیے خرچ یا آمدنی کی حد مقرر کریں۔';

  @override
  String acBudgeted(String amount) {
    return '$amount بجٹ';
  }

  @override
  String get acProgressFailed => 'پیش رفت لوڈ نہیں ہو سکی۔';

  @override
  String acSpentSoFar(String amount) {
    return 'اب تک $amount خرچ';
  }

  @override
  String acSpentPct(String amount, String pct, String remaining) {
    return '$amount خرچ ($pct%) · $remaining باقی';
  }

  @override
  String get acAllRequired => 'تمام خانے پُر کرنا ضروری ہے۔';

  @override
  String get acPeriodOrder =>
      'مدت کا اختتام آغاز کے دن یا اس کے بعد ہونا چاہیے۔';

  @override
  String get acBudgetCreateFailed => 'بجٹ نہیں بن سکا۔';

  @override
  String get acAccountField => 'کھاتہ';

  @override
  String get acBudgetAmount => 'بجٹ کی رقم';

  @override
  String get acPeriodStart => 'مدت کا آغاز';

  @override
  String get acPeriodEnd => 'مدت کا اختتام';

  @override
  String get acFillRequired => 'تمام ضروری خانے پُر کریں۔';

  @override
  String get acSummaryIncome => 'آمدنی';

  @override
  String get acSummaryExpense => 'خرچ';

  @override
  String get acSummaryTransfer => 'منتقلی';

  @override
  String get acPost => 'درج کریں';

  @override
  String get acReceivedInto => 'وصولی کا کھاتہ';

  @override
  String get acPaidFrom => 'ادائیگی کا کھاتہ';

  @override
  String get acTransferFrom => 'منتقلی از';

  @override
  String get acTransferTo => 'منتقلی بنام';

  @override
  String get acCategory => 'زمرہ';

  @override
  String get acMemoOptional => 'یادداشت (اختیاری)';

  @override
  String get acAnimalOptional => 'جانور (اختیاری)';

  @override
  String get acLandOptional => 'زمین (اختیاری)';

  @override
  String get acAddTemplate => 'سانچہ شامل کریں';

  @override
  String get acTemplatesFailed => 'بار بار ہونے والے سانچے لوڈ نہیں ہو سکے۔';

  @override
  String get acNoTemplates =>
      'ابھی کوئی بار بار ہونے والا سانچہ نہیں — مثلاً ماہانہ کرایہ، باقاعدہ تنخواہ۔';

  @override
  String acPostedAmount(String amount) {
    return '$amount درج کر دیا گیا۔';
  }

  @override
  String get acRunFailed => 'یہ سانچہ نہیں چلایا جا سکا۔';

  @override
  String get acUpdateTemplateFailed => 'یہ سانچہ تازہ نہیں ہو سکا۔';

  @override
  String acFreqNext(String freq, String date) {
    return '$freq · اگلی بار $date';
  }

  @override
  String get acRunNow => 'ابھی چلائیں';

  @override
  String get acTwoDifferent => 'دونوں کھاتے الگ الگ ہونے چاہییں۔';

  @override
  String get acTemplateCreateFailed => 'سانچہ نہیں بن سکا۔';

  @override
  String get acAddTemplateTitle => 'بار بار ہونے والا سانچہ شامل کریں';

  @override
  String get acTemplateName => 'نام (مثلاً \"ماہانہ کرایہ\")';

  @override
  String get acFromAccount => 'کھاتے سے';

  @override
  String get acToAccount => 'کھاتے میں';

  @override
  String get acFrequency => 'تکرار';

  @override
  String get acNextRunDate => 'اگلی بار کی تاریخ';

  @override
  String get inTitle => 'انوائسز';

  @override
  String get inNew => 'نئی انوائس';

  @override
  String get inSubtitle =>
      'تفصیلی انوائسز، جو باقی مالیات کی طرح اسی اصل کھاتے سے جڑی ہوئی ہیں۔';

  @override
  String get inLoadFailed => 'انوائسز لوڈ نہیں ہو سکیں۔';

  @override
  String get inEmpty => 'ابھی کوئی انوائس نہیں۔';

  @override
  String get inPdfFailed => 'پی ڈی ایف ڈاؤن لوڈ نہیں ہو سکی۔';

  @override
  String get inPickIncome => 'انوائس جاری کریں — آمدنی کا کھاتہ منتخب کریں';

  @override
  String get inIssueFailed => 'یہ انوائس جاری نہیں ہو سکی۔';

  @override
  String get inPickCash => 'ادا شدہ لکھیں — رقم کس کھاتے میں آئی؟';

  @override
  String get inPaidFailed => 'یہ انوائس ادا شدہ نہیں لکھی جا سکی۔';

  @override
  String get inDeleteFailed => 'یہ انوائس حذف نہیں ہو سکی۔';

  @override
  String inRowTitle(String number, String total) {
    return '$number — $total';
  }

  @override
  String get inNoCustomer => 'کوئی گاہک نہیں';

  @override
  String get inDownloadPdf => 'پی ڈی ایف ڈاؤن لوڈ کریں';

  @override
  String get inIssue => 'جاری کریں';

  @override
  String get inDeleteDraft => 'مسودہ حذف کریں';

  @override
  String get inMarkPaid => 'ادا شدہ لکھیں';

  @override
  String get inCreateIssue => 'بنائیں اور جاری کریں';

  @override
  String get inSaveDraft => 'مسودے کے طور پر محفوظ کریں';

  @override
  String get inFillRows =>
      'ہر چیز کی قطار پُر کریں (تفصیل، مقدار، فی اکائی قیمت)';

  @override
  String get inPickIncomeNow =>
      'ابھی جاری کرنے کے لیے آمدنی کا کھاتہ منتخب کریں';

  @override
  String get inCustomerOptional => 'گاہک (اختیاری)';

  @override
  String get inIssueDate => 'اجراء کی تاریخ';

  @override
  String get inDueDate => 'آخری تاریخ (اختیاری)';

  @override
  String get inItems => 'اشیاء';

  @override
  String get inQty => 'مقدار';

  @override
  String get inPrice => 'قیمت';

  @override
  String get inAddItem => 'چیز شامل کریں';

  @override
  String get inIssueNow => 'ابھی جاری کریں (فوراً کھاتے میں درج ہو جائے گی)';

  @override
  String get inIssueNowOff =>
      'بند = مسودے کے طور پر محفوظ، جسے بعد میں جاری کر سکتے ہیں';

  @override
  String get inIncomeAccount => 'آمدنی کا کھاتہ';

  @override
  String get ctTitle => 'گاہک اور سپلائرز';

  @override
  String get ctAdd => 'رابطہ شامل کریں';

  @override
  String get ctLoadFailed => 'رابطے لوڈ نہیں ہو سکے۔';

  @override
  String get ctEmpty => 'ابھی کوئی گاہک یا سپلائر نہیں۔';

  @override
  String get ctDetailFailed => 'یہ رابطہ لوڈ نہیں ہو سکا۔';

  @override
  String get ctNotFound => 'رابطہ نہیں ملا۔';

  @override
  String get ctBackToList => 'گاہک اور سپلائرز پر واپس';

  @override
  String get ctActive => 'فعال';

  @override
  String get ctInactive => 'غیر فعال';

  @override
  String get ctDeliveryTracking => 'ترسیل کی نگرانی';

  @override
  String get ctDeliveriesFailed => 'ترسیلات لوڈ نہیں ہو سکیں۔';

  @override
  String get ctNoDeliveries => 'ابھی کوئی ترسیل درج نہیں۔';

  @override
  String ctDeliveryTitle(String order, String expected) {
    return 'آرڈر $order · متوقع $expected';
  }

  @override
  String get ctLate => 'تاخیر سے';

  @override
  String get ctDeliveryUpdateFailed => 'ترسیل کی معلومات تازہ نہیں ہو سکیں۔';

  @override
  String get ctMarkDelivered => 'پہنچ گئی لکھیں';

  @override
  String get ctAddDelivery => 'ترسیل شامل کریں';

  @override
  String get ctOrderDate => 'آرڈر کی تاریخ';

  @override
  String get ctExpectedDate => 'متوقع ترسیل کی تاریخ';

  @override
  String get ctAddFailed => 'رابطہ شامل نہیں ہو سکا۔';

  @override
  String get ctEmailOptional => 'ای میل (اختیاری)';

  @override
  String get ctPhoneOptional => 'فون (اختیاری)';

  @override
  String get rpSummary => 'خلاصہ';

  @override
  String get rpMonthlyTrend => 'ماہانہ رجحان';

  @override
  String get rpIncomeByCategory => 'زمرے کے مطابق آمدنی';

  @override
  String get rpExpensesByCategory => 'زمرے کے مطابق اخراجات';

  @override
  String get rpAssets => 'اثاثے';

  @override
  String get rpLiabilities => 'واجبات';

  @override
  String get rpEquity => 'سرمایہ';

  @override
  String get rpCheck => 'جانچ';

  @override
  String get rpTrialBalance => 'ٹرائل بیلنس';

  @override
  String get rpHerdMovement => 'ریوڑ کی نقل و حرکت';

  @override
  String get rpKidding => 'پیدائش';

  @override
  String get rpHealthEvents => 'صحت کے واقعات';

  @override
  String get rpProfitByAnimal => 'جانور کے مطابق منافع';

  @override
  String get rpWeightGainFirstAndLastWeighingInThePerio =>
      'وزن میں اضافہ (مدت میں پہلا اور آخری وزن)';

  @override
  String get rpByParcel => 'زمین کے ٹکڑے کے مطابق';

  @override
  String get rpByCategory => 'زمرے کے مطابق';

  @override
  String get rpActivity => 'سرگرمی';

  @override
  String get rpRecordedActionsByMember => 'رکن کے مطابق درج کارروائیاں';

  @override
  String get rpReport => 'رپورٹ';

  @override
  String get rpMetric => 'پیمانہ';

  @override
  String get rpAmount => 'رقم';

  @override
  String get rpMonth => 'مہینہ';

  @override
  String get rpIncome => 'آمدنی';

  @override
  String get rpExpenses => 'اخراجات';

  @override
  String get rpNet => 'خالص';

  @override
  String get rpCode => 'کوڈ';

  @override
  String get rpAccount => 'کھاتہ';

  @override
  String get rpBalance => 'بیلنس';

  @override
  String get rpLine => 'مد';

  @override
  String get rpType => 'قسم';

  @override
  String get rpDebit => 'ڈیبٹ';

  @override
  String get rpCredit => 'کریڈٹ';

  @override
  String get rpValue => 'قدر';

  @override
  String get rpRecords => 'ریکارڈ';

  @override
  String get rpTag => 'ٹیگ';

  @override
  String get rpName => 'نام';

  @override
  String get rpStatus => 'حالت';

  @override
  String get rpBreed => 'نسل';

  @override
  String get rpSex => 'جنس';

  @override
  String get rpFirst => 'پہلا';

  @override
  String get rpKg => 'کلو';

  @override
  String get rpLast => 'آخری';

  @override
  String get rpGainKg => 'اضافہ (کلو)';

  @override
  String get rpDays => 'دن';

  @override
  String get rpGDay => 'گرام/دن';

  @override
  String get rpLand => 'زمین';

  @override
  String get rpTenure => 'ملکیت';

  @override
  String get rpKanal => 'کنال';

  @override
  String get rpCategory => 'زمرہ';

  @override
  String get rpWhenUTC => 'وقت (یو ٹی سی)';

  @override
  String get rpUser => 'صارف';

  @override
  String get rpAction => 'کارروائی';

  @override
  String get rpArea => 'شعبہ';

  @override
  String get rpRecord => 'ریکارڈ';

  @override
  String get rpIP => 'آئی پی';

  @override
  String get rpCount => 'تعداد';

  @override
  String get rpMember => 'رکن';

  @override
  String get rpActions => 'کارروائیاں';

  @override
  String get rpTotalIncome => 'کل آمدنی';

  @override
  String get rpTotalExpenses => 'کل اخراجات';

  @override
  String get rpNetProfit => 'خالص منافع';

  @override
  String get rpCashAndBankMoneyIn => 'نقد اور بینک: آنے والی رقم';

  @override
  String get rpCashAndBankMoneyOut => 'نقد اور بینک: جانے والی رقم';

  @override
  String get rpCashAndBankNetChange => 'نقد اور بینک: خالص تبدیلی';

  @override
  String get rpTotalAssets => 'کل اثاثے';

  @override
  String get rpTotalLiabilities => 'کل واجبات';

  @override
  String get rpTotalEquity => 'کل سرمایہ';

  @override
  String get rpCurrentEarningsIncomeExpensesNotYetClose =>
      'موجودہ کمائی (آمدنی - اخراجات، ابھی بند نہیں)';

  @override
  String get rpDifferenceMustBe000 => 'فرق (0.00 ہونا لازمی ہے)';

  @override
  String get rpAnimalsOnTheFarmNow => 'اس وقت فارم پر جانور';

  @override
  String get rpBornOnTheFarmPeriod => 'فارم پر پیدا ہوئے (مدت)';

  @override
  String get rpPurchasedPeriod => 'خریدے گئے (مدت)';

  @override
  String get rpSoldPeriod => 'فروخت ہوئے (مدت)';

  @override
  String get rpDiedPeriod => 'فوت ہوئے (مدت)';

  @override
  String get rpMortalityDeathsHerdNowAnimalsThatLeftInT =>
      'شرحِ اموات % (اموات / موجودہ ریوڑ + مدت میں جانے والے جانور)';

  @override
  String get rpKiddingsRecorded => 'درج شدہ پیدائشیں';

  @override
  String get rpKidsBornInclStillborn => 'پیدا ہونے والے بچے (مردہ سمیت)';

  @override
  String get rpKidsAliveAtBirth => 'پیدائش پر زندہ بچے';

  @override
  String get rpKidSurvival => 'بچوں کی بقا';

  @override
  String get rpAverageLitterSize => 'اوسط بچوں کی تعداد';

  @override
  String get rpTotal => 'کل';

  @override
  String get rpLedger => 'کھاتہ';

  @override
  String get rpDrafts => 'مسودے';

  @override
  String get rpBackups => 'بیک اپ';

  @override
  String get rpNotifications => 'اطلاعات';

  @override
  String get rpDocuments => 'دستاویزات';

  @override
  String get rpAI => 'مصنوعی ذہانت';

  @override
  String get rpWhatsApp => 'واٹس ایپ';

  @override
  String get rpEntriesPosted => 'درج کی گئی اندراجات';

  @override
  String get rpReversals => 'الٹائی گئی اندراجات';

  @override
  String get rpRejectedEntries => 'مسترد اندراجات';

  @override
  String get rpAwaitingApprovalNow => 'اس وقت منظوری کے منتظر';

  @override
  String get rpCreatedAndStillPending => 'بنے اور ابھی زیر التواء';

  @override
  String get rpApproved => 'منظور شدہ';

  @override
  String get rpRejected => 'مسترد';

  @override
  String get rpCompleted => 'مکمل';

  @override
  String get rpFailed => 'ناکام';

  @override
  String get rpCreated => 'بنائی گئیں';

  @override
  String get rpEmailsSent => 'بھیجی گئی ای میلز';

  @override
  String get rpEmailsFailed => 'ناکام ای میلز';

  @override
  String get rpUploaded => 'اپ لوڈ شدہ';

  @override
  String get rpRequestsSucceeded => 'کامیاب درخواستیں';

  @override
  String get rpRequestsFailed => 'ناکام درخواستیں';

  @override
  String get rpMessagesProcessed => 'عمل شدہ پیغامات';

  @override
  String get rpMessagesIgnoredFailed => 'نظر انداز / ناکام پیغامات';

  @override
  String get rpScreenTitle => 'رپورٹس اور تجزیہ';

  @override
  String get rpListFailed => 'رپورٹوں کی فہرست لوڈ نہیں ہو سکی۔';

  @override
  String get rpNoneAvailable =>
      'آپ کے کردار کے لیے ابھی کوئی رپورٹ دستیاب نہیں۔';

  @override
  String get rpExportFailed => 'رپورٹ برآمد نہیں ہو سکی۔';

  @override
  String get rpReportField => 'رپورٹ';

  @override
  String get rpAsOf => 'بتاریخ';

  @override
  String get rpFrom => 'از';

  @override
  String get rpTo => 'تا';

  @override
  String get rpFormatExcel => 'ایکسل';

  @override
  String get rpSaveThis => 'یہ رپورٹ محفوظ کریں';

  @override
  String get rpLoadFailed => 'یہ رپورٹ لوڈ نہیں ہو سکی۔';

  @override
  String get rpNoDataPeriod => 'اس مدت کے لیے کوئی ڈیٹا نہیں۔';

  @override
  String get rpSaved => 'رپورٹ محفوظ ہو گئی۔';

  @override
  String get rpSaveFailed => 'یہ رپورٹ محفوظ نہیں ہو سکی۔';

  @override
  String rpPeriodAsOf(String date) {
    return 'بتاریخ $date';
  }

  @override
  String rpAuditTitle(String action) {
    return '\"$action\" سے ملتی کارروائیاں';
  }

  @override
  String rpAuditLatest(String title) {
    return '$title (تازہ ترین 2000)';
  }

  @override
  String get rnFinancialSummary => 'مالیاتی خلاصہ';

  @override
  String get rnBalanceSheet => 'بیلنس شیٹ';

  @override
  String get rnTrialBalance => 'ٹرائل بیلنس';

  @override
  String get rnLandIncomeExpenses => 'زمین کی آمدنی اور اخراجات';

  @override
  String get rnFarmPerformance => 'فارم کی کارکردگی';

  @override
  String get rnAnimalGrowth => 'جانوروں کی نشوونما';

  @override
  String get rnAuditLog => 'آڈٹ لاگ';

  @override
  String get rnOperations => 'آپریشنز';

  @override
  String get srTitle => 'محفوظ رپورٹس';

  @override
  String get srSubtitle =>
      'رپورٹس کی اسکرین سے رپورٹ محفوظ کریں — اسے دوبارہ کھولنے پر آج کے اصل اعداد و شمار کے ساتھ دوبارہ چلتی ہے۔';

  @override
  String get srLoadFailed => 'محفوظ رپورٹس لوڈ نہیں ہو سکیں۔';

  @override
  String get srEmpty =>
      'ابھی کوئی محفوظ رپورٹ نہیں — رپورٹس اور تجزیہ کھولیں، رپورٹ ترتیب دیں، پھر \"یہ رپورٹ محفوظ کریں\" دبائیں۔';

  @override
  String srSubtitleRow(String report, String date) {
    return '$report · محفوظ کی گئی $date';
  }

  @override
  String get srOpen => 'کھولیں';

  @override
  String get srDeleteFailed => 'یہ محفوظ رپورٹ حذف نہیں ہو سکی۔';

  @override
  String get hhTitle => 'گھریلو کھاتے';

  @override
  String get hhSubtitle => 'خاندان کا پیسہ — فارم کے اپنے کھاتوں سے الگ۔';

  @override
  String get hhExpense => 'خرچ';

  @override
  String get hhIncome => 'آمدنی';

  @override
  String get hhSummaryFailed => 'خلاصہ لوڈ نہیں ہو سکا۔';

  @override
  String hhIncomeDays(int days) {
    return 'آمدنی ($days دن)';
  }

  @override
  String hhExpensesDays(int days) {
    return 'اخراجات ($days دن)';
  }

  @override
  String get hhRecent => 'حالیہ اندراجات';

  @override
  String get hhEntriesFailed => 'اندراجات لوڈ نہیں ہو سکیں۔';

  @override
  String get hhEmpty =>
      'ابھی کوئی گھریلو اندراج نہیں — اوپر سے آمدنی یا خرچ درج کریں۔';

  @override
  String get hhReverseTitle => 'یہ اندراج الٹا دیں؟';

  @override
  String get hhReverseBody =>
      'درج شدہ اندراجات کبھی تبدیل یا حذف نہیں ہوتیں — اسے ختم کرنے کے لیے برابر کی الٹ اندراج درج کی جاتی ہے۔';

  @override
  String get hhReverse => 'الٹائیں';

  @override
  String get hhReverseFailed => 'یہ اندراج الٹائی نہیں جا سکی۔';

  @override
  String get hhReversed => 'الٹائی گئی';

  @override
  String get hhRecordIncome => 'گھریلو آمدنی درج کریں';

  @override
  String get hhRecordExpense => 'گھریلو خرچ درج کریں';

  @override
  String get hhPickCash => 'نقد / بینک کھاتہ منتخب کریں';

  @override
  String get hhPickIncomeCat => 'آمدنی کا زمرہ منتخب کریں';

  @override
  String get hhPickExpenseCat => 'خرچ کا زمرہ منتخب کریں';

  @override
  String get hhEnterAmount => 'رقم درج کریں';

  @override
  String get hhAccountsFailed => 'گھریلو کھاتے لوڈ نہیں ہو سکے۔';

  @override
  String get hhCashBank => 'نقد / بینک کھاتہ';

  @override
  String get hhIncomeCat => 'آمدنی کا زمرہ';

  @override
  String get hhExpenseCat => 'خرچ کا زمرہ';

  @override
  String get stTitle => 'عملہ';

  @override
  String get stTabMembers => 'ارکان';

  @override
  String get stTabTasks => 'کام';

  @override
  String stMembersHelp(String name) {
    return '\"$name\" تک رسائی رکھنے والے سب لوگ اور ان کا کردار۔';
  }

  @override
  String get stInvite => 'رکن کو مدعو کریں';

  @override
  String get stLoadFailed => 'عملے کی فہرست لوڈ نہیں ہو سکی۔';

  @override
  String get stFilterOverdue => 'تاخیر شدہ';

  @override
  String get stSearchHint => 'عملے کے نام یا کام کے عنوان سے تلاش کریں';

  @override
  String get stAssignTask => 'کام سونپیں';

  @override
  String get stTasksFailed => 'کام لوڈ نہیں ہو سکے۔';

  @override
  String get stNoTasks => 'کوئی کام نہیں ملا۔';

  @override
  String stDueLine(String name, String date) {
    return '$name · آخری تاریخ $date';
  }

  @override
  String get stRoleChangeFailed => 'اس رکن کا کردار نہیں بدلا جا سکا۔';

  @override
  String get stRemoveTitle => 'اس رکن کو ہٹائیں؟';

  @override
  String stRemoveBody(String name) {
    return '$name کی اس ورک اسپیس تک رسائی ختم ہو جائے گی۔ ان کی پچھلی سرگرمی ریکارڈ میں رہے گی۔';
  }

  @override
  String get stRemoveFailed => 'اس رکن کو ہٹایا نہیں جا سکا۔';

  @override
  String stJoined(String date) {
    return 'شمولیت $date';
  }

  @override
  String stLastActive(String date) {
    return 'آخری سرگرمی $date';
  }

  @override
  String get stChangeRole => 'کردار بدلیں';

  @override
  String get stRemoveFromWs => 'ورک اسپیس سے ہٹائیں';

  @override
  String get stInviteTitle => 'رکن کو مدعو کریں';

  @override
  String get stRoleField => 'کردار';

  @override
  String get stInviteFailed => 'دعوت نامہ نہیں بھیجا جا سکا۔';

  @override
  String get stInviteSend => 'مدعو کریں';

  @override
  String get stEditTask => 'کام میں ترمیم';

  @override
  String get stAssignATask => 'کام سونپیں';

  @override
  String get stAssign => 'سونپیں';

  @override
  String get stNeedTitle => 'کام کا عنوان درج کریں';

  @override
  String get stNeedAssignee => 'منتخب کریں کہ یہ کام کس کو سونپا جا رہا ہے';

  @override
  String get stTaskTitle => 'کام کا عنوان';

  @override
  String get stAssignTo => 'کس کو سونپیں';

  @override
  String get stPriority => 'ترجیح';

  @override
  String get stModule => 'متعلقہ شعبہ';

  @override
  String get stDueDate => 'آخری تاریخ';

  @override
  String get stDueTime => 'آخری وقت';

  @override
  String get stUpdateFailed => 'کام تازہ نہیں ہو سکا۔';

  @override
  String get stDeleteTitle => 'یہ کام حذف کریں؟';

  @override
  String get stDeleteFailed => 'کام حذف نہیں ہو سکا۔';

  @override
  String get stAssignedTo => 'جسے سونپا گیا';

  @override
  String get stAssignedBy => 'جس نے سونپا';

  @override
  String get stModuleShort => 'شعبہ';

  @override
  String get stDue => 'آخری تاریخ';

  @override
  String stMarkStatus(String status) {
    return '$status لکھیں';
  }

  @override
  String get dcTitle => 'میرے ریکارڈ';

  @override
  String get dcVoiceNote => 'آواز کا نوٹ';

  @override
  String get dcScanDocument => 'دستاویز اسکین کریں';

  @override
  String get dcUploadDocument => 'دستاویز اپ لوڈ کریں';

  @override
  String get dcSubtitle =>
      'ہر شعبے کی تصاویر اور دستاویزات، محفوظ شدہ حالت میں انکرپٹڈ۔ فائلیں جانور یا زمین کے ریکارڈ کے صفحے سے منسلک کریں۔';

  @override
  String get dcSearchHint => 'عنوان یا فائل کا نام تلاش کریں';

  @override
  String get dcAllModules => 'تمام شعبے';

  @override
  String get dcModuleGeneral => 'عمومی';

  @override
  String get dcModuleTransactions => 'لین دین';

  @override
  String get dcModuleContacts => 'رابطے';

  @override
  String get dcLoadFailed => 'دستاویزات لوڈ نہیں ہو سکیں۔';

  @override
  String get dcNoDocuments => 'کوئی دستاویز نہیں ملی۔';

  @override
  String get dcTooBig => 'فائل کا سائز زیادہ سے زیادہ 10 ایم بی ہو سکتا ہے۔';

  @override
  String dcUploaded(String name) {
    return '$name اپ لوڈ ہو گئی';
  }

  @override
  String get dcUploadFailed => 'فائل اپ لوڈ نہیں ہو سکی۔';

  @override
  String get dcOpenFailed => 'دستاویز کھولی نہیں جا سکی۔';

  @override
  String get dcDeleteTitle => 'دستاویز حذف کریں؟';

  @override
  String dcDeleteBody(String title) {
    return '\"$title\" ہمیشہ کے لیے حذف ہو جائے گی۔';
  }

  @override
  String get dcDeleteFailed => 'دستاویز حذف نہیں ہو سکی۔';

  @override
  String dcTextIn(String title) {
    return '\"$title\" میں موجود متن';
  }

  @override
  String get dcTextExtracted => 'متن نکالا گیا';

  @override
  String get dcActions => 'دستاویز کے اقدامات';

  @override
  String get dcView => 'دیکھیں';

  @override
  String get dcViewText => 'نکالا گیا متن دیکھیں';

  @override
  String get dcPhotosDocs => 'تصاویر اور دستاویزات';

  @override
  String get dcScanShort => 'اسکین';

  @override
  String get dcUploadShort => 'اپ لوڈ';

  @override
  String get dcNoneYet =>
      'ابھی کوئی تصویر یا دستاویز نہیں۔ جے پیگ، پی این جی، ویب پی یا پی ڈی ایف، زیادہ سے زیادہ 10 ایم بی۔';

  @override
  String get dcScanTitle => 'دستاویز اسکین کریں';

  @override
  String get dcTakePhoto => 'تصویر کھینچیں';

  @override
  String get dcChoosePhoto => 'تصویر منتخب کریں';

  @override
  String get dcOcrFailed =>
      'اس تصویر سے متن خود بخود نہیں پڑھا جا سکا — آپ اسے نیچے خود لکھ سکتے ہیں۔';

  @override
  String get dcScannedName => 'اسکین شدہ دستاویز';

  @override
  String get dcSaveScanned => 'اسکین شدہ دستاویز محفوظ کریں';

  @override
  String get dcTitleField => 'عنوان';

  @override
  String get dcNoOcr =>
      'ڈیوائس پر متن پہچاننے کے لیے اس پلیٹ فارم پر اینڈرائیڈ یا آئی او ایس ایپ درکار ہے — اگر آپ متن محفوظ اور تلاش کے قابل چاہتے ہیں تو اسے نیچے ہاتھ سے لکھیں۔';

  @override
  String get dcTextOnPhoto => 'اس تصویر پر موجود متن (اختیاری، قابلِ ترمیم)';

  @override
  String get dcVoiceDefault => 'آواز کا نوٹ';

  @override
  String get dcSaveVoice => 'آواز کا نوٹ محفوظ کریں';

  @override
  String get dcVoiceNeedText => 'پہلے نوٹ ریکارڈ کریں یا لکھیں۔';

  @override
  String get dcNoteField => 'نوٹ';

  @override
  String get dcNoteHint => 'مائیک دبا کر بولیں، یا یہاں لکھیں';

  @override
  String dcVoiceCouldNotStart(String reason) {
    return 'آواز کا اندراج شروع نہیں ہو سکا: $reason براہِ کرم نوٹ خود لکھیں۔';
  }

  @override
  String get dcListening => 'سن رہا ہے…';

  @override
  String get vcUnavailable => 'اس ڈیوائس پر آواز پہچاننے کی سہولت دستیاب نہیں۔';

  @override
  String get vcCouldNotListen => 'سننا شروع نہیں ہو سکا۔';

  @override
  String get vcStop => 'سننا بند کریں';

  @override
  String get vcSpeak => 'لکھنے کے بجائے بولیں';

  @override
  String fsBytes(int n) {
    return '$n بائٹ';
  }

  @override
  String fsKb(int n) {
    return '$n کے بی';
  }

  @override
  String fsMb(String n) {
    return '$n ایم بی';
  }

  @override
  String get seName => 'نام';

  @override
  String get sePlatformRole => 'پلیٹ فارم کا کردار';

  @override
  String get seChangePassword => 'پاس ورڈ بدلیں';

  @override
  String get seChangeEmail => 'ای میل بدلیں';

  @override
  String get seEnterCurrentPw => 'اپنا موجودہ پاس ورڈ درج کریں';

  @override
  String get seNewPwShort => 'نیا پاس ورڈ کم از کم 12 حروف کا ہونا چاہیے';

  @override
  String get seCurrentPw => 'موجودہ پاس ورڈ';

  @override
  String get seNewPw => 'نیا پاس ورڈ (12 یا زیادہ حروف)';

  @override
  String get seValidEmail => 'درست ای میل درج کریں';

  @override
  String seCurrentEmail(String email) {
    return 'موجودہ: $email';
  }

  @override
  String get seNewEmail => 'نئی ای میل';

  @override
  String get seAppearance => 'ظاہری شکل';

  @override
  String get seAppearanceHelp => 'منتخب کریں کہ ایپ کیسی نظر آئے۔';

  @override
  String get seDayNight => 'دن / رات';

  @override
  String get seDayNightHelp =>
      '\"خودکار\" آپ کی ڈیوائس کی روشن / تاریک ترتیب کی پیروی کرتا ہے۔ صرف اس ایپ میں بدلنے کے لیے دن یا رات منتخب کریں۔';

  @override
  String get seAuto => 'خودکار';

  @override
  String get seDay => 'دن';

  @override
  String get seNight => 'رات';

  @override
  String get thModernBlue => 'ماڈرن بلیو';

  @override
  String get thProfessional => 'پروفیشنل';

  @override
  String get thLuxury => 'لگژری سیاہ و سنہری';

  @override
  String get seLanguage => 'زبان';

  @override
  String get seSessionsFailed => 'سیشنز لوڈ نہیں ہو سکے۔';

  @override
  String get seNoSessions => 'کوئی فعال سیشن نہیں۔';

  @override
  String get seUnknownDevice => 'نامعلوم ڈیوائس';

  @override
  String seSignedIn(String when) {
    return 'لاگ ان $when';
  }

  @override
  String get seReminders => 'یاددہانیاں';

  @override
  String get seRemindersHelp =>
      'اس ڈیوائس پر ویکسین اور پیدائش کی تاریخوں، کم ذخیرے اور روزانہ خوراک کی یاددہانی کی مقامی اطلاعات۔ مفت — کسی اکاؤنٹ کی ضرورت نہیں۔ یہ ہر بار ایپ کھولنے پر تازہ ہوتی ہیں، اس لیے ایپ کو اپ ڈیٹ رکھیں۔';

  @override
  String get seRemindersOn => 'اس ڈیوائس پر یاددہانیاں';

  @override
  String get seFeedingReminder => 'روزانہ خوراک کی یاددہانی';

  @override
  String get seScheduling => 'یاددہانیاں مقرر ہو رہی ہیں…';

  @override
  String get seScheduleFailed => 'اس ڈیوائس پر یاددہانیاں مقرر نہیں ہو سکیں۔';

  @override
  String get seScheduled => 'یاددہانیاں مقرر ہو چکی ہیں۔';

  @override
  String get seTestSent => 'بھیج دی گئی — اپنی اطلاعات دیکھیں۔';

  @override
  String get seTestFailed =>
      'اطلاع نہیں بھیجی جا سکی۔ دیکھیں کہ یہ ڈیوائس / براؤزر اس ایپ کو اطلاعات کی اجازت دیتا ہے۔';

  @override
  String get seSendTest => 'آزمائشی اطلاع بھیجیں';

  @override
  String get seMfaEnabled => 'فعال';

  @override
  String get seMfaNotEnabled => 'آپ کے اکاؤنٹ پر فعال نہیں';

  @override
  String get seMfaDisableTitle => 'ایم ایف اے بند کریں';

  @override
  String get seMfaEnterCode =>
      'تصدیق کے لیے اپنا موجودہ 6 ہندسوں کا کوڈ درج کریں۔';

  @override
  String get seMfaInvalid => 'غلط کوڈ';

  @override
  String get seMfaDisable => 'بند کریں';

  @override
  String get seMfaScan =>
      'اسے اپنی تصدیقی ایپ (گوگل آتھنٹیکیٹر، آتھی وغیرہ) سے اسکین کریں، یا کلید خود درج کریں۔';

  @override
  String get seMfaConfirmField => 'تصدیق کے لیے 6 ہندسوں کا کوڈ درج کریں';

  @override
  String get seNpSaveFailed => 'آپ کی ترجیحات محفوظ نہیں ہو سکیں۔';

  @override
  String get seNpLoadFailed => 'اطلاعات کی ترتیبات لوڈ نہیں ہو سکیں۔';

  @override
  String get seNpEmailOk => 'منتخب کریں کہ ہر قسم کی اطلاع آپ تک کہاں پہنچے۔';

  @override
  String get seNpEmailOff =>
      'اس سرور پر ابھی ای میل ترتیب نہیں دی گئی (ایس ایم ٹی پی)، اس لیے صرف ایپ کے اندر کی اطلاعات دستیاب ہیں۔';

  @override
  String get seNpInApp => 'ایپ میں';

  @override
  String get seNpEmail => 'ای میل';

  @override
  String get seQuietHours => 'خاموش اوقات';

  @override
  String get seQuietOff => 'بند۔ ای میلز کسی بھی وقت آ سکتی ہیں۔';

  @override
  String seQuietOn(String start, String end, String zone) {
    return 'ای میلز $start سے $end تک رکی رہتی ہیں ($zone)۔ ایپ کے اندر کی اطلاعات پھر بھی آتی ہیں۔';
  }

  @override
  String get seQuietSet => 'خاموش اوقات مقرر کریں';

  @override
  String get seQuietChange => 'بدلیں';

  @override
  String get seQuietTurnOff => 'بند کریں';

  @override
  String get seAiTitle => 'اے آئی معاون';

  @override
  String get seAiAddKey => 'اے پی آئی کلید شامل کریں';

  @override
  String get seAiHelp =>
      'کلیدیں انکرپٹ ہو کر محفوظ ہوتی ہیں اور دوبارہ نہیں دکھائی جاتیں۔ اگر ایک فراہم کنندہ ناکام ہو تو اگلا آزمایا جاتا ہے۔ اے آئی صرف مسودے بناتا ہے؛ منظوری لوگ دیتے ہیں۔';

  @override
  String get seAiLoadFailed => 'اے آئی کی ترتیبات لوڈ نہیں ہو سکیں۔';

  @override
  String get seAiNotSet =>
      'ترتیب نہیں دی گئی۔ اے آئی کے بغیر ہاتھ سے اندراج کام کرتا ہے۔';

  @override
  String seAiKeyHint(String model, String hint) {
    return '$model · کلید …$hint';
  }

  @override
  String seAiUsage(int requests, int failures, int tokens) {
    return 'اس مہینے: $requests درخواستیں، $failures ناکام، $tokens ٹوکنز';
  }

  @override
  String seAiLimit(int n) {
    return 'حد $n/مہینہ';
  }

  @override
  String get seAiTestOk => '✓ رابطہ درست ہے';

  @override
  String get seAiTestFail => 'رابطہ ناکام رہا';

  @override
  String seAiTestFailDetail(String message) {
    return 'ناکام: $message';
  }

  @override
  String get seAiRemoved => 'اے پی آئی کلید ہٹا دی گئی۔';

  @override
  String get seAiTest => 'رابطہ آزمائیں';

  @override
  String get seAiAddTitle => 'اینتھروپک اے پی آئی کلید شامل کریں';

  @override
  String get seAiSaveFallback => 'اے پی آئی کلید محفوظ نہیں ہو سکی۔';

  @override
  String get seAiPasteKey => 'پوری اے پی آئی کلید پیسٹ کریں۔';

  @override
  String get seAiLimitInvalid =>
      'ماہانہ حد 0 سے اوپر کوئی مکمل عدد ہونی چاہیے۔';

  @override
  String get seAiKeyField => 'اے پی آئی کلید';

  @override
  String get seAiModel => 'ماڈل';

  @override
  String get seAiOrder => 'ترتیب (1 پہلے آزمایا جاتا ہے)';

  @override
  String get seAiMonthlyLimit => 'ماہانہ درخواستوں کی حد (اختیاری)';

  @override
  String get seSomethingWrong => 'کچھ غلط ہو گیا۔';

  @override
  String get seTipsTitle => 'سرفہرست 3 کاروبار کے مشورے';

  @override
  String get seTipsAdd => 'مشورہ شامل کریں';

  @override
  String get seTipsHelp =>
      'ڈیش بورڈ پر دکھایا جاتا ہے — ہر زمرے کا سب سے نیا فعال مشورہ۔';

  @override
  String get seTipsFailed => 'مشورے لوڈ نہیں ہو سکے۔';

  @override
  String get seTipsEmpty => 'ابھی کوئی مشورہ نہیں۔';

  @override
  String get seTipDeleteTitle => 'یہ مشورہ حذف کریں؟';

  @override
  String get seTipDeleteFailed => 'مشورہ حذف نہیں ہو سکا۔';

  @override
  String get seTipUpdateFailed => 'مشورہ تازہ نہیں ہو سکا۔';

  @override
  String seTipRow(String category, String state) {
    return '$category · $state';
  }

  @override
  String get seTipAddTitle => 'مشورہ شامل کریں';

  @override
  String get seTipNeedTitle => 'عنوان درج کریں';

  @override
  String get seTipNeedBody => 'مختصر مشورہ درج کریں';

  @override
  String get seTipBodyField => 'مشورہ (2-3 سطریں)';

  @override
  String get seTipImageUrl => 'تصویر کا لنک (اختیاری)';

  @override
  String get seTipReadMore => 'مزید پڑھیں کا لنک (اختیاری)';

  @override
  String get seBkRestoredTitle => 'بیک اپ بحال ہو گیا';

  @override
  String seBkRestoredBody(String name) {
    return '\"$name\" بنا دیا گیا ہے۔ آپ کی موجودہ ورک اسپیس میں کوئی تبدیلی نہیں ہوئی۔\n\nکیا بحال شدہ ورک اسپیس ابھی کھولیں؟';
  }

  @override
  String get seBkStay => 'یہیں رہیں';

  @override
  String get seBkOpen => 'کھولیں';

  @override
  String get seBkValid => 'بیک اپ درست ہے';

  @override
  String get seBkInvalid => 'بیک اپ کی تصدیق ناکام رہی';

  @override
  String get seBkValidBody =>
      'فائل مکمل اور غیر تبدیل شدہ ہے، اور ہر لین دین متوازن ہے۔ اسے بحال کیا جا سکتا ہے۔';

  @override
  String get seBkInvalidBody => 'فائل سالمیت کی جانچ میں کامیاب نہیں ہوئی۔';

  @override
  String seBkShareSubject(String day) {
    return 'چاولی اسمارٹ فارمز کا بیک اپ — $day';
  }

  @override
  String seBkShareText(String day) {
    return '$day کا فارم ڈیٹا بیک اپ۔ اسے کسی محفوظ جگہ رکھیں — گوگل ڈرائیو، ون ڈرائیو، واٹس ایپ، یا خود کو ای میل کریں۔';
  }

  @override
  String get seBkRestoreTitle => 'یہ بیک اپ بحال کریں؟';

  @override
  String get seBkRestoreBody =>
      'پہلے بیک اپ کی تصدیق ہوتی ہے، پھر اسے نئی ورک اسپیس میں بحال کیا جاتا ہے۔ آپ کی موجودہ ورک اسپیس جیسی ہے ویسی رہتی ہے۔';

  @override
  String get seBkRestore => 'بحال کریں';

  @override
  String get seBkDeleteTitle => 'یہ بیک اپ حذف کریں؟';

  @override
  String get seBkDeleteBody => 'بیک اپ فائل ہمیشہ کے لیے حذف ہو جائے گی۔';

  @override
  String get seBkDeleted => 'بیک اپ حذف ہو گیا۔';

  @override
  String get seBkTitle => 'بیک اپ اور بحالی';

  @override
  String get seBkHelp =>
      'اس ورک اسپیس کے تمام ریکارڈ اور دستاویزات کے انکرپٹڈ بیک اپ، جو اس سرور پر محفوظ ہوتے ہیں۔';

  @override
  String get seBkManual =>
      'دستی کلاؤڈ بیک اپ: ابھی گوگل ڈرائیو / ون ڈرائیو سے براہِ راست لاگ ان نہیں ہے — بیک اپ فائل خود ڈاؤن لوڈ کریں یا سیدھی ڈرائیو، واٹس ایپ یا ای میل پر شیئر کریں۔';

  @override
  String get seBkStatusFailed => 'بیک اپ کی حالت لوڈ نہیں ہو سکی۔';

  @override
  String get seBkNone => 'ابھی کوئی بیک اپ نہیں۔';

  @override
  String seBkLast(String when, int count, String size) {
    return 'آخری کامیاب بیک اپ: $when · $count بیک اپ، $size';
  }

  @override
  String get seBkLatestFailed => 'تازہ ترین بیک اپ ناکام رہا۔';

  @override
  String seBkLatestFailedDetail(String error) {
    return 'تازہ ترین بیک اپ ناکام رہا: $error';
  }

  @override
  String get seBkAuto => 'خودکار روزانہ بیک اپ (02:00)';

  @override
  String seBkKeeps(int n) {
    return 'آخری $n خودکار بیک اپ رکھتا ہے۔ دستی بیک اپ اس وقت تک رہتے ہیں جب تک آپ انہیں حذف نہ کریں۔';
  }

  @override
  String get seBkKeepCount => 'رکھنے کے لیے خودکار بیک اپ: ';

  @override
  String get seBkDone => 'بیک اپ مکمل ہو گیا۔';

  @override
  String get seBkNow => 'ابھی بیک اپ لیں';

  @override
  String get seBkShareLatest => 'تازہ ترین بیک اپ ڈاؤن لوڈ / شیئر کریں';

  @override
  String get seBkFromFile => 'فائل سے بحال کریں';

  @override
  String get seBkListFailed => 'بیک اپ لوڈ نہیں ہو سکے۔';

  @override
  String get seBkListEmpty => 'ابھی کوئی بیک اپ نہیں۔';

  @override
  String get seBkActions => 'بیک اپ کے اقدامات';

  @override
  String get seBkVerify => 'تصدیق کریں';

  @override
  String get seBkShare => 'شیئر کریں (ڈرائیو، واٹس ایپ، ای میل…)';

  @override
  String get seBkRestoreNew => 'نئی ورک اسپیس میں بحال کریں';

  @override
  String get evManual => 'دستی';

  @override
  String get evAutomatic => 'خودکار';

  @override
  String get seWaLogTitle => 'واٹس ایپ پیغامات کا ریکارڈ';

  @override
  String get seWaNoMessages => 'ابھی کوئی پیغام نہیں۔';

  @override
  String seWaError(String error) {
    return 'خرابی: $error';
  }

  @override
  String get seWaLoadFailed => 'واٹس ایپ کی ترتیبات لوڈ نہیں ہو سکیں۔';

  @override
  String get seWaHelp =>
      'واٹس ایپ سے بتائیں کہ کیا ہوا؛ یہ یہاں مسودہ بن جاتا ہے جسے کوئی منظور کرتا ہے۔ سرکاری واٹس ایپ بزنس کلاؤڈ اے پی آئی استعمال ہوتی ہے۔';

  @override
  String get seWaNotConnected => 'ابھی منسلک نہیں۔';

  @override
  String seWaBusinessNumber(String number, String state) {
    return 'کاروباری نمبر: $number · $state';
  }

  @override
  String get seWaOn => 'چالو';

  @override
  String get seWaOff => 'بند';

  @override
  String get seWaWebhook =>
      'ویب ہک لنک (اس سرور کا عوامی ایچ ٹی ٹی پی ایس پتہ)';

  @override
  String get seWaVerifyToken => 'تصدیقی ٹوکن';

  @override
  String get seWaUpdateConn => 'رابطہ تازہ کریں';

  @override
  String get seWaConnect => 'واٹس ایپ بزنس سے جوڑیں';

  @override
  String get seWaMessageLog => 'پیغامات کا ریکارڈ';

  @override
  String get seWaMyPhone => 'میرا فون';

  @override
  String get seWaNeedAdmin => 'پہلے مالک یا ایڈمن کو واٹس ایپ جوڑنا ہو گا۔';

  @override
  String seWaLinked(String phone) {
    return 'منسلک: $phone';
  }

  @override
  String get seWaUnlink => 'منسلکی ختم کریں';

  @override
  String get seWaMyNumber => 'میرا واٹس ایپ نمبر';

  @override
  String get seWaGetCode => 'منسلک کرنے کا کوڈ لیں';

  @override
  String seWaCode(String code) {
    return 'کوڈ: $code';
  }

  @override
  String get seWaInstructions =>
      'اپنے فون سے یہ کوڈ واٹس ایپ پیغام میں کاروباری نمبر پر بھیجیں۔';

  @override
  String get seWaSentIt => 'میں نے بھیج دیا، دوبارہ دیکھیں';

  @override
  String get seCopy => 'کاپی کریں';

  @override
  String get seWaConnTitle => 'واٹس ایپ بزنس کا رابطہ';

  @override
  String get seWaConnFallback => 'رابطہ محفوظ نہیں ہو سکا۔';

  @override
  String get seWaNeedPhoneId => 'میٹا سے عددی فون نمبر آئی ڈی درج کریں۔';

  @override
  String get seWaNeedToken => 'رسائی کا ٹوکن پیسٹ کریں۔';

  @override
  String get seWaNeedSecret => 'ایپ کا خفیہ کوڈ پیسٹ کریں۔';

  @override
  String get seWaConnHelp =>
      'میٹا فار ڈیولپرز ← آپ کی ایپ ← واٹس ایپ ← اے پی آئی سیٹ اپ سے۔ ٹوکن اور خفیہ کوڈ انکرپٹ ہو کر محفوظ ہوتے ہیں۔';

  @override
  String get seWaPhoneId => 'فون نمبر آئی ڈی';

  @override
  String get seWaBusinessPhone => 'کاروباری فون (ارکان کو دکھایا جاتا ہے)';

  @override
  String get seWaToken => 'مستقل رسائی کا ٹوکن';

  @override
  String get seWaSecret => 'ایپ کا خفیہ کوڈ';

  @override
  String get seWaEnabled => 'فعال';

  @override
  String get aiTitle => 'اے آئی معاون';

  @override
  String get aiSubtitle =>
      'انگریزی، اردو یا رومن اردو میں لکھیں۔ معاون ایک مسودہ تیار کرتا ہے؛ آپ اسے دیکھ کر منظور کرتے ہیں۔ آپ کی منظوری کے بغیر کچھ محفوظ نہیں ہوتا۔';

  @override
  String get aiFailed => 'معاون مسودہ نہیں بنا سکا۔';

  @override
  String get aiHint =>
      'مثلاً \"2 بکریاں 90 ہزار میں بیچیں، پیسے نقد آئے\" یا \"سلطان کا وزن 42 کلو\"';

  @override
  String aiVoiceFailed(String reason) {
    return 'آواز کا اندراج شروع نہیں ہو سکا: $reason براہِ کرم خود لکھیں۔';
  }

  @override
  String get aiCreateDraft => 'مسودہ بنائیں';

  @override
  String get aiReadReceipt => 'رسید پڑھیں';

  @override
  String get aiTabReview => 'جائزے کے لیے';

  @override
  String get aiTabApproved => 'منظور شدہ';

  @override
  String get aiTabRejected => 'مسترد';

  @override
  String get aiDraftsFailed => 'مسودے لوڈ نہیں ہو سکے۔';

  @override
  String get aiNoDrafts => 'جائزے کا منتظر کوئی مسودہ نہیں۔';

  @override
  String get aiNothing => 'ابھی یہاں کچھ نہیں۔';

  @override
  String get drApproved => 'منظور ہو کر محفوظ ہو گیا۔';

  @override
  String get drApproveFailed => 'یہ مسودہ منظور نہیں ہو سکا۔';

  @override
  String get drRejectFailed => 'یہ مسودہ مسترد نہیں ہو سکا۔';

  @override
  String drOptional(String label) {
    return '$label (اختیاری)';
  }

  @override
  String get drChoose => 'منتخب کریں…';

  @override
  String drSourceWhatsapp(String phone) {
    return 'واٹس ایپ $phone';
  }

  @override
  String get drSourceWhatsappPlain => 'واٹس ایپ';

  @override
  String get drSourceReceipt => 'رسید';

  @override
  String get drSourceTyped => 'لکھا ہوا';

  @override
  String drSourceLine(String source, String when) {
    return '$source · $when';
  }

  @override
  String get drCheckValues =>
      'منظور کرنے سے پہلے نیچے دی گئی قدریں غور سے دیکھ لیں۔';

  @override
  String drAmountLine(String value) {
    return 'رقم $value';
  }

  @override
  String drRejected(String reason) {
    return 'مسترد: $reason';
  }

  @override
  String get drRejectedPlain => 'مسترد';

  @override
  String get drReceivedInto => 'وصولی کا کھاتہ';

  @override
  String get drPaidFrom => 'ادائیگی کا کھاتہ';

  @override
  String get drCategory => 'زمرہ';

  @override
  String get drAnimal => 'جانور';

  @override
  String get drLand => 'زمین';

  @override
  String get drMemo => 'یادداشت';

  @override
  String get drType => 'قسم';

  @override
  String get drDescription => 'تفصیل';

  @override
  String get drMedicine => 'دوا';

  @override
  String get drNextDue => 'اگلی تاریخ';

  @override
  String get drWeightKg => 'وزن (کلوگرام)';

  @override
  String get drApprove => 'منظور کریں اور محفوظ کریں';

  @override
  String get drReject => 'مسترد کریں';

  @override
  String drSummaryMoney(String kind, String amount) {
    return '$kind $amount';
  }

  @override
  String get hpTitle => 'مدد اور معاونت';

  @override
  String get hpSubtitle => 'ایپ کے شعبوں کی مختصر رہنمائی۔';

  @override
  String get hpT1 => 'آمدنی اور اخراجات درج کرنا';

  @override
  String get hpB1 =>
      'لین دین درج کرنے کے لیے فوری اقدامات کا ٹائل یا بینک اور کھاتے کی اسکرین استعمال کریں۔ ایپ آپ کے لیے خود بخود درست دوہرا اندراج کرتی ہے۔';

  @override
  String get hpT2 => 'اپنے ریوڑ کا انتظام';

  @override
  String get hpB2 =>
      'بکریوں کی اسکرین سے جانور، صحت کے ریکارڈ اور نسل کشی کے واقعات شامل کریں۔ ڈیش بورڈ اگلے 30 دنوں میں واجب الادا کام دکھاتا ہے۔';

  @override
  String get hpT3 => 'زراعت اور زمین';

  @override
  String get hpB3 =>
      'زراعت کی اسکرین پر فصلوں کو بوائی سے کٹائی تک دیکھیں، اور زمین کے ریکارڈ میں ٹکڑے، ملکیت اور پٹے سنبھالیں۔';

  @override
  String get hpT4 => 'بیک اپ';

  @override
  String get hpB4 =>
      'دستی بیک اپ لینے، بحال کرنے یا خودکار روزانہ بیک اپ دیکھنے کے لیے ترتیبات میں جائیں۔';

  @override
  String get hpT5 => 'اے آئی معاون اور واٹس ایپ';

  @override
  String get hpB5 =>
      'اے آئی معاون کو متن یا رسید کی تصویر بھیجیں، یا اپنے منسلک واٹس ایپ نمبر پر پیغام بھیجیں، تاکہ آپ کے جائزے اور منظوری کے لیے مسودہ ریکارڈ بن جائے۔';

  @override
  String get abTitle => 'تعارف';

  @override
  String get abTagline => 'بکریوں اور زراعت کا منتظم';

  @override
  String get abVersion => 'ورژن';

  @override
  String get abPlatform => 'پلیٹ فارم';

  @override
  String get abPlatformValue => 'ویب، ونڈوز، اینڈرائیڈ، آئی او ایس';

  @override
  String get abModules => 'شعبے';

  @override
  String get abModulesValue =>
      'مالیات، بکریوں کا فارم، زراعت، زمین، ذخیرہ، دودھ کا ریکارڈ، عملہ، رپورٹس، واٹس ایپ، اے آئی معاون، بیک اپ';

  @override
  String get amTitle => 'ایڈمن کنسول';

  @override
  String get amSubtitle =>
      'پورے پلیٹ فارم کا انتظام۔ حالت یا کردار بدلنے کے لیے ایم ایف اے فعال کے ساتھ سپر ایڈمن مالک کا کردار درکار ہے۔';

  @override
  String get amTabWorkspaces => 'ورک اسپیسز';

  @override
  String get amTabUsers => 'صارفین';

  @override
  String get amTabLogs => 'نظام کے لاگز';

  @override
  String get amWsFailed => 'ورک اسپیسز لوڈ نہیں ہو سکیں۔';

  @override
  String get amNoWs => 'ابھی کوئی ورک اسپیس موجود نہیں۔';

  @override
  String amRoleCount(int count, String role) {
    return '$count $role';
  }

  @override
  String amWsLine1(String slug, int count, String roles) {
    return '$slug · $count ارکان$roles';
  }

  @override
  String amWsOwner(String name) {
    return 'مالک: $name';
  }

  @override
  String amWsLine3(String date, int animals, int parcels, int transactions) {
    return 'بنائی گئی $date · $animals جانور · $parcels زمین کے ٹکڑے · $transactions لین دین';
  }

  @override
  String get amFeatureFlags => 'خصوصیات کے سوئچ';

  @override
  String get amUsersFailed => 'صارفین لوڈ نہیں ہو سکے۔';

  @override
  String get amNoWorkspaces => 'کوئی ورک اسپیس نہیں';

  @override
  String amUserLine1(String email, String role, String mfa, String lang) {
    return '$email · $role$mfa · $lang';
  }

  @override
  String get amMfaOn => ' · ایم ایف اے فعال';

  @override
  String get amLangEn => 'انگریزی';

  @override
  String get amLangUr => 'اردو';

  @override
  String amJoined(String date) {
    return 'شمولیت $date';
  }

  @override
  String amLastLogin(String date) {
    return ' · آخری لاگ ان $date';
  }

  @override
  String get amNeverLogged => ' · کبھی لاگ ان نہیں ہوا';

  @override
  String get amResetCodeTip => 'پاس ورڈ ری سیٹ کوڈ بنائیں';

  @override
  String get amOwnerLocked => 'مالک کا اکاؤنٹ یہاں تبدیل نہیں ہو سکتا';

  @override
  String get amFilterHint => 'کارروائی کے مطابق فلٹر کریں';

  @override
  String get amApplyFilter => 'فلٹر لگائیں';

  @override
  String get amRefresh => 'تازہ کریں';

  @override
  String get amLogsFailed => 'نظام کا لاگ لوڈ نہیں ہو سکا۔';

  @override
  String get amNoLogs => 'کوئی لاگ اندراج نہیں ملا۔';

  @override
  String get amPlatformLevel => 'پلیٹ فارم کی سطح';

  @override
  String get amSystem => 'نظام';

  @override
  String get amResetTitle => 'پاس ورڈ ری سیٹ کوڈ';

  @override
  String amResetBody(String email) {
    return 'یہ کوڈ $email کو پڑھ کر سنائیں (فون، واٹس ایپ وغیرہ سے):';
  }

  @override
  String amExpires(String time) {
    return '$time پر ختم ہو جائے گا (اب سے 1 گھنٹے بعد)۔';
  }

  @override
  String amFlagsTitle(String name) {
    return 'خصوصیات کے سوئچ — $name';
  }

  @override
  String get amFlagsFailed => 'سوئچ لوڈ نہیں ہو سکے۔';

  @override
  String get amActionFailed => 'کارروائی ناکام رہی۔';

  @override
  String get amFlagCrops => 'زراعت';

  @override
  String get fpEnterEmail => 'اپنی ای میل درج کریں';

  @override
  String get fpFailed => 'اس وقت یہ عمل مکمل نہیں ہو سکا۔';

  @override
  String get fpEnterCode => '6 ہندسوں کا کوڈ درج کریں';

  @override
  String get fpPwShort => 'پاس ورڈ کم از کم 12 حروف کا ہونا چاہیے';

  @override
  String get fpDone =>
      'پاس ورڈ ری سیٹ ہو گیا۔ اب آپ نئے پاس ورڈ سے لاگ ان کر سکتے ہیں۔';

  @override
  String get fpInvalid => 'یہ کوڈ غلط ہے یا اس کی مدت ختم ہو چکی ہے۔';

  @override
  String get fpTitle => 'اپنا پاس ورڈ ری سیٹ کریں';

  @override
  String get fpBack => 'لاگ ان پر واپس';

  @override
  String get fpIntro =>
      'اپنے اکاؤنٹ کی ای میل درج کریں۔ اگر اس ایپ میں ای میل ترتیب دی گئی ہے تو آپ کو کوڈ ملے گا۔ ورنہ اپنے ورک اسپیس ایڈمن یا سپر ایڈمن سے کوڈ مانگیں۔';

  @override
  String get fpRequest => 'ری سیٹ کوڈ طلب کریں';

  @override
  String fpRequested(String email) {
    return '$email کے لیے 6 ہندسوں کا کوڈ طلب کیا گیا۔';
  }

  @override
  String get fpCodeField => '6 ہندسوں کا کوڈ';

  @override
  String get fpReset => 'پاس ورڈ ری سیٹ کریں';

  @override
  String get fpDifferentEmail => 'دوسری ای میل استعمال کریں';

  @override
  String get loginForgot => 'پاس ورڈ بھول گئے؟';

  @override
  String get wsMinChars => 'کم از کم 2 حروف درج کریں';

  @override
  String get rmChannel => 'فارم کی یاددہانیاں';

  @override
  String get rmChannelDesc => 'ویکسین، پیدائش اور ذخیرے کی یاددہانیاں';

  @override
  String get rmTestTitle => 'یاددہانیاں چالو ہیں';

  @override
  String get rmTestBody =>
      'ویکسین، پیدائش اور کم ذخیرے کے لیے آپ کو اسی طرح کی یاددہانیاں ملیں گی۔';

  @override
  String rmHealthDue(String type) {
    return 'واجب الادا: $type';
  }

  @override
  String rmHealthOverdue(String type) {
    return 'تاخیر شدہ: $type';
  }

  @override
  String get rmKiddingTitle => 'متوقع پیدائش';

  @override
  String rmKiddingBody(String dam) {
    return '$dam کے بچہ دینے کا وقت قریب ہے';
  }

  @override
  String rmLowTitle(String name) {
    return 'ذخیرہ کم ہے: $name';
  }

  @override
  String rmLowBody(String qty, String unit, String threshold) {
    return 'صرف $qty $unit باقی (حد $threshold $unit سے کم)';
  }

  @override
  String get rmFeedTitle => 'خوراک کا وقت';

  @override
  String get rmFeedBody => 'جانوروں کو چارہ ڈالنے کا وقت ہو گیا۔';

  @override
  String get apPhotoFailed => 'تصویر مقرر نہیں ہو سکی۔';

  @override
  String get authTestMfa => 'آزمائشی اکاؤنٹ کے لیے تصدیقی کوڈ درکار ہے۔';

  @override
  String get wsLoadFailed =>
      'ورک اسپیسز لوڈ نہیں ہو سکیں۔ اپنا انٹرنیٹ چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get timeAm => 'صبح';

  @override
  String get timePm => 'شام';

  @override
  String get memoReversal => 'الٹی اندراج';

  @override
  String memoReversalOf(String memo) {
    return 'الٹی اندراج برائے: $memo';
  }

  @override
  String get deviceAndroid => 'اینڈرائیڈ ڈیوائس';

  @override
  String get deviceIos => 'آئی فون / آئی پیڈ';

  @override
  String get deviceWindows => 'ونڈوز کمپیوٹر';

  @override
  String get deviceMac => 'میک کمپیوٹر';

  @override
  String get deviceLinux => 'لینکس کمپیوٹر';

  @override
  String get deviceWeb => 'ویب براؤزر';

  @override
  String get deviceOther => 'ڈیوائس';

  @override
  String get acctHhCash => 'گھریلو نقد';

  @override
  String get acctHhBank => 'گھریلو بینک کھاتہ';

  @override
  String get acctSalary => 'تنخواہ';

  @override
  String get acctHhOtherIncome => 'گھریلو دیگر آمدنی';

  @override
  String get acctGroceries => 'راشن';

  @override
  String get acctUtilities => 'یوٹیلیٹی بل';

  @override
  String get acctMedical => 'علاج معالجہ';

  @override
  String get acctEducation => 'تعلیم';

  @override
  String get acctTransport => 'آمد و رفت';

  @override
  String get acctHhOtherExpense => 'گھریلو دیگر اخراجات';

  @override
  String get rpFormatCsv => 'سی ایس وی';

  @override
  String get rpFormatPdf => 'پی ڈی ایف';

  @override
  String get aiModelOpus => 'Claude Opus 5.5 (سب سے طاقتور)';

  @override
  String get aiModelSonnet => 'Claude Sonnet 5.5 (تیز، کم خرچ)';

  @override
  String get aiModelHaiku => 'Claude Haiku 5.5 (سب سے تیز، سب سے کم خرچ)';

  @override
  String get searchGroupMenu => 'مینیو';

  @override
  String get ctDeleteTitle => 'یہ رابطہ حذف کریں؟';

  @override
  String ctDeleteBody(String name) {
    return '$name آپ کے گاہکوں اور سپلائرز سے ہٹا دیا جائے گا۔ پچھلا لین دین اور انوائسز ریکارڈ میں رہیں گی۔';
  }

  @override
  String get ctDeleteFailed => 'یہ رابطہ حذف نہیں ہو سکا۔';

  @override
  String get ctDeleted => 'رابطہ حذف ہو گیا۔';

  @override
  String get ctHasHistory =>
      'اس رابطے کا لین دین یا انوائسز موجود ہیں، اس لیے اسے حذف نہیں کیا جا سکتا۔ اسے غیر فعال کر دیں۔';

  @override
  String get adDeleteTitle => 'یہ جانور حذف کریں؟';

  @override
  String adDeleteBody(String tag) {
    return '$tag اپنے صحت، وزن اور دودھ کے ریکارڈ سمیت حذف ہو جائے گا۔ یہ عمل واپس نہیں ہو سکتا۔';
  }

  @override
  String get adDeleted => 'جانور حذف ہو گیا۔';

  @override
  String get adDeleteFailed => 'یہ جانور حذف نہیں ہو سکا۔';

  @override
  String get adHasHistory =>
      'اس جانور کا لین دین، نسل کشی کا ریکارڈ، اولاد یا دستاویزات موجود ہیں، اس لیے اسے حذف نہیں کیا جا سکتا۔ اسے فروخت شدہ یا فوت شدہ لکھیں۔';

  @override
  String get seFonts => 'فونٹس';

  @override
  String get seFontsHelp =>
      'پوری ایپ کی تحریر چھوٹی یا بڑی کریں۔ یہ تبدیلی اس ڈیوائس پر محفوظ رہتی ہے۔';

  @override
  String get seFontSize => 'تحریر کا سائز';

  @override
  String get seFontSmall => 'چھوٹا';

  @override
  String get seFontNormal => 'عام';

  @override
  String get seFontLarge => 'بڑا';

  @override
  String get seFontXLarge => 'بہت بڑا';

  @override
  String get seFontSample => 'نمونہ: کل بکریاں 24 · فعال کھاتے 3';

  @override
  String get seFontReset => 'عام سائز پر واپس';

  @override
  String get ncTabTasks => 'کام';

  @override
  String get ncTabCustomers => 'گاہک';

  @override
  String get ncAllCaughtUp => 'سب کچھ دیکھ لیا گیا ہے۔';

  @override
  String get seBranding => 'لوگو اور تصاویر';

  @override
  String get seBrandingHelp =>
      'ایپ میں نظر آنے والا لوگو اور تصاویر بدلیں۔ کسی کوڈ کی ضرورت نہیں: تصویر چنیں اور وہ ہر جگہ نظر آئے گی۔';

  @override
  String get brSlotLogo => 'لوگو (سائیڈ مینو)';

  @override
  String get brSlotHero => 'ڈیش بورڈ کا بینر';

  @override
  String get brSlotGoat => 'بکریوں کے کارڈ کی تصویر';

  @override
  String get brSlotCrops => 'زراعت کے کارڈ کی تصویر';

  @override
  String get brChoose => 'تصویر چنیں';

  @override
  String get brReplace => 'تصویر بدلیں';

  @override
  String get brRemove => 'ہٹائیں';

  @override
  String get brUsingDefault => 'اصل تصویر استعمال ہو رہی ہے';

  @override
  String get brUsingCustom => 'اپنی تصویر';

  @override
  String get brMonogram => 'مونوگرام';

  @override
  String get brMonogramHelp =>
      'زیادہ سے زیادہ 3 حروف جو لوگو کی تصویر لگانے تک لوگو کی جگہ نظر آتے ہیں۔';

  @override
  String get brMonogramSave => 'مونوگرام محفوظ کریں';

  @override
  String get brSaved => 'محفوظ ہو گیا۔';

  @override
  String get brRemoved => 'تصویر ہٹا دی گئی۔';

  @override
  String get brUploadFailed => 'یہ تصویر محفوظ نہیں ہو سکی۔';

  @override
  String get brTooLarge =>
      'چھوٹا کرنے کے بعد بھی یہ تصویر بہت بڑی ہے۔ کوئی چھوٹی تصویر چنیں۔';

  @override
  String get brBadImage =>
      'یہ فائل ایسی تصویر نہیں جسے ایپ پڑھ سکے۔ کوئی دوسری تصویر چنیں۔';

  @override
  String get brOwnerOnly => 'لوگو اور تصاویر صرف مالک یا ایڈمن بدل سکتا ہے۔';

  @override
  String get dbCustomize => 'ترتیب بدلیں';

  @override
  String get dbCustomizeHint =>
      'کارڈز کو گھسیٹ کر ترتیب بدلیں، کسی بھی کارڈ کا سائز بدلیں یا اسے چھپائیں۔';

  @override
  String get dbGoodDay => 'آج آپ کے فارم پر';

  @override
  String get dbKpiTitle => 'اہم اعداد و شمار';

  @override
  String get dbChartEmpty =>
      'ابھی کوئی آمدنی یا خرچ درج نہیں۔ پہلا لین دین درج ہوتے ہی چارٹ نظر آئے گا۔';

  @override
  String get dbArrange => 'ترتیب';

  @override
  String get dbArrangeDone => 'مکمل';

  @override
  String get seMenu => 'مینو';

  @override
  String get seMenuHelp =>
      'مینو کی ترتیب بدلنے کے لیے ہینڈل کو گھسیٹیں اور کسی صفحے کو چھپانے کے لیے سوئچ استعمال کریں۔ ڈیش بورڈ اور ترتیبات ہمیشہ رہتے ہیں۔';

  @override
  String get seMenuReset => 'اصل مینو بحال کریں';

  @override
  String get seAccent => 'نمایاں رنگ';

  @override
  String get seAccentHelp =>
      'بٹنوں، نمایاں چیزوں اور فعال مینو آئٹم کا رنگ چنیں۔';

  @override
  String get seAccentDefault => 'اصل';

  @override
  String get seTabWorkspace => 'ورک اسپیس';

  @override
  String get seTabSecurity => 'سیکیورٹی';

  @override
  String get chwTabGoat => 'بکریوں کا فارم';

  @override
  String get chwTabAgri => 'زراعت';

  @override
  String get chwTabDomestic => 'گھریلو انتظام';

  @override
  String get chwTabStaff => 'عملہ';

  @override
  String get chwTabCalc => 'کیلکولیٹر';

  @override
  String get chwTabWhatsapp => 'واٹس ایپ';

  @override
  String get chwLogin => 'لاگ ان';

  @override
  String get chwLogout => 'لاگ آؤٹ';

  @override
  String get chwSignedIn => 'آپ لاگ ان ہیں';

  @override
  String get chwSearch => 'تلاش';

  @override
  String get chwNotifHeading => 'اطلاعات';

  @override
  String get chwNotif1Title => 'بکریوں کا فارم';

  @override
  String get chwNotif1Body => '2 نئی ویکسینیشن';

  @override
  String get chwNotif2Title => 'زراعت';

  @override
  String get chwNotif2Body => 'کل فصل پر سپرے طے ہے';

  @override
  String get chwNotif3Title => 'عملہ';

  @override
  String get chwNotif3Body => 'چھٹی کی درخواست زیرِ التوا';

  @override
  String get chwNotif4Title => 'اہم';

  @override
  String get chwNotif4Body => 'چارے کا ذخیرہ کم ہے';

  @override
  String get chwBankHeading => 'بینک مینجمنٹ';

  @override
  String get chwBankSummary => 'بینک اکاؤنٹس کا خلاصہ';

  @override
  String get chwTotalBalance => 'کل بیلنس';

  @override
  String get chwViewDetails => 'تفصیل دیکھیں';

  @override
  String get chwWeather => 'موسم';

  @override
  String get chwWeatherLine1 => '28 ڈگری • جزوی ابر آلود';

  @override
  String get chwWeatherLine2 => 'نمی 62%';

  @override
  String get chwTips => 'مشورے';

  @override
  String get chwTipsLine1 => 'سردیوں میں چارے کی دیکھ بھال';

  @override
  String get chwTipsLine2 => 'خشک گھاس زیادہ کھلائیں';

  @override
  String get chwShortcut => 'شارٹ کٹ';

  @override
  String get chwShortcutLine1 => 'خرچ شامل کریں';

  @override
  String get chwShortcutLine2 => 'فوری اندراج';

  @override
  String get chwNavHome => 'ہوم';

  @override
  String get chwNavFarm => 'فارم';

  @override
  String get chwNavAi => 'اے آئی';

  @override
  String get chwNavBank => 'بینک';

  @override
  String get chwNavAlerts => 'الرٹس';

  @override
  String get chwNavSettings => 'ترتیبات';

  @override
  String get chwTestMode => 'ٹیسٹ موڈ - آف لائن پریویو';

  @override
  String get chwWhatsappEmpty => 'ابھی کوئی چیٹ نہیں';

  @override
  String get chwNavConnectAi => 'اے آئی سے جڑیں';

  @override
  String get navScanner => 'سکینر';

  @override
  String get scSubtitle =>
      'کاغذات، رسیدیں اور تصاویر سکین کریں اور درست فولڈر میں محفوظ کریں۔';

  @override
  String get scScanDocument => 'دستاویز سکین کریں';

  @override
  String get scFromGallery => 'گیلری سے';

  @override
  String get scReadQr => 'کیو آر / بارکوڈ پڑھیں';

  @override
  String scPages(int count) {
    return 'صفحات: $count';
  }

  @override
  String get scFolder => 'فولڈر میں محفوظ کریں';

  @override
  String get scFolderGeneral => 'عام دستاویزات';

  @override
  String get scFolderAnimal => 'بکری';

  @override
  String get scFolderLand => 'زمین';

  @override
  String get scPickAnimal => 'بکری منتخب کریں';

  @override
  String get scPickLand => 'زمین منتخب کریں';

  @override
  String get scNoAnimals =>
      'ابھی کوئی بکری نہیں۔ پہلے بکری فارم میں شامل کریں۔';

  @override
  String get scNoLand => 'ابھی کوئی زمین نہیں۔ پہلے زمین میں شامل کریں۔';

  @override
  String get scChooseRecord => 'منتخب کریں کہ کس ریکارڈ میں محفوظ کرنا ہے۔';

  @override
  String get scTextFound => 'ملنے والا متن (قابلِ ترمیم)';

  @override
  String get scReadingText => 'متن پڑھا جا رہا ہے…';

  @override
  String get scSave => 'محفوظ کریں';

  @override
  String scSaving(int current, int total) {
    return 'صفحہ $current از $total محفوظ ہو رہا ہے…';
  }

  @override
  String scSaved(int count, String folder) {
    return '$count صفحات $folder میں محفوظ ہو گئے۔';
  }

  @override
  String get scOpenFolder => 'فولڈر کھولیں';

  @override
  String get scDiscard => 'ختم کریں';

  @override
  String get scPermissionDenied =>
      'کیمرے کی اجازت نہیں ملی۔ فون کی ترتیبات میں چاولی سمارٹ فارمز کو کیمرے کی اجازت دیں، پھر دوبارہ کوشش کریں۔';

  @override
  String get scUnavailable => 'اس ڈیوائس پر سکین دستیاب نہیں۔';

  @override
  String scFailed(String reason) {
    return 'سکین ناکام: $reason';
  }

  @override
  String get scNoCodes => 'اس تصویر میں کوئی کیو آر کوڈ یا بارکوڈ نہیں ملا۔';

  @override
  String get scCodesFound => 'ملنے والے کوڈ';

  @override
  String get scOpenLink => 'لنک کھولیں';

  @override
  String get scCopy => 'کاپی';

  @override
  String get scCopied => 'کاپی ہو گیا';

  @override
  String get scEmptyHint =>
      'ابھی کچھ سکین نہیں ہوا۔ شروع کرنے کے لیے دستاویز سکین کریں دبائیں۔';

  @override
  String get waConnection => 'کنکشن';

  @override
  String get waTestConnection => 'کنکشن چیک کریں';

  @override
  String get waChecking => 'چیک ہو رہا ہے…';

  @override
  String get waStatusConnected => 'جڑا ہوا';

  @override
  String get waStatusDegraded => 'جزوی طور پر کام کر رہا ہے';

  @override
  String get waStatusDisconnected => 'جڑا ہوا نہیں';

  @override
  String waCheckedAt(String time) {
    return '$time پر چیک کیا';
  }

  @override
  String get waCheckConfig => 'واٹس ایپ بزنس کی تفصیلات';

  @override
  String get waCheckEnabled => 'آن ہے';

  @override
  String get waCheckGraph => 'واٹس ایپ سرور اور ایکسیس ٹوکن';

  @override
  String get waCheckWebhook => 'آنے والے پیغامات (ویب ہک)';

  @override
  String get waCheckReplies => 'بھیجے گئے جوابات';

  @override
  String get waCheckAi => 'ڈرافٹ کے لیے اے آئی';

  @override
  String get waCheckMyLink => 'آپ کا فون لنک';

  @override
  String get waCheckVoice => 'وائس نوٹ';

  @override
  String get waOwnerOnly => 'کنکشن صرف مالک یا ایڈمن چیک کر سکتا ہے۔';

  @override
  String get waOpenSettings => 'واٹس ایپ ترتیبات کھولیں';

  @override
  String get waControlTitle => 'آواز یا تحریر سے کنٹرول';

  @override
  String get waControlHint =>
      'سوال پوچھیں یا بتائیں کیا ہوا، بالکل جیسے واٹس ایپ پر۔ اسکرینیں بھی آواز سے کھلتی ہیں، جیسے \"بکری فارم کھولو\" یا \"سکین کریں\"۔';

  @override
  String get waCommandField => 'کمانڈ لکھیں یا بولیں';

  @override
  String get waSend => 'بھیجیں';

  @override
  String get waYouSaid => 'آپ نے کہا';

  @override
  String get waUnderstoodAs => 'سمجھا گیا';

  @override
  String get waIntentQuery => 'سوال';

  @override
  String get waIntentRecord => 'نیا ریکارڈ (ڈرافٹ)';

  @override
  String get waIntentBlocked => 'حفاظت کے لیے روکا گیا';

  @override
  String get waIntentHelp => 'مدد';

  @override
  String get waIntentLink => 'لنک';

  @override
  String get waIntentOpen => 'اسکرین کھولیں';

  @override
  String get waResultAnswered => 'جواب دے دیا';

  @override
  String get waResultDraft => 'ڈرافٹ منظوری کا منتظر';

  @override
  String get waResultBlocked => 'نہیں کیا گیا';

  @override
  String get waResultFailed => 'ناکام';

  @override
  String get waResultOpened => 'کھول دیا';

  @override
  String get waReviewDrafts => 'ڈرافٹ دیکھیں';

  @override
  String get waTry => 'آزمائیں:';
}

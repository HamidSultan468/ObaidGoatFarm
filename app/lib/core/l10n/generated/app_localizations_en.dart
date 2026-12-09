// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Chawli Smart Farms';

  @override
  String get appTagline => 'Grow · Manage · Earn More';

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginButton => 'Log in';

  @override
  String get loginEmailRequired => 'Email is required';

  @override
  String get loginEmailInvalid => 'Enter a valid email';

  @override
  String get loginPasswordRequired => 'Password is required';

  @override
  String get loginShowPassword => 'Show password';

  @override
  String get loginHidePassword => 'Hide password';

  @override
  String get mfaPrompt => 'Enter the 6-digit code from your authenticator app';

  @override
  String get mfaVerifyButton => 'Verify';

  @override
  String get mfaBackToLogin => 'Back to login';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navHouseholdAccounts => 'Household Accounts';

  @override
  String get navMyRecords => 'My Records';

  @override
  String get navGoatFarm => 'Goat Farm';

  @override
  String get navCrops => 'Agriculture';

  @override
  String get navLandRecords => 'Land Records';

  @override
  String get navInventory => 'Inventory';

  @override
  String get navMilkRecords => 'Milk Records';

  @override
  String get navContacts => 'Customers & Suppliers';

  @override
  String get navAccounts => 'Bank & Accounts';

  @override
  String get navInvoices => 'Invoices';

  @override
  String get navReports => 'Reports & Analytics';

  @override
  String get navSavedReports => 'Saved Reports';

  @override
  String get navAiAssistant => 'AI Assistant';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navCalculator => 'Calculator';

  @override
  String get navStaff => 'Staff';

  @override
  String get navSettings => 'Settings';

  @override
  String get navAdminConsole => 'Admin Console';

  @override
  String get navHelp => 'Help & Support';

  @override
  String get navAbout => 'About';

  @override
  String get searchHint => 'Search anything...';

  @override
  String searchNoResults(String query) {
    return 'No matches for “$query”';
  }

  @override
  String get searchNoResultsHint => 'Try a different word or spelling.';

  @override
  String get openMenu => 'Open menu';

  @override
  String get logOut => 'Log out';

  @override
  String get dashboardTitle => 'Dashboard';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAccountSection => 'Account';

  @override
  String get settingsSecuritySection => 'Multi-factor authentication';

  @override
  String get settingsSessionsSection => 'Active sessions';

  @override
  String get notBuiltYet => 'This module is not built yet.';

  @override
  String get createWorkspaceTitle => 'Create your workspace';

  @override
  String get createWorkspaceSubtitle =>
      'A workspace holds your accounts, farm, and land records. You can invite others to it later.';

  @override
  String get createWorkspaceNameLabel => 'Workspace name';

  @override
  String get createWorkspaceButton => 'Create workspace';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get confirm => 'Confirm';

  @override
  String get enable => 'Enable';

  @override
  String get disable => 'Disable';

  @override
  String get revoke => 'Revoke';

  @override
  String get refresh => 'Refresh';

  @override
  String get appSubtitle => 'Goat & Agriculture Manager';

  @override
  String get roleOwner => 'Owner';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleManager => 'Manager';

  @override
  String get roleAccountant => 'Accountant';

  @override
  String get roleStaff => 'Staff';

  @override
  String get roleViewer => 'Viewer';

  @override
  String get roleSuperAdmin => 'Super Admin';

  @override
  String get searchWorkspaceSuffix => 'workspace';

  @override
  String get renameWorkspace => 'Rename workspace';

  @override
  String get nameLabel => 'Name';

  @override
  String get couldNotRenameWorkspace => 'Could not rename the workspace.';

  @override
  String get switchWorkspace => 'Switch workspace';

  @override
  String get syncOffline =>
      'No connection right now. These will send automatically once you are back online.';

  @override
  String syncOfflinePending(int count) {
    return 'Offline · $count pending';
  }

  @override
  String syncNeedAttention(int count) {
    return '$count need attention';
  }

  @override
  String syncSyncing(int count) {
    return 'Syncing $count…';
  }

  @override
  String get syncPendingTitle => 'Pending sync';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncNoConnection =>
      'No connection right now. These will send automatically once you are back online.';

  @override
  String get syncNothingPending => 'Nothing pending — everything is synced.';

  @override
  String get syncRetryNow => 'Retry now';

  @override
  String get syncDiscard => 'Discard';

  @override
  String get testModeBanner =>
      'TEST MODE — login skipped. Never ship this build for real use.';

  @override
  String confidentialFooter(String name) {
    return '$name · CONFIDENTIAL · INTERNAL USE ONLY';
  }

  @override
  String get bottomHome => 'Home';

  @override
  String get bottomGoats => 'Goats';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get timeJustNow => 'just now';

  @override
  String timeMinutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count h ago';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count d ago';
  }

  @override
  String get viewAll => 'View All';

  @override
  String get open => 'Open';

  @override
  String get viewDetails => 'View Details';

  @override
  String get done => 'Done';

  @override
  String get close => 'Close';

  @override
  String get unknown => 'Unknown';

  @override
  String get kpiTotalGoats => 'Total Goats';

  @override
  String kpiHealthy(int count) {
    return 'Healthy: $count';
  }

  @override
  String kpiNeedsAttention(int count) {
    return 'Attention: $count';
  }

  @override
  String get kpiGrowing => 'Growing';

  @override
  String get kpiTotalIncome => 'Total Income';

  @override
  String get kpiTotalExpenses => 'Total Expenses';

  @override
  String footerRights(String name, int year) {
    return '$name © $year. All rights reserved.';
  }

  @override
  String get footerTagline => 'Secure • Reliable • Professional';

  @override
  String summaryHouseholdNet(String amount) {
    return '$amount net';
  }

  @override
  String get summaryLandManagement => 'Land Management';

  @override
  String summaryPlots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plots',
      one: '1 plot',
    );
    return '$_temp0';
  }

  @override
  String get summaryMilkRecord => 'Milk Record';

  @override
  String summaryLitersPerDay(String value) {
    return '$value L/Day';
  }

  @override
  String get summaryOpen => 'Open';

  @override
  String summaryGrowing(int count) {
    return '$count growing';
  }

  @override
  String get qaNewIncome => 'New Income';

  @override
  String get qaNewExpense => 'New Expense';

  @override
  String get qaAddGoat => 'Add Goat';

  @override
  String get qaAddCrop => 'Add Crop';

  @override
  String get qaScanDocument => 'Scan Document';

  @override
  String get qaInviteMember => 'Invite Member';

  @override
  String get qaBackupNow => 'Backup Now';

  @override
  String get backupCompleted => 'Backup completed.';

  @override
  String get couldNotBackUp => 'Could not back up right now.';

  @override
  String get couldNotLoadNotifications => 'Could not load notifications.';

  @override
  String get noUnreadNotifications => 'No unread notifications.';

  @override
  String get couldNotLoadMilkRecords => 'Could not load milk records.';

  @override
  String get noMilkRecords30d => 'No milk records yet in the last 30 days.';

  @override
  String litersValue(String value) {
    return '$value L';
  }

  @override
  String get milkAvgPerDay => 'Avg / day';

  @override
  String get milkTotal30d => 'Total (30d)';

  @override
  String get topExpensesTitle => 'Top Expenses';

  @override
  String get couldNotLoadExpenses => 'Could not load expenses.';

  @override
  String get noExpensesPeriod => 'No expenses recorded this period.';

  @override
  String get couldNotLoadFarmData => 'Could not load farm data.';

  @override
  String get gfStatTotal => 'Total';

  @override
  String get gfStatHealthy => 'Healthy';

  @override
  String get gfStatAttention => 'Attention';

  @override
  String get gfStatBirths => 'Births (Month)';

  @override
  String get gfNothingDue => 'Nothing due in the next 30 days.';

  @override
  String gfKiddingTask(String dam) {
    return 'Kidding · $dam';
  }

  @override
  String get wTitle => 'Weather Forecast';

  @override
  String get wSetFarmLocation => 'Set farm location';

  @override
  String get wCityCountry => 'City, country';

  @override
  String get wLocationHint => 'e.g. Lahore, Pakistan';

  @override
  String get wSetLocation => 'Set location';

  @override
  String get wCouldNotSet => 'Could not set that location.';

  @override
  String get wCouldNotLoad => 'Could not load the weather.';

  @override
  String get wNoLocation => 'No location set yet.';

  @override
  String wHumidity(String condition, int percent) {
    return '$condition · $percent% humidity';
  }

  @override
  String get wTaglineStorm => 'Severe weather — secure the herd and shelter';

  @override
  String get wTaglineRain => 'Rain expected — plan indoor work';

  @override
  String get wTaglineHot => 'Very hot — ensure shade and water for the herd';

  @override
  String get wTaglineGood => 'Good weather for farming';

  @override
  String get wxClear => 'Clear';

  @override
  String get wxMostlyClear => 'Mostly clear';

  @override
  String get wxPartlyCloudy => 'Partly cloudy';

  @override
  String get wxOvercast => 'Overcast';

  @override
  String get wxFog => 'Fog';

  @override
  String get wxLightDrizzle => 'Light drizzle';

  @override
  String get wxDrizzle => 'Drizzle';

  @override
  String get wxDenseDrizzle => 'Dense drizzle';

  @override
  String get wxLightRain => 'Light rain';

  @override
  String get wxRain => 'Rain';

  @override
  String get wxHeavyRain => 'Heavy rain';

  @override
  String get wxLightSnow => 'Light snow';

  @override
  String get wxSnow => 'Snow';

  @override
  String get wxHeavySnow => 'Heavy snow';

  @override
  String get wxRainShowers => 'Rain showers';

  @override
  String get wxViolentShowers => 'Violent showers';

  @override
  String get wxThunderstorm => 'Thunderstorm';

  @override
  String get wxThunderstormHail => 'Thunderstorm with hail';

  @override
  String get wxUnknown => 'Unknown';

  @override
  String get financialOverviewTitle => 'Financial Overview';

  @override
  String get periodThisMonth => 'This month';

  @override
  String get periodLast3Months => 'Last 3 months';

  @override
  String get periodThisYear => 'This year';

  @override
  String get couldNotLoadFinancialReport =>
      'Could not load the financial report.';

  @override
  String get noActivityPeriod => 'No activity in this period yet.';

  @override
  String get legendIncome => 'Income';

  @override
  String get legendExpenses => 'Expenses';

  @override
  String get legendProfit => 'Profit';

  @override
  String get tipsTitle => 'Tips';

  @override
  String get tipBiggestExpense => 'Biggest expense';

  @override
  String tipBiggestExpenseDetail(String name) {
    return '$name is your largest expense category this period.';
  }

  @override
  String get tipBiggestIncome => 'Biggest income source';

  @override
  String tipBiggestIncomeDetail(String name) {
    return '$name is your largest income source this period.';
  }

  @override
  String get tipExpensesUp => 'Expenses increased';

  @override
  String tipExpensesUpDetail(String percent) {
    return 'Expenses increased $percent% vs last month.';
  }

  @override
  String get tipExpensesDown => 'Expenses decreased';

  @override
  String tipExpensesDownDetail(String percent) {
    return 'Expenses decreased $percent% vs last month.';
  }

  @override
  String get tipIncomeUp => 'Income increased';

  @override
  String tipIncomeUpDetail(String percent) {
    return 'Income increased $percent% vs last month.';
  }

  @override
  String get tipIncomeDown => 'Income decreased';

  @override
  String tipIncomeDownDetail(String percent) {
    return 'Income decreased $percent% vs last month.';
  }

  @override
  String get couldNotLoadCrops => 'Could not load crops.';

  @override
  String get noCropsGrowing => 'No crops growing right now.';

  @override
  String agricultureGrowingCount(int count) {
    return '$count crop(s) growing';
  }

  @override
  String get unitSquareFoot => 'sq ft';

  @override
  String get unitSquareMeter => 'sq m';

  @override
  String get unitMarla => 'Marla';

  @override
  String get unitKanal => 'Kanal';

  @override
  String get unitAcre => 'Acre';

  @override
  String get unitHectare => 'Hectare';

  @override
  String get couldNotLoadInventory => 'Could not load inventory.';

  @override
  String get allStockHealthy => 'All stock levels are healthy.';

  @override
  String lowStockItemLow(String name) {
    return '$name low';
  }

  @override
  String lowStockSubtitle(String quantity, String unit, String threshold) {
    return '$quantity $unit left (threshold $threshold $unit)';
  }

  @override
  String get csNotificationsTitle => 'Customers & Suppliers Notifications';

  @override
  String get noContactActivity => 'No new customer/supplier activity.';

  @override
  String get staffNotificationsTitle => 'Staff Notifications';

  @override
  String get couldNotLoadTasks => 'Could not load tasks.';

  @override
  String get noOpenTasks => 'No open tasks.';

  @override
  String staffDueStatus(String date, String status) {
    return 'Due $date · $status';
  }

  @override
  String get taskStatusPending => 'Pending';

  @override
  String get taskStatusInProgress => 'In progress';

  @override
  String get taskStatusDone => 'Done';

  @override
  String get taskPriorityLow => 'Low';

  @override
  String get taskPriorityMedium => 'Medium';

  @override
  String get taskPriorityHigh => 'High';

  @override
  String get recentTransactionsTitle => 'Recent Transactions';

  @override
  String get couldNotLoadTransactions => 'Could not load transactions.';

  @override
  String get noTransactionsYet => 'No transactions recorded yet.';

  @override
  String get colDate => 'Date';

  @override
  String get colDescription => 'Description';

  @override
  String get colAmount => 'Amount';

  @override
  String get etManual => 'Manual';

  @override
  String get etIncome => 'Income';

  @override
  String get etExpense => 'Expense';

  @override
  String get etTransfer => 'Transfer';

  @override
  String get etInvoice => 'Invoice';

  @override
  String get etPaymentReceived => 'Payment received';

  @override
  String get etPaymentMade => 'Payment made';

  @override
  String get etOpeningBalance => 'Opening balance';

  @override
  String get etRecurring => 'Recurring';

  @override
  String get topBusinessesTitle =>
      'Top 3 Businesses — Latest International Updates';

  @override
  String get topBusinessesShortTitle => 'Top 3 Businesses';

  @override
  String get couldNotLoadTips => 'Could not load tips.';

  @override
  String get noTipsYet => 'No tips added yet.';

  @override
  String get readMore => 'Read More';

  @override
  String get catDairyFarm => 'Dairy Farm';

  @override
  String get layoutEditing => 'Editing layout — drag widgets to rearrange';

  @override
  String get layoutHideShow => 'Hide / Show';

  @override
  String get layoutReset => 'Reset Layout';

  @override
  String get layoutSetDefault => 'Set as Default';

  @override
  String get layoutSavedDefault => 'Saved as the default layout for everyone.';

  @override
  String get layoutHideShowTitle => 'Hide / Show Widgets';

  @override
  String get couldNotLoadLayout => 'Could not load your dashboard layout.';

  @override
  String get couldNotLoadWidgets => 'Could not load widgets.';

  @override
  String get layoutResize => 'Resize';

  @override
  String get layoutHide => 'Hide';

  @override
  String layoutOptions(String title) {
    return '$title options';
  }

  @override
  String get sizeSmall => 'Small';

  @override
  String get sizeMedium => 'Medium';

  @override
  String get sizeLarge => 'Large';

  @override
  String get sizeFullWidth => 'Full width';

  @override
  String get calcError => 'Error';

  @override
  String get gfRecordMating => 'Record mating';

  @override
  String get gfAddAnimal => 'Add animal';

  @override
  String get gfChooseSection => 'Choose a section';

  @override
  String get gfSectionHerd => 'Herd';

  @override
  String get gfSectionBreeding => 'Breeding';

  @override
  String get gfSectionVaccinations => 'Vaccinations';

  @override
  String get gfSectionTreatments => 'Treatments';

  @override
  String get gfSectionKidding => 'Kidding Records';

  @override
  String get gfSectionDeworming => 'Deworming';

  @override
  String get gfSectionVetVisits => 'Veterinary Visits';

  @override
  String get gfSectionMedications => 'Medications';

  @override
  String get gfSectionKids => 'Kids';

  @override
  String get gfSectionNotes => 'Important Notes';

  @override
  String get gfNoVaccinations => 'No vaccinations recorded yet.';

  @override
  String get gfNoTreatments => 'No treatments recorded yet.';

  @override
  String get gfNoDeworming => 'No deworming records yet.';

  @override
  String get gfNoVetVisits => 'No veterinary visits recorded yet.';

  @override
  String get gfNoMedications => 'No medications recorded yet.';

  @override
  String get gfCouldNotLoadRecords => 'Could not load records.';

  @override
  String get gfAddRecord => 'Add record';

  @override
  String gfVet(String name) {
    return 'Vet: $name';
  }

  @override
  String gfNextDue(String date, String due) {
    return 'Next due $date ($due)';
  }

  @override
  String gfKiddedSummary(String date, int alive, int born) {
    return 'Kidded $date · $alive alive of $born';
  }

  @override
  String get gfNoKiddings =>
      'No kiddings recorded yet. Record a mating from the header above, then record the kidding once it happens.';

  @override
  String get gfCouldNotLoadKidding => 'Could not load kidding records.';

  @override
  String get gfNoKids => 'No kids (under 6 months) on the farm right now.';

  @override
  String get gfCouldNotLoadHerd => 'Could not load the herd.';

  @override
  String get gfNoNotes =>
      'No important notes yet. Add one from an animal profile.';

  @override
  String get gfCouldNotLoadNotes => 'Could not load notes.';

  @override
  String get gfActiveAnimals => 'Active animals';

  @override
  String gfFemalesMales(int f, int m) {
    return '$f F · $m M';
  }

  @override
  String get gfNeedAttention => 'Need attention';

  @override
  String gfHealthyCount(int count) {
    return '$count healthy';
  }

  @override
  String get gfPregnant => 'Pregnant';

  @override
  String gfDueIn30(int count) {
    return '$count due in 30 days';
  }

  @override
  String get gfHealthTasks => 'Health tasks';

  @override
  String gfOverdueCount(int count) {
    return '$count overdue';
  }

  @override
  String get gfCouldNotLoadOverview => 'Could not load the farm overview.';

  @override
  String get gfSearchHint => 'Search tag, name, breed';

  @override
  String get gfFilterActive => 'Active';

  @override
  String get gfFilterSold => 'Sold';

  @override
  String get gfFilterDeceased => 'Deceased';

  @override
  String get gfFilterAll => 'All';

  @override
  String get gfNoAnimalsYet => 'No animals yet. Add your first animal.';

  @override
  String get gfNoAnimalsMatch => 'No animals match.';

  @override
  String get gfCouldNotLoadAnimals => 'Could not load animals.';

  @override
  String kgValue(String value) {
    return '$value kg';
  }

  @override
  String get gfNoMatings => 'No mating records yet.';

  @override
  String get gfCouldNotLoadBreeding => 'Could not load breeding records.';

  @override
  String gfBreedingTitle(String dam, String status) {
    return '$dam · $status';
  }

  @override
  String gfMatedSummary(String date, String sire, String date2, String due) {
    return 'Mated $date with $sire · due $date2$due';
  }

  @override
  String get gfUpdate => 'Update';

  @override
  String get gfConfirmPregnant => 'Confirm pregnant';

  @override
  String get gfNotPregnant => 'Not pregnant';

  @override
  String get gfRecordKidding => 'Record kidding';

  @override
  String get gfAborted => 'Aborted';

  @override
  String get gfCouldNotUpdateRecord => 'Could not update the record.';

  @override
  String get hrCheckup => 'Checkup';

  @override
  String get hrIllness => 'Illness';

  @override
  String get hrTreatment => 'Treatment';

  @override
  String get hrVaccination => 'Vaccination';

  @override
  String get hrDeworming => 'Deworming';

  @override
  String get hrMedication => 'Medication';

  @override
  String get hrInjury => 'Injury';

  @override
  String get hrOther => 'Other';

  @override
  String get sexMale => 'Male';

  @override
  String get sexFemale => 'Female';

  @override
  String get hsHealthy => 'Healthy';

  @override
  String get hsSick => 'Sick';

  @override
  String get hsUnderTreatment => 'Under treatment';

  @override
  String get hsQuarantined => 'Quarantined';

  @override
  String get asActive => 'Active';

  @override
  String get asSold => 'Sold';

  @override
  String get asDeceased => 'Deceased';

  @override
  String get bsMated => 'Mated';

  @override
  String get bsPregnant => 'Pregnant';

  @override
  String get bsNotPregnant => 'Not pregnant';

  @override
  String get bsKidded => 'Kidded';

  @override
  String get bsAborted => 'Aborted';

  @override
  String get dueToday => 'today';

  @override
  String get dueTomorrow => 'tomorrow';

  @override
  String get dueOverdue1 => '1 day overdue';

  @override
  String dueInDays(int count) {
    return 'in $count days';
  }

  @override
  String dueOverdueDays(int count) {
    return '$count days overdue';
  }

  @override
  String ageDays(int count) {
    return '${count}d';
  }

  @override
  String ageMonths(int count) {
    return '${count}m';
  }

  @override
  String ageYears(int count) {
    return '${count}y';
  }

  @override
  String ageYearsMonths(int years, int months) {
    return '${years}y ${months}m';
  }

  @override
  String get acctCash => 'Cash';

  @override
  String get acctBank => 'Bank Account';

  @override
  String get acctReceivable => 'Accounts Receivable';

  @override
  String get acctPayable => 'Accounts Payable';

  @override
  String get acctOwnersEquity => 'Owner\'s Equity';

  @override
  String get acctSalesIncome => 'Sales Income';

  @override
  String get acctGeneralExpense => 'General Expense';

  @override
  String get calcClear => 'C';

  @override
  String bellUnread(int count) {
    return '$count unread notifications';
  }

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get allCaughtUp => 'You are all caught up.';

  @override
  String ntHealthDueTitle(String type, String animal) {
    return '$type due: $animal';
  }

  @override
  String ntHealthDueBody(String description, String date) {
    return '$description — due $date.';
  }

  @override
  String ntHealthOverdueTitle(String type, String animal) {
    return '$type overdue: $animal';
  }

  @override
  String ntKiddingSoonTitle(String dam) {
    return 'Kidding expected soon: $dam';
  }

  @override
  String ntKiddingOverdueTitle(String dam) {
    return 'Kidding overdue: $dam';
  }

  @override
  String ntKiddingBody(String date) {
    return 'Expected kidding date $date.';
  }

  @override
  String ntLeaseSoonTitle(String parcel) {
    return 'Lease ending soon: $parcel';
  }

  @override
  String ntLeaseEndedTitle(String parcel) {
    return 'Lease ended: $parcel';
  }

  @override
  String ntLeaseBody(String date) {
    return 'Lease end date $date. Renew it or mark the land \"lease ended\".';
  }

  @override
  String ntTaskOverdueTitle(String task) {
    return 'Task overdue: $task';
  }

  @override
  String ntTaskOverdueBody(String assignee, String date) {
    return 'Assigned to $assignee, was due $date.';
  }

  @override
  String ntDeliveryLateTitle(String contact) {
    return 'Delivery late: $contact';
  }

  @override
  String ntDeliveryLateBody(String date) {
    return 'Expected $date.';
  }

  @override
  String get ntApprovalTitle => 'Transaction awaiting approval';

  @override
  String ntApprovalBody(String what) {
    return '$what needs an owner or admin to approve or reject it.';
  }

  @override
  String ntTaskAssignedTitle(String task) {
    return 'New task assigned: $task';
  }

  @override
  String ntTaskAssignedBody(String date, String priority) {
    return 'Due $date — $priority priority.';
  }

  @override
  String ntTaskDoneTitle(String assignee) {
    return 'Task done by $assignee';
  }

  @override
  String ntContactAddedCustomerTitle(String name) {
    return 'New customer added: $name';
  }

  @override
  String ntContactAddedCustomerBody(String name) {
    return 'Customer \"$name\" was added to the directory.';
  }

  @override
  String ntContactAddedSupplierTitle(String name) {
    return 'New supplier added: $name';
  }

  @override
  String ntContactAddedSupplierBody(String name) {
    return 'Supplier \"$name\" was added to the directory.';
  }

  @override
  String ntPaymentReceivedTitle(String name) {
    return 'Payment received from $name';
  }

  @override
  String ntPaymentReceivedBody(String amount) {
    return '$amount received.';
  }

  @override
  String get ntBackupRestoredTitle => 'Backup restored';

  @override
  String ntBackupRestoredBody(String workspace, String date) {
    return '\"$workspace\" was created from the backup of $date. Your original workspace was not changed.';
  }

  @override
  String get evAsset => 'Asset';

  @override
  String get evLiability => 'Liability';

  @override
  String get evEquity => 'Equity';

  @override
  String get evCash => 'Cash';

  @override
  String get evBank => 'Bank';

  @override
  String get evReceivable => 'Receivable';

  @override
  String get evPayable => 'Payable';

  @override
  String get evGeneral => 'General';

  @override
  String get evCustomer => 'Customer';

  @override
  String get evSupplier => 'Supplier';

  @override
  String get evBoth => 'Customer & supplier';

  @override
  String get evDelivered => 'Delivered';

  @override
  String get evPosted => 'Posted';

  @override
  String get evPendingApproval => 'Awaiting approval';

  @override
  String get evRejected => 'Rejected';

  @override
  String get evDraft => 'Draft';

  @override
  String get evIssued => 'Issued';

  @override
  String get evPaid => 'Paid';

  @override
  String get evDaily => 'Daily';

  @override
  String get evWeekly => 'Weekly';

  @override
  String get evMonthly => 'Monthly';

  @override
  String get evYearly => 'Yearly';

  @override
  String get evBornOnFarm => 'Born on farm';

  @override
  String get evPurchased => 'Purchased';

  @override
  String get evGifted => 'Gifted';

  @override
  String get evNatural => 'Natural';

  @override
  String get evArtificialInsemination => 'Artificial insemination';

  @override
  String get evSpeciesGoat => 'Goat';

  @override
  String get evOwned => 'Owned';

  @override
  String get evLeasedIn => 'Leased in';

  @override
  String get evLeasedOut => 'Leased out';

  @override
  String get evRentedOut => 'Rented out';

  @override
  String get evLeaseEnded => 'Lease ended';

  @override
  String get evAnimal => 'Animal';

  @override
  String get evLand => 'Land';

  @override
  String get evTransaction => 'Transaction';

  @override
  String get evContact => 'Contact';

  @override
  String get evHousehold => 'Household';

  @override
  String get evPlanted => 'Planted';

  @override
  String get evHarvested => 'Harvested';

  @override
  String get evFailed => 'Failed';

  @override
  String get evSent => 'Sent';

  @override
  String get evSkipped => 'Skipped';

  @override
  String get evPending => 'Pending';

  @override
  String get evScheduled => 'Scheduled';

  @override
  String get evRunning => 'Running';

  @override
  String get evCompleted => 'Completed';

  @override
  String get evAiText => 'From typed text';

  @override
  String get evAiReceipt => 'From a receipt photo';

  @override
  String get evWhatsapp => 'From WhatsApp';

  @override
  String get evAnimalHealth => 'Animal health';

  @override
  String get evAnimalWeight => 'Animal weight';

  @override
  String get evApproved => 'Approved';

  @override
  String get evInbound => 'Inbound';

  @override
  String get evOutbound => 'Outbound';

  @override
  String get evReceived => 'Received';

  @override
  String get evProcessed => 'Processed';

  @override
  String get evIgnored => 'Ignored';

  @override
  String get evUser => 'User';

  @override
  String get ncFarmHealth => 'Animal health reminders';

  @override
  String get ncFarmBreeding => 'Kidding reminders';

  @override
  String get ncLandLease => 'Lease reminders';

  @override
  String get ncApprovals => 'Transactions awaiting approval';

  @override
  String get ncDrafts => 'Drafts to review';

  @override
  String get ncBackup => 'Backup results';

  @override
  String get ncAnnouncement => 'Announcements';

  @override
  String get ncStaffTask => 'Staff task updates';

  @override
  String get ncContactActivity => 'Customer and supplier activity';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonUpdate => 'Update';

  @override
  String get commonClose => 'Close';

  @override
  String get commonOk => 'OK';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonFilter => 'Filter';

  @override
  String get commonExport => 'Export';

  @override
  String get commonPrint => 'Print';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonBack => 'Back';

  @override
  String get commonNext => 'Next';

  @override
  String get commonDone => 'Done';

  @override
  String get commonSend => 'Send';

  @override
  String get commonRemove => 'Remove';

  @override
  String get commonDownload => 'Download';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonNotSet => 'Not set';

  @override
  String get commonNone => 'None';

  @override
  String get commonAll => 'All';

  @override
  String get commonToday => 'Today';

  @override
  String get commonYesterday => 'Yesterday';

  @override
  String get commonThisWeek => 'This week';

  @override
  String get commonThisMonth => 'This month';

  @override
  String get commonThisYear => 'This year';

  @override
  String get commonNoData => 'No data found.';

  @override
  String get commonUnknown => 'Unknown';

  @override
  String get commonTotal => 'Total';

  @override
  String get commonNet => 'Net';

  @override
  String get commonStatus => 'Status';

  @override
  String get commonDate => 'Date';

  @override
  String get commonNotes => 'Notes';

  @override
  String get commonName => 'Name';

  @override
  String get commonAmount => 'Amount';

  @override
  String get commonActions => 'Actions';

  @override
  String get commonDetails => 'Details';

  @override
  String get commonDescription => 'Description';

  @override
  String get commonType => 'Type';

  @override
  String get commonTags => 'Tag';

  @override
  String get commonEmail => 'Email';

  @override
  String get commonPhone => 'Phone';

  @override
  String get commonAddress => 'Address';

  @override
  String get couldNotSave => 'Could not save. Please try again.';

  @override
  String get errNoConnection =>
      'Could not reach the server. Check your connection.';

  @override
  String get errBadRequest => 'Please check the values you entered.';

  @override
  String get errUnauthorized => 'Please log in again.';

  @override
  String get errForbidden => 'You do not have permission to do this.';

  @override
  String get errNotFound => 'This record was not found.';

  @override
  String get errConflict =>
      'This clashes with an existing record, for example the same tag or code is already in use.';

  @override
  String get errPrecondition =>
      'Someone else changed this record. Reload it and try again.';

  @override
  String get errTooMany =>
      'Too many attempts. Please wait a moment and try again.';

  @override
  String get errServer =>
      'Something went wrong on the server. Please try again.';

  @override
  String get errRejected => 'The server rejected this.';

  @override
  String get errOutboxRetry =>
      'Could not reach the server. Will retry automatically.';

  @override
  String get nsTitle => 'Notifications';

  @override
  String get nsTabInbox => 'Inbox';

  @override
  String get nsTabRules => 'Automatic rules';

  @override
  String get nsTabDelivery => 'Delivery log';

  @override
  String get nsSendButton => 'Send notification';

  @override
  String get nsUnread => 'Unread';

  @override
  String get nsMarkAllRead => 'Mark all read';

  @override
  String get nsCouldNotLoad => 'Could not load notifications.';

  @override
  String get nsNoUnread => 'No unread notifications.';

  @override
  String get nsNoneYet => 'No notifications yet.';

  @override
  String get nsRulesSaved => 'Rules saved.';

  @override
  String get nsCouldNotSaveRules => 'Could not save the rules.';

  @override
  String get nsNoNewReminders => 'No new reminders.';

  @override
  String nsSentReminders(int count) {
    return 'Sent $count new reminder(s).';
  }

  @override
  String get nsCouldNotRun => 'Could not run the rules.';

  @override
  String get nsCouldNotLoadRules => 'Could not load the rules.';

  @override
  String get nsRulesHelp =>
      'Reminders are checked every 10 minutes. Each person gets a reminder once; they choose email or in-app in Settings.';

  @override
  String get nsSaveRules => 'Save rules';

  @override
  String get nsCheckNow => 'Check now';

  @override
  String get nsCouldNotLoadLog => 'Could not load the delivery log.';

  @override
  String get nsNoEmails => 'No emails sent yet.';

  @override
  String nsEmailTo(String recipient) {
    return 'Email to $recipient';
  }

  @override
  String nsAttempts(String status, int attempts, String when) {
    return '$status · $attempts attempt(s) · $when';
  }

  @override
  String nsLastError(String error) {
    return 'Last error: $error';
  }

  @override
  String get nsSendTitle => 'Send notification';

  @override
  String get nsSendFallback => 'Could not send the notification.';

  @override
  String get nsEnterTitleMessage => 'Enter a title and a message.';

  @override
  String get nsChooseRole => 'Choose at least one role.';

  @override
  String nsSentTo(int count) {
    return 'Sent to $count member(s).';
  }

  @override
  String get nsFieldTitle => 'Title *';

  @override
  String get nsFieldMessage => 'Message *';

  @override
  String get nsImportance => 'Importance';

  @override
  String get nsImpNormal => 'Normal';

  @override
  String get nsImpImportant => 'Important';

  @override
  String get nsImpUrgent => 'Urgent';

  @override
  String get nsSendTo => 'Send to';

  @override
  String get adAddTitle => 'Add animal';

  @override
  String get adAddFallback => 'Could not add the animal.';

  @override
  String get adTagInvalid => 'Enter a tag number (letters, digits, - / .).';

  @override
  String get adTagField => 'Tag number *';

  @override
  String get adSexField => 'Sex *';

  @override
  String get adBreedField => 'Breed (e.g. Beetal, Teddy)';

  @override
  String get adDobField => 'Date of birth';

  @override
  String get adAcquiredBy => 'Acquired by';

  @override
  String get adAcquisitionDate => 'Acquisition date';

  @override
  String get adSire => 'Sire (father)';

  @override
  String get adDam => 'Dam (mother)';

  @override
  String get adColor => 'Color / markings';

  @override
  String get adOwner => 'Owner (if held for someone else)';

  @override
  String get adDiet => 'Dietary restrictions';

  @override
  String adEditTitle(String tag) {
    return 'Edit $tag';
  }

  @override
  String get adEditFallback => 'Could not save the profile.';

  @override
  String get adConflict =>
      'Someone else updated this animal just now. Reloaded the latest — please try again.';

  @override
  String get adTplCdt => 'CDT Vaccination';

  @override
  String get adTplCdtDesc => 'CDT (enterotoxemia/tetanus) vaccination';

  @override
  String get adTplCdtMed => 'CDT vaccine';

  @override
  String get adTplDeworm => 'Deworming';

  @override
  String get adTplDewormDesc => 'Routine deworming';

  @override
  String get adTplDewormMed => 'Dewormer';

  @override
  String get adTplCheckup => 'Routine Checkup';

  @override
  String get adTplCheckupDesc => 'Routine health checkup';

  @override
  String get adTplHoof => 'Hoof Trimming';

  @override
  String get adTplHoofDesc => 'Hoof trimming';

  @override
  String get adHealthTitle => 'Add health record';

  @override
  String get adHealthFallback => 'Could not save the health record.';

  @override
  String get adSelectAnimal => 'Select an animal.';

  @override
  String get adEnterDescription => 'Enter a description.';

  @override
  String get adNextDueBefore =>
      'Next due date cannot be before the record date.';

  @override
  String adHealthSummary(String type) {
    return 'Health record: $type';
  }

  @override
  String get adQueued =>
      'No connection — saved and will post automatically once you are back online.';

  @override
  String get adAnimalField => 'Animal *';

  @override
  String get adQuickTemplates => 'Quick templates';

  @override
  String get adDescriptionField => 'Description *';

  @override
  String get adMedicineField => 'Medicine / vaccine';

  @override
  String get adDosageField => 'Dosage';

  @override
  String get adVetField => 'Veterinarian';

  @override
  String get adNextDueField => 'Next due (follow-up / booster)';

  @override
  String get adWeightTitle => 'Record weight';

  @override
  String get adWeightFallback => 'Could not save the weight.';

  @override
  String get adWeightInvalid => 'Enter a weight in kg, e.g. 32.5';

  @override
  String adWeightSummary(String value) {
    return 'Weight: $value kg';
  }

  @override
  String get adWeightField => 'Weight (kg) *';

  @override
  String get adKg => 'kg';

  @override
  String adExitTitle(String tag) {
    return 'Mark $tag as sold or deceased';
  }

  @override
  String get adExitFallback => 'Could not update the animal.';

  @override
  String get adExitWarning =>
      'This cannot be undone. The animal\'s full history is kept. Record the sale money separately as income.';

  @override
  String get adReasonField => 'Reason / buyer (optional)';

  @override
  String get brRecordMating => 'Record mating';

  @override
  String get brMatingFallback => 'Could not save the mating record.';

  @override
  String get brChooseDam => 'Choose the doe (dam).';

  @override
  String get brNotBoth =>
      'Choose a buck from the farm or type an outside sire, not both.';

  @override
  String get brDamField => 'Doe (dam) *';

  @override
  String get brSireField => 'Buck (sire) from this farm';

  @override
  String get brOutsideSire => '…or outside sire / AI straw';

  @override
  String get brMethod => 'Method';

  @override
  String get brMatingDate => 'Mating date';

  @override
  String brExpectedKidding(String date) {
    return 'Expected kidding: $date (150 days)';
  }

  @override
  String get brMoreKids => 'More live kids listed than born.';

  @override
  String get brTagEveryKid => 'Give every kid a tag number.';

  @override
  String get brTagsDifferent => 'Kid tag numbers must be different.';

  @override
  String brRecordKidding(String dam) {
    return 'Record kidding · $dam';
  }

  @override
  String get brKiddingFallback => 'Could not record the kidding.';

  @override
  String get brKiddingDate => 'Kidding date';

  @override
  String get brTotalKids => 'Total kids born (incl. stillborn)';

  @override
  String get brLiveKids => 'Live kids to register';

  @override
  String brKidTag(int n) {
    return 'Kid $n tag *';
  }

  @override
  String get brAddKid => 'Add kid';

  @override
  String get brComplications => 'Complications (optional)';

  @override
  String get dtBackToHerd => 'Back to herd';

  @override
  String get dtCouldNotLoad => 'Could not load this animal.';

  @override
  String get dtHealthFailed => 'Could not update health status.';

  @override
  String get dtEditProfile => 'Edit profile';

  @override
  String get dtActions => 'Actions';

  @override
  String get dtMarkExit => 'Mark sold / deceased';

  @override
  String get dtChangeHealth => 'Change health status';

  @override
  String get dtProfile => 'Profile';

  @override
  String get dtTagNumber => 'Tag number';

  @override
  String get dtSpeciesBreed => 'Species / breed';

  @override
  String get dtBorn => 'Born';

  @override
  String get dtAcquired => 'Acquired';

  @override
  String get dtColor => 'Color';

  @override
  String get dtOwner => 'Owner';

  @override
  String get dtSire => 'Sire';

  @override
  String get dtDam => 'Dam';

  @override
  String get dtDiet => 'Diet';

  @override
  String get dtExit => 'Exit';

  @override
  String dtOffspring(int n) {
    return 'Offspring ($n)';
  }

  @override
  String get dtFinances => 'Finances';

  @override
  String get dtFinancesFailed => 'Could not load finances.';

  @override
  String get dtIncome => 'Income';

  @override
  String get dtExpenses => 'Expenses';

  @override
  String get dtFinanceNote =>
      'From income and expenses tagged with this animal in Bank & Accounts.';

  @override
  String get dtWeight => 'Weight';

  @override
  String get dtRecord => 'Record';

  @override
  String get dtWeightsFailed => 'Could not load weights.';

  @override
  String get dtNoWeights => 'No weights recorded.';

  @override
  String dtKgValue(String value) {
    return '$value kg';
  }

  @override
  String get dtHealthVet => 'Health & vet records';

  @override
  String get dtHealthFailedLoad => 'Could not load health records.';

  @override
  String get dtNoHealth => 'No health records yet.';

  @override
  String dtVet(String name) {
    return 'Vet: $name';
  }

  @override
  String dtNextDue(String date, String when) {
    return 'Next due $date ($when)';
  }

  @override
  String get lnTitle => 'Land Records';

  @override
  String get lnAdd => 'Add land';

  @override
  String lnAllLandSummary(String income, String expense, String net) {
    return 'All land: income $income · expenses $expense · net $net';
  }

  @override
  String get lnFilterActive => 'Active';

  @override
  String get lnFilterLeaseEnded => 'Lease ended';

  @override
  String get lnFilterSold => 'Sold';

  @override
  String get lnCouldNotLoad => 'Could not load land records.';

  @override
  String get lnEmpty => 'No land recorded yet. Add your first field or plot.';

  @override
  String get lnNoMatch => 'No land matches.';

  @override
  String lnNetValue(String value) {
    return 'Net $value';
  }

  @override
  String lnAreaAcre(int n) {
    return '$n acre';
  }

  @override
  String lnAreaKanal(int n) {
    return '$n kanal';
  }

  @override
  String lnAreaMarla(int n) {
    return '$n marla';
  }

  @override
  String lnAreaSqFt(String n) {
    return '$n sq ft';
  }

  @override
  String get lnNameRequired => 'Enter a name for this land.';

  @override
  String get lnAreaInvalid => 'Enter the area, e.g. 12 or 2.5';

  @override
  String get lnLeaseEndBefore => 'Lease end cannot be before lease start.';

  @override
  String get lnAddFallback => 'Could not add the land record.';

  @override
  String get lnNameField => 'Name *  (e.g. North field)';

  @override
  String get lnAreaField => 'Area *';

  @override
  String get lnUnitField => 'Unit';

  @override
  String get lnUnitHint =>
      '1 kanal = 20 marla · 1 acre = 8 kanal · 1 marla = 272.25 sq ft';

  @override
  String get lnLocationField => 'Location (village / tehsil / district)';

  @override
  String get lnSurveyField => 'Khasra / survey number';

  @override
  String get lnTenureField => 'Tenure';

  @override
  String get lnOwnerField => 'Owner name (as on record)';

  @override
  String get lnUseField => 'Land use (e.g. wheat, fodder, orchard)';

  @override
  String get lnLandlord => 'Landlord (contact)';

  @override
  String get lnTenant => 'Tenant (contact)';

  @override
  String get lnLeaseStart => 'Lease start';

  @override
  String get lnLeaseEnd => 'Lease end';

  @override
  String get lnLeaseTerms => 'Lease terms (rent, payment schedule)';

  @override
  String lnEditTitle(String name) {
    return 'Edit $name';
  }

  @override
  String get lnEditFallback => 'Could not save the land record.';

  @override
  String get lnConflict =>
      'Someone else updated this land record just now. Reloaded the latest — please try again.';

  @override
  String lnLandlordCurrent(String name) {
    return 'Landlord (currently: $name)';
  }

  @override
  String lnTenantCurrent(String name) {
    return 'Tenant (currently: $name)';
  }

  @override
  String get lnNoneName => 'none';

  @override
  String get lnLeaveUnchanged => 'Leave unchanged';

  @override
  String get lnStatusFailed => 'Could not update the status.';

  @override
  String get lnDetailFailed => 'Could not load this land record.';

  @override
  String get lnBackToLand => 'Back to land';

  @override
  String get lnChangeStatus => 'Change status';

  @override
  String lnMarkStatus(String status) {
    return 'Mark as $status';
  }

  @override
  String get lnDetails => 'Details';

  @override
  String get lnLocation => 'Location';

  @override
  String get lnSurveyShort => 'Khasra / survey no.';

  @override
  String get lnOwner => 'Owner';

  @override
  String get lnLandUse => 'Land use';

  @override
  String get lnAcquired => 'Acquired';

  @override
  String get lnLeasePeriod => 'Lease period';

  @override
  String get lnLeaseTermsShort => 'Lease terms';

  @override
  String get lnLocationOnMap => 'Location on map';

  @override
  String get lnNoPin => 'No location pin set yet.';

  @override
  String get lnChangeLocation => 'Change location';

  @override
  String get lnSetLocation => 'Set location';

  @override
  String get lnArea => 'Area';

  @override
  String get lnAsRecorded => 'As recorded';

  @override
  String get lnBreakdown => 'Breakdown';

  @override
  String get lnMarlaNote => 'Marla = 272.25 sq ft (revenue standard).';

  @override
  String get lnFinances => 'Finances';

  @override
  String get lnFinancesNote =>
      'Crop sales, rent, labor, irrigation, fertilizer: record them in Bank & Accounts and choose this land.';

  @override
  String lnSetLocationTitle(String name) {
    return 'Set location — $name';
  }

  @override
  String get lnTapMapOrType =>
      'Tap the map to drop a pin, or type a latitude/longitude below';

  @override
  String get lnTapMapShort =>
      'Tap the map to drop a pin, or type coordinates below.';

  @override
  String get lnLatitude => 'Latitude';

  @override
  String get lnLongitude => 'Longitude';

  @override
  String get lnUseCoords => 'Use these coordinates';

  @override
  String get dtLandlordShort => 'Landlord';

  @override
  String get dtTenantShort => 'Tenant';

  @override
  String get crTitle => 'Agriculture';

  @override
  String get crAdd => 'Add crop';

  @override
  String get crSubtitle =>
      'Agriculture — planting through harvest, tied to your land parcels.';

  @override
  String get crLoadFailed => 'Could not load crops.';

  @override
  String get crEmpty => 'No crops yet.';

  @override
  String crHarvestTitle(String name) {
    return 'Mark harvested — $name';
  }

  @override
  String get crYieldQty => 'Yield quantity';

  @override
  String get crYieldUnit => 'Yield unit';

  @override
  String get crUpdateFailed => 'Could not update this crop.';

  @override
  String get crDeleteFailed => 'Could not delete this crop.';

  @override
  String crYield(String qty, String unit) {
    return 'Yield: $qty $unit';
  }

  @override
  String get crMarkHarvested => 'Mark harvested';

  @override
  String get crNeedName => 'Enter a crop name';

  @override
  String get crNeedArea => 'Enter the planted area';

  @override
  String get crNameField => 'Crop name (e.g. Wheat)';

  @override
  String get crAreaField => 'Area';

  @override
  String get crParcelField => 'Land parcel (optional)';

  @override
  String get ivTitle => 'Inventory';

  @override
  String get ivAddItem => 'Add item';

  @override
  String get ivSubtitle =>
      'Feed, medicine, and supply stock — restock below the threshold to clear a Low Stock alert.';

  @override
  String get ivAllCategories => 'All categories';

  @override
  String get ivLoadFailed => 'Could not load inventory.';

  @override
  String get ivEmpty => 'No inventory items yet.';

  @override
  String ivUpdateTitle(String name) {
    return 'Update quantity — $name';
  }

  @override
  String ivQuantityUnit(String unit) {
    return 'Quantity ($unit)';
  }

  @override
  String get ivUpdateFailed => 'Could not update the quantity.';

  @override
  String get ivDeleteFailed => 'Could not delete this item.';

  @override
  String ivRowSubtitle(
    String category,
    String qty,
    String unit,
    String threshold,
  ) {
    return '$category · $qty $unit (threshold $threshold $unit)';
  }

  @override
  String get ivAddTitle => 'Add inventory item';

  @override
  String get ivNeedName => 'Enter a name';

  @override
  String get ivNeedCategory => 'Enter a category';

  @override
  String get ivNeedQuantity => 'Enter a quantity';

  @override
  String get ivNeedUnit => 'Enter a unit';

  @override
  String get ivCategoryField => 'Category';

  @override
  String get ivPresetFeed => 'Feed';

  @override
  String get ivPresetMedicine => 'Medicine';

  @override
  String get ivPresetSupplies => 'Supplies';

  @override
  String get ivPresetEquipment => 'Equipment';

  @override
  String get ivQuantityField => 'Quantity';

  @override
  String get ivUnitField => 'Unit (e.g. kg, bags)';

  @override
  String get ivThresholdField => 'Low stock threshold';

  @override
  String get mkTitle => 'Milk Records';

  @override
  String get mkAdd => 'Add record';

  @override
  String get mkSubtitle => 'Per-animal dairy log — date, quantity in liters.';

  @override
  String get mkTotal30 => 'Total (30d)';

  @override
  String get mkAvgDay => 'Average / day';

  @override
  String get mkRecords => 'Records';

  @override
  String mkLiters(String v) {
    return '$v L';
  }

  @override
  String get mkAllAnimals => 'All animals';

  @override
  String get mkLoadFailed => 'Could not load milk records.';

  @override
  String get mkEmpty => 'No milk records yet.';

  @override
  String get mkDeleteFailed => 'Could not delete this record.';

  @override
  String mkRowTitle(String qty, String animal) {
    return '$qty L — $animal';
  }

  @override
  String get mkAddTitle => 'Add milk record';

  @override
  String get mkNeedAnimal => 'Select an animal';

  @override
  String get mkNeedQty => 'Enter the quantity in liters';

  @override
  String get mkHerdFailed => 'Could not load the herd.';

  @override
  String get mkAnimalField => 'Animal';

  @override
  String get mkQtyField => 'Quantity (liters)';

  @override
  String get mkNotesOptional => 'Notes (optional)';

  @override
  String get acTitle => 'Bank & Accounts';

  @override
  String get acAddAccount => 'Add account';

  @override
  String get acTabAccounts => 'Accounts';

  @override
  String get acTabBudgets => 'Budgets';

  @override
  String get acTabRecurring => 'Recurring';

  @override
  String get acLoadFailed => 'Could not load accounts.';

  @override
  String get acRecordTx => 'Record a transaction';

  @override
  String get acRecordIncome => 'Record income';

  @override
  String get acRecordExpense => 'Record expense';

  @override
  String get acTransfer => 'Transfer between accounts';

  @override
  String get acNoAccounts => 'No accounts yet.';

  @override
  String get acSystemAccount => 'System account';

  @override
  String get acCreateFailed => 'Could not create the account.';

  @override
  String get acCodeField => 'Code (e.g. 1050)';

  @override
  String get acTypeField => 'Type';

  @override
  String get acCreate => 'Create';

  @override
  String get acStatement => 'Statement';

  @override
  String get acReconFailed => 'Could not update reconciliation.';

  @override
  String get acStatementFailed => 'Could not load statement.';

  @override
  String get acNoActivity => 'No activity on this account yet.';

  @override
  String acReconciledOf(int done, int total) {
    return '$done of $total reconciled';
  }

  @override
  String acBalance(String value) {
    return 'Bal: $value';
  }

  @override
  String get acAddBudget => 'Add budget';

  @override
  String get acBudgetsFailed => 'Could not load budgets.';

  @override
  String get acNoBudgets =>
      'No budgets yet. Set a spending/income limit per account and period.';

  @override
  String acBudgeted(String amount) {
    return '$amount budgeted';
  }

  @override
  String get acProgressFailed => 'Could not load progress.';

  @override
  String acSpentSoFar(String amount) {
    return '$amount spent so far';
  }

  @override
  String acSpentPct(String amount, String pct, String remaining) {
    return '$amount spent ($pct%) · $remaining remaining';
  }

  @override
  String get acAllRequired => 'All fields are required.';

  @override
  String get acPeriodOrder => 'The period end must be on or after the start.';

  @override
  String get acBudgetCreateFailed => 'Could not create the budget.';

  @override
  String get acAccountField => 'Account';

  @override
  String get acBudgetAmount => 'Budgeted amount';

  @override
  String get acPeriodStart => 'Period start';

  @override
  String get acPeriodEnd => 'Period end';

  @override
  String get acFillRequired => 'Fill in all required fields.';

  @override
  String get acSummaryIncome => 'Income';

  @override
  String get acSummaryExpense => 'Expense';

  @override
  String get acSummaryTransfer => 'Transfer';

  @override
  String get acPost => 'Post';

  @override
  String get acReceivedInto => 'Received into';

  @override
  String get acPaidFrom => 'Paid from';

  @override
  String get acTransferFrom => 'Transfer from';

  @override
  String get acTransferTo => 'Transfer to';

  @override
  String get acCategory => 'Category';

  @override
  String get acMemoOptional => 'Memo (optional)';

  @override
  String get acAnimalOptional => 'Animal (optional)';

  @override
  String get acLandOptional => 'Land (optional)';

  @override
  String get acAddTemplate => 'Add template';

  @override
  String get acTemplatesFailed => 'Could not load recurring templates.';

  @override
  String get acNoTemplates =>
      'No recurring templates yet — e.g. monthly rent, a recurring salary.';

  @override
  String acPostedAmount(String amount) {
    return 'Posted $amount.';
  }

  @override
  String get acRunFailed => 'Could not run this template.';

  @override
  String get acUpdateTemplateFailed => 'Could not update this template.';

  @override
  String acFreqNext(String freq, String date) {
    return '$freq · next run $date';
  }

  @override
  String get acRunNow => 'Run now';

  @override
  String get acTwoDifferent => 'The two accounts must be different.';

  @override
  String get acTemplateCreateFailed => 'Could not create the template.';

  @override
  String get acAddTemplateTitle => 'Add recurring template';

  @override
  String get acTemplateName => 'Name (e.g. \"Monthly rent\")';

  @override
  String get acFromAccount => 'From account';

  @override
  String get acToAccount => 'To account';

  @override
  String get acFrequency => 'Frequency';

  @override
  String get acNextRunDate => 'Next run date';

  @override
  String get inTitle => 'Invoices';

  @override
  String get inNew => 'New invoice';

  @override
  String get inSubtitle =>
      'Itemized invoices, linked to the same real ledger as the rest of Finance.';

  @override
  String get inLoadFailed => 'Could not load invoices.';

  @override
  String get inEmpty => 'No invoices yet.';

  @override
  String get inPdfFailed => 'Could not download the PDF.';

  @override
  String get inPickIncome => 'Issue invoice — pick the income account';

  @override
  String get inIssueFailed => 'Could not issue this invoice.';

  @override
  String get inPickCash => 'Mark paid — which account received it?';

  @override
  String get inPaidFailed => 'Could not mark this invoice paid.';

  @override
  String get inDeleteFailed => 'Could not delete this invoice.';

  @override
  String inRowTitle(String number, String total) {
    return '$number — $total';
  }

  @override
  String get inNoCustomer => 'No customer';

  @override
  String get inDownloadPdf => 'Download PDF';

  @override
  String get inIssue => 'Issue';

  @override
  String get inDeleteDraft => 'Delete draft';

  @override
  String get inMarkPaid => 'Mark paid';

  @override
  String get inCreateIssue => 'Create & issue';

  @override
  String get inSaveDraft => 'Save as draft';

  @override
  String get inFillRows =>
      'Fill in every item row (description, quantity, unit price)';

  @override
  String get inPickIncomeNow => 'Pick an income account to issue now';

  @override
  String get inCustomerOptional => 'Customer (optional)';

  @override
  String get inIssueDate => 'Issue date';

  @override
  String get inDueDate => 'Due date (optional)';

  @override
  String get inItems => 'Items';

  @override
  String get inQty => 'Qty';

  @override
  String get inPrice => 'Price';

  @override
  String get inAddItem => 'Add item';

  @override
  String get inIssueNow => 'Issue now (posts to the ledger immediately)';

  @override
  String get inIssueNowOff => 'Off = saved as a draft you can issue later';

  @override
  String get inIncomeAccount => 'Income account';

  @override
  String get ctTitle => 'Customers & Suppliers';

  @override
  String get ctAdd => 'Add contact';

  @override
  String get ctLoadFailed => 'Could not load contacts.';

  @override
  String get ctEmpty => 'No customers or suppliers yet.';

  @override
  String get ctDetailFailed => 'Could not load this contact.';

  @override
  String get ctNotFound => 'Contact not found.';

  @override
  String get ctBackToList => 'Back to Customers & Suppliers';

  @override
  String get ctActive => 'Active';

  @override
  String get ctInactive => 'Inactive';

  @override
  String get ctDeliveryTracking => 'Delivery tracking';

  @override
  String get ctDeliveriesFailed => 'Could not load deliveries.';

  @override
  String get ctNoDeliveries => 'No deliveries tracked yet.';

  @override
  String ctDeliveryTitle(String order, String expected) {
    return 'Ordered $order · Expected $expected';
  }

  @override
  String get ctLate => 'Late';

  @override
  String get ctDeliveryUpdateFailed => 'Could not update the delivery.';

  @override
  String get ctMarkDelivered => 'Mark delivered';

  @override
  String get ctAddDelivery => 'Add delivery';

  @override
  String get ctOrderDate => 'Order date';

  @override
  String get ctExpectedDate => 'Expected delivery date';

  @override
  String get ctAddFailed => 'Could not add the contact.';

  @override
  String get ctEmailOptional => 'Email (optional)';

  @override
  String get ctPhoneOptional => 'Phone (optional)';

  @override
  String get rpSummary => 'Summary';

  @override
  String get rpMonthlyTrend => 'Monthly trend';

  @override
  String get rpIncomeByCategory => 'Income by category';

  @override
  String get rpExpensesByCategory => 'Expenses by category';

  @override
  String get rpAssets => 'Assets';

  @override
  String get rpLiabilities => 'Liabilities';

  @override
  String get rpEquity => 'Equity';

  @override
  String get rpCheck => 'Check';

  @override
  String get rpTrialBalance => 'Trial balance';

  @override
  String get rpHerdMovement => 'Herd movement';

  @override
  String get rpKidding => 'Kidding';

  @override
  String get rpHealthEvents => 'Health events';

  @override
  String get rpProfitByAnimal => 'Profit by animal';

  @override
  String get rpWeightGainFirstAndLastWeighingInThePerio =>
      'Weight gain (first and last weighing in the period)';

  @override
  String get rpByParcel => 'By parcel';

  @override
  String get rpByCategory => 'By category';

  @override
  String get rpActivity => 'Activity';

  @override
  String get rpRecordedActionsByMember => 'Recorded actions by member';

  @override
  String get rpReport => 'Report';

  @override
  String get rpMetric => 'Metric';

  @override
  String get rpAmount => 'Amount';

  @override
  String get rpMonth => 'Month';

  @override
  String get rpIncome => 'Income';

  @override
  String get rpExpenses => 'Expenses';

  @override
  String get rpNet => 'Net';

  @override
  String get rpCode => 'Code';

  @override
  String get rpAccount => 'Account';

  @override
  String get rpBalance => 'Balance';

  @override
  String get rpLine => 'Line';

  @override
  String get rpType => 'Type';

  @override
  String get rpDebit => 'Debit';

  @override
  String get rpCredit => 'Credit';

  @override
  String get rpValue => 'Value';

  @override
  String get rpRecords => 'Records';

  @override
  String get rpTag => 'Tag';

  @override
  String get rpName => 'Name';

  @override
  String get rpStatus => 'Status';

  @override
  String get rpBreed => 'Breed';

  @override
  String get rpSex => 'Sex';

  @override
  String get rpFirst => 'First';

  @override
  String get rpKg => 'kg';

  @override
  String get rpLast => 'Last';

  @override
  String get rpGainKg => 'Gain kg';

  @override
  String get rpDays => 'Days';

  @override
  String get rpGDay => 'g/day';

  @override
  String get rpLand => 'Land';

  @override
  String get rpTenure => 'Tenure';

  @override
  String get rpKanal => 'Kanal';

  @override
  String get rpCategory => 'Category';

  @override
  String get rpWhenUTC => 'When (UTC)';

  @override
  String get rpUser => 'User';

  @override
  String get rpAction => 'Action';

  @override
  String get rpArea => 'Area';

  @override
  String get rpRecord => 'Record';

  @override
  String get rpIP => 'IP';

  @override
  String get rpCount => 'Count';

  @override
  String get rpMember => 'Member';

  @override
  String get rpActions => 'Actions';

  @override
  String get rpTotalIncome => 'Total income';

  @override
  String get rpTotalExpenses => 'Total expenses';

  @override
  String get rpNetProfit => 'Net profit';

  @override
  String get rpCashAndBankMoneyIn => 'Cash and bank: money in';

  @override
  String get rpCashAndBankMoneyOut => 'Cash and bank: money out';

  @override
  String get rpCashAndBankNetChange => 'Cash and bank: net change';

  @override
  String get rpTotalAssets => 'Total assets';

  @override
  String get rpTotalLiabilities => 'Total liabilities';

  @override
  String get rpTotalEquity => 'Total equity';

  @override
  String get rpCurrentEarningsIncomeExpensesNotYetClose =>
      'Current earnings (income - expenses, not yet closed)';

  @override
  String get rpDifferenceMustBe000 => 'Difference (must be 0.00)';

  @override
  String get rpAnimalsOnTheFarmNow => 'Animals on the farm now';

  @override
  String get rpBornOnTheFarmPeriod => 'Born on the farm (period)';

  @override
  String get rpPurchasedPeriod => 'Purchased (period)';

  @override
  String get rpSoldPeriod => 'Sold (period)';

  @override
  String get rpDiedPeriod => 'Died (period)';

  @override
  String get rpMortalityDeathsHerdNowAnimalsThatLeftInT =>
      'Mortality % (deaths / herd now + animals that left in the period)';

  @override
  String get rpKiddingsRecorded => 'Kiddings recorded';

  @override
  String get rpKidsBornInclStillborn => 'Kids born (incl. stillborn)';

  @override
  String get rpKidsAliveAtBirth => 'Kids alive at birth';

  @override
  String get rpKidSurvival => 'Kid survival';

  @override
  String get rpAverageLitterSize => 'Average litter size';

  @override
  String get rpTotal => 'Total';

  @override
  String get rpLedger => 'Ledger';

  @override
  String get rpDrafts => 'Drafts';

  @override
  String get rpBackups => 'Backups';

  @override
  String get rpNotifications => 'Notifications';

  @override
  String get rpDocuments => 'Documents';

  @override
  String get rpAI => 'AI';

  @override
  String get rpWhatsApp => 'WhatsApp';

  @override
  String get rpEntriesPosted => 'Entries posted';

  @override
  String get rpReversals => 'Reversals';

  @override
  String get rpRejectedEntries => 'Rejected entries';

  @override
  String get rpAwaitingApprovalNow => 'Awaiting approval now';

  @override
  String get rpCreatedAndStillPending => 'Created and still pending';

  @override
  String get rpApproved => 'Approved';

  @override
  String get rpRejected => 'Rejected';

  @override
  String get rpCompleted => 'Completed';

  @override
  String get rpFailed => 'Failed';

  @override
  String get rpCreated => 'Created';

  @override
  String get rpEmailsSent => 'Emails sent';

  @override
  String get rpEmailsFailed => 'Emails failed';

  @override
  String get rpUploaded => 'Uploaded';

  @override
  String get rpRequestsSucceeded => 'Requests succeeded';

  @override
  String get rpRequestsFailed => 'Requests failed';

  @override
  String get rpMessagesProcessed => 'Messages processed';

  @override
  String get rpMessagesIgnoredFailed => 'Messages ignored / failed';

  @override
  String get rpScreenTitle => 'Reports & Analytics';

  @override
  String get rpListFailed => 'Could not load the report list.';

  @override
  String get rpNoneAvailable => 'No reports are available for your role yet.';

  @override
  String get rpExportFailed => 'Could not export the report.';

  @override
  String get rpReportField => 'Report';

  @override
  String get rpAsOf => 'As of';

  @override
  String get rpFrom => 'From';

  @override
  String get rpTo => 'To';

  @override
  String get rpFormatExcel => 'Excel';

  @override
  String get rpSaveThis => 'Save this report';

  @override
  String get rpLoadFailed => 'Could not load this report.';

  @override
  String get rpNoDataPeriod => 'No data for this period.';

  @override
  String get rpSaved => 'Report saved.';

  @override
  String get rpSaveFailed => 'Could not save this report.';

  @override
  String rpPeriodAsOf(String date) {
    return 'As of $date';
  }

  @override
  String rpAuditTitle(String action) {
    return 'Actions matching \"$action\"';
  }

  @override
  String rpAuditLatest(String title) {
    return '$title (latest 2000)';
  }

  @override
  String get rnFinancialSummary => 'Financial Summary';

  @override
  String get rnBalanceSheet => 'Balance Sheet';

  @override
  String get rnTrialBalance => 'Trial Balance';

  @override
  String get rnLandIncomeExpenses => 'Land Income & Expenses';

  @override
  String get rnFarmPerformance => 'Farm Performance';

  @override
  String get rnAnimalGrowth => 'Animal Growth';

  @override
  String get rnAuditLog => 'Audit Log';

  @override
  String get rnOperations => 'Operations';

  @override
  String get srTitle => 'Saved Reports';

  @override
  String get srSubtitle =>
      'Save a report from the Reports screen — reopening one re-runs it with today\'s real figures.';

  @override
  String get srLoadFailed => 'Could not load saved reports.';

  @override
  String get srEmpty =>
      'No saved reports yet — open Reports & Analytics, set up a report, then tap \"Save this report\".';

  @override
  String srSubtitleRow(String report, String date) {
    return '$report · Saved $date';
  }

  @override
  String get srOpen => 'Open';

  @override
  String get srDeleteFailed => 'Could not delete this saved report.';

  @override
  String get hhTitle => 'Household Accounts';

  @override
  String get hhSubtitle =>
      'Family money — separate from the farm\'s own books.';

  @override
  String get hhExpense => 'Expense';

  @override
  String get hhIncome => 'Income';

  @override
  String get hhSummaryFailed => 'Could not load the summary.';

  @override
  String hhIncomeDays(int days) {
    return 'Income (${days}d)';
  }

  @override
  String hhExpensesDays(int days) {
    return 'Expenses (${days}d)';
  }

  @override
  String get hhRecent => 'Recent entries';

  @override
  String get hhEntriesFailed => 'Could not load entries.';

  @override
  String get hhEmpty =>
      'No household entries yet — record income or an expense above.';

  @override
  String get hhReverseTitle => 'Reverse this entry?';

  @override
  String get hhReverseBody =>
      'Posted entries are never edited or deleted — this records an equal, opposite entry to cancel it out.';

  @override
  String get hhReverse => 'Reverse';

  @override
  String get hhReverseFailed => 'Could not reverse this entry.';

  @override
  String get hhReversed => 'Reversed';

  @override
  String get hhRecordIncome => 'Record household income';

  @override
  String get hhRecordExpense => 'Record household expense';

  @override
  String get hhPickCash => 'Select a cash/bank account';

  @override
  String get hhPickIncomeCat => 'Select an income category';

  @override
  String get hhPickExpenseCat => 'Select an expense category';

  @override
  String get hhEnterAmount => 'Enter the amount';

  @override
  String get hhAccountsFailed => 'Could not load household accounts.';

  @override
  String get hhCashBank => 'Cash / Bank account';

  @override
  String get hhIncomeCat => 'Income category';

  @override
  String get hhExpenseCat => 'Expense category';

  @override
  String get stTitle => 'Staff';

  @override
  String get stTabMembers => 'Members';

  @override
  String get stTabTasks => 'Tasks';

  @override
  String stMembersHelp(String name) {
    return 'Everyone with access to \"$name\", and the role each one holds.';
  }

  @override
  String get stInvite => 'Invite member';

  @override
  String get stLoadFailed => 'Could not load staff.';

  @override
  String get stFilterOverdue => 'Overdue';

  @override
  String get stSearchHint => 'Search by staff name or task title';

  @override
  String get stAssignTask => 'Assign task';

  @override
  String get stTasksFailed => 'Could not load tasks.';

  @override
  String get stNoTasks => 'No tasks match.';

  @override
  String stDueLine(String name, String date) {
    return '$name · Due $date';
  }

  @override
  String get stRoleChangeFailed => 'Could not change this member\'s role.';

  @override
  String get stRemoveTitle => 'Remove this member?';

  @override
  String stRemoveBody(String name) {
    return '$name will lose access to this workspace. Their past activity stays on record.';
  }

  @override
  String get stRemoveFailed => 'Could not remove this member.';

  @override
  String stJoined(String date) {
    return 'Joined $date';
  }

  @override
  String stLastActive(String date) {
    return 'Last active $date';
  }

  @override
  String get stChangeRole => 'Change role';

  @override
  String get stRemoveFromWs => 'Remove from workspace';

  @override
  String get stInviteTitle => 'Invite a member';

  @override
  String get stRoleField => 'Role';

  @override
  String get stInviteFailed => 'Could not send the invite.';

  @override
  String get stInviteSend => 'Invite';

  @override
  String get stEditTask => 'Edit task';

  @override
  String get stAssignATask => 'Assign a task';

  @override
  String get stAssign => 'Assign';

  @override
  String get stNeedTitle => 'Enter a task title';

  @override
  String get stNeedAssignee => 'Choose who this is assigned to';

  @override
  String get stTaskTitle => 'Task title';

  @override
  String get stAssignTo => 'Assign to';

  @override
  String get stPriority => 'Priority';

  @override
  String get stModule => 'Related module';

  @override
  String get stDueDate => 'Due date';

  @override
  String get stDueTime => 'Due time';

  @override
  String get stUpdateFailed => 'Could not update the task.';

  @override
  String get stDeleteTitle => 'Delete this task?';

  @override
  String get stDeleteFailed => 'Could not delete the task.';

  @override
  String get stAssignedTo => 'Assigned to';

  @override
  String get stAssignedBy => 'Assigned by';

  @override
  String get stModuleShort => 'Module';

  @override
  String get stDue => 'Due';

  @override
  String stMarkStatus(String status) {
    return 'Mark $status';
  }

  @override
  String get dcTitle => 'My Records';

  @override
  String get dcVoiceNote => 'Voice note';

  @override
  String get dcScanDocument => 'Scan document';

  @override
  String get dcUploadDocument => 'Upload document';

  @override
  String get dcSubtitle =>
      'Photos and documents from every module, encrypted at rest. Attach files to an animal or land record from its page.';

  @override
  String get dcSearchHint => 'Search title or file name';

  @override
  String get dcAllModules => 'All modules';

  @override
  String get dcModuleGeneral => 'General';

  @override
  String get dcModuleTransactions => 'Transactions';

  @override
  String get dcModuleContacts => 'Contacts';

  @override
  String get dcLoadFailed => 'Could not load documents.';

  @override
  String get dcNoDocuments => 'No documents found.';

  @override
  String get dcTooBig => 'Files may be at most 10 MB.';

  @override
  String dcUploaded(String name) {
    return 'Uploaded $name';
  }

  @override
  String get dcUploadFailed => 'Could not upload the file.';

  @override
  String get dcOpenFailed => 'Could not open the document.';

  @override
  String get dcDeleteTitle => 'Delete document?';

  @override
  String dcDeleteBody(String title) {
    return '\"$title\" will be permanently deleted.';
  }

  @override
  String get dcDeleteFailed => 'Could not delete the document.';

  @override
  String dcTextIn(String title) {
    return 'Text in \"$title\"';
  }

  @override
  String get dcTextExtracted => 'text extracted';

  @override
  String get dcActions => 'Document actions';

  @override
  String get dcView => 'View';

  @override
  String get dcViewText => 'View extracted text';

  @override
  String get dcPhotosDocs => 'Photos & documents';

  @override
  String get dcScanShort => 'Scan';

  @override
  String get dcUploadShort => 'Upload';

  @override
  String get dcNoneYet =>
      'No photos or documents yet. JPEG, PNG, WEBP or PDF up to 10 MB.';

  @override
  String get dcScanTitle => 'Scan a document';

  @override
  String get dcTakePhoto => 'Take a photo';

  @override
  String get dcChoosePhoto => 'Choose a photo';

  @override
  String get dcOcrFailed =>
      'Could not read text from this photo automatically — you can still type it below.';

  @override
  String get dcScannedName => 'Scanned document';

  @override
  String get dcSaveScanned => 'Save scanned document';

  @override
  String get dcTitleField => 'Title';

  @override
  String get dcNoOcr =>
      'On-device text recognition needs the Android or iOS app on this platform — type the text below by hand if you would like it saved and searchable.';

  @override
  String get dcTextOnPhoto => 'Text on this photo (optional, editable)';

  @override
  String get dcVoiceDefault => 'Voice note';

  @override
  String get dcSaveVoice => 'Save voice note';

  @override
  String get dcVoiceNeedText => 'Record or type the note first.';

  @override
  String get dcNoteField => 'Note';

  @override
  String get dcNoteHint => 'Tap the mic and speak, or type here';

  @override
  String dcVoiceCouldNotStart(String reason) {
    return 'Could not start voice input: $reason Please type the note instead.';
  }

  @override
  String get dcListening => 'Listening…';

  @override
  String get vcUnavailable =>
      'Speech recognition is not available on this device.';

  @override
  String get vcCouldNotListen => 'Could not start listening.';

  @override
  String get vcStop => 'Stop listening';

  @override
  String get vcSpeak => 'Speak instead of typing';

  @override
  String fsBytes(int n) {
    return '$n B';
  }

  @override
  String fsKb(int n) {
    return '$n KB';
  }

  @override
  String fsMb(String n) {
    return '$n MB';
  }

  @override
  String get seName => 'Name';

  @override
  String get sePlatformRole => 'Platform role';

  @override
  String get seChangePassword => 'Change password';

  @override
  String get seChangeEmail => 'Change email';

  @override
  String get seEnterCurrentPw => 'Enter your current password';

  @override
  String get seNewPwShort => 'New password must be at least 12 characters long';

  @override
  String get seCurrentPw => 'Current password';

  @override
  String get seNewPw => 'New password (12+ characters)';

  @override
  String get seValidEmail => 'Enter a valid email';

  @override
  String seCurrentEmail(String email) {
    return 'Current: $email';
  }

  @override
  String get seNewEmail => 'New email';

  @override
  String get seAppearance => 'Appearance';

  @override
  String get seAppearanceHelp => 'Choose how the app looks.';

  @override
  String get seDayNight => 'Day / Night';

  @override
  String get seDayNightHelp =>
      '\"Auto\" follows your device\'s own light/dark setting. Pick Day or Night to override it in this app only.';

  @override
  String get seAuto => 'Auto';

  @override
  String get seDay => 'Day';

  @override
  String get seNight => 'Night';

  @override
  String get thModernBlue => 'Modern Blue';

  @override
  String get thProfessional => 'Professional';

  @override
  String get thLuxury => 'Luxury Black & Gold';

  @override
  String get seLanguage => 'Language';

  @override
  String get seSessionsFailed => 'Could not load sessions.';

  @override
  String get seNoSessions => 'No active sessions.';

  @override
  String get seUnknownDevice => 'Unknown device';

  @override
  String seSignedIn(String when) {
    return 'Signed in $when';
  }

  @override
  String get seReminders => 'Reminders';

  @override
  String get seRemindersHelp =>
      'Local notifications on this device for vaccine and breeding due dates, low stock, and a daily feeding reminder. Free — no account needed. They are refreshed each time you open the app, so keep the app updated to stay current.';

  @override
  String get seRemindersOn => 'Reminders on this device';

  @override
  String get seFeedingReminder => 'Daily feeding reminder';

  @override
  String get seScheduling => 'Scheduling reminders…';

  @override
  String get seScheduleFailed => 'Could not schedule reminders on this device.';

  @override
  String get seScheduled => 'Reminders are scheduled.';

  @override
  String get seTestSent => 'Sent — check your notifications.';

  @override
  String get seTestFailed =>
      'Could not send a notification. Check this device/browser allows notifications for this app.';

  @override
  String get seSendTest => 'Send a test notification';

  @override
  String get seMfaEnabled => 'Enabled';

  @override
  String get seMfaNotEnabled => 'Not enabled on your account';

  @override
  String get seMfaDisableTitle => 'Disable MFA';

  @override
  String get seMfaEnterCode => 'Enter your current 6-digit code to confirm.';

  @override
  String get seMfaInvalid => 'Invalid code';

  @override
  String get seMfaDisable => 'Disable';

  @override
  String get seMfaScan =>
      'Scan this with your authenticator app (Google Authenticator, Authy, etc.), or enter the key manually.';

  @override
  String get seMfaConfirmField => 'Enter the 6-digit code to confirm';

  @override
  String get seNpSaveFailed => 'Could not save your preferences.';

  @override
  String get seNpLoadFailed => 'Could not load notification settings.';

  @override
  String get seNpEmailOk =>
      'Choose where each kind of notification reaches you.';

  @override
  String get seNpEmailOff =>
      'Email is not set up on this server yet (SMTP), so only in-app notifications are available.';

  @override
  String get seNpInApp => 'In-app';

  @override
  String get seNpEmail => 'Email';

  @override
  String get seQuietHours => 'Quiet hours';

  @override
  String get seQuietOff => 'Off. Emails can arrive at any time.';

  @override
  String seQuietOn(String start, String end, String zone) {
    return 'Emails wait from $start to $end ($zone). In-app notifications still appear.';
  }

  @override
  String get seQuietSet => 'Set quiet hours';

  @override
  String get seQuietChange => 'Change';

  @override
  String get seQuietTurnOff => 'Turn off';

  @override
  String get seAiTitle => 'AI assistant';

  @override
  String get seAiAddKey => 'Add API key';

  @override
  String get seAiHelp =>
      'Keys are stored encrypted and never shown again. If one provider fails, the next is tried. AI only prepares drafts; people approve them.';

  @override
  String get seAiLoadFailed => 'Could not load AI settings.';

  @override
  String get seAiNotSet => 'Not set up. Manual entry works without AI.';

  @override
  String seAiKeyHint(String model, String hint) {
    return '$model · key …$hint';
  }

  @override
  String seAiUsage(int requests, int failures, int tokens) {
    return 'This month: $requests request(s), $failures failed, $tokens tokens';
  }

  @override
  String seAiLimit(int n) {
    return 'Limit $n/month';
  }

  @override
  String get seAiTestOk => '✓ Connection works';

  @override
  String get seAiTestFail => 'Connection failed';

  @override
  String seAiTestFailDetail(String message) {
    return 'Failed: $message';
  }

  @override
  String get seAiRemoved => 'API key removed.';

  @override
  String get seAiTest => 'Test connection';

  @override
  String get seAiAddTitle => 'Add Anthropic API key';

  @override
  String get seAiSaveFallback => 'Could not save the API key.';

  @override
  String get seAiPasteKey => 'Paste the full API key.';

  @override
  String get seAiLimitInvalid =>
      'The monthly limit must be a whole number above 0.';

  @override
  String get seAiKeyField => 'API key';

  @override
  String get seAiModel => 'Model';

  @override
  String get seAiOrder => 'Order (1 is tried first)';

  @override
  String get seAiMonthlyLimit => 'Monthly request limit (optional)';

  @override
  String get seSomethingWrong => 'Something went wrong.';

  @override
  String get seTipsTitle => 'Top 3 Businesses tips';

  @override
  String get seTipsAdd => 'Add tip';

  @override
  String get seTipsHelp =>
      'Shown on the dashboard — the newest active tip per category.';

  @override
  String get seTipsFailed => 'Could not load tips.';

  @override
  String get seTipsEmpty => 'No tips yet.';

  @override
  String get seTipDeleteTitle => 'Delete this tip?';

  @override
  String get seTipDeleteFailed => 'Could not delete the tip.';

  @override
  String get seTipUpdateFailed => 'Could not update the tip.';

  @override
  String seTipRow(String category, String state) {
    return '$category · $state';
  }

  @override
  String get seTipAddTitle => 'Add a tip';

  @override
  String get seTipNeedTitle => 'Enter a title';

  @override
  String get seTipNeedBody => 'Enter a short tip';

  @override
  String get seTipBodyField => 'Tip (2-3 lines)';

  @override
  String get seTipImageUrl => 'Image URL (optional)';

  @override
  String get seTipReadMore => 'Read More URL (optional)';

  @override
  String get seBkRestoredTitle => 'Backup restored';

  @override
  String seBkRestoredBody(String name) {
    return '\"$name\" was created. Your current workspace was not changed.\n\nOpen the restored workspace now?';
  }

  @override
  String get seBkStay => 'Stay here';

  @override
  String get seBkOpen => 'Open it';

  @override
  String get seBkValid => 'Backup is valid';

  @override
  String get seBkInvalid => 'Backup failed verification';

  @override
  String get seBkValidBody =>
      'The file is intact, unmodified, and every transaction balances. It can be restored.';

  @override
  String get seBkInvalidBody => 'The file did not pass the integrity check.';

  @override
  String seBkShareSubject(String day) {
    return 'Chawli Smart Farms backup — $day';
  }

  @override
  String seBkShareText(String day) {
    return 'Farm data backup from $day. Save it somewhere safe — Google Drive, OneDrive, WhatsApp, or email it to yourself.';
  }

  @override
  String get seBkRestoreTitle => 'Restore this backup?';

  @override
  String get seBkRestoreBody =>
      'The backup is verified first, then restored into a NEW workspace. Your current workspace stays exactly as it is.';

  @override
  String get seBkRestore => 'Restore';

  @override
  String get seBkDeleteTitle => 'Delete this backup?';

  @override
  String get seBkDeleteBody => 'The backup file will be permanently deleted.';

  @override
  String get seBkDeleted => 'Backup deleted.';

  @override
  String get seBkTitle => 'Backup & restore';

  @override
  String get seBkHelp =>
      'Encrypted backups of all records and documents in this workspace, stored on this server.';

  @override
  String get seBkManual =>
      'Manual Cloud Backup: there is no direct Google Drive/OneDrive login yet — download or share the backup file yourself, straight to Drive, WhatsApp or email.';

  @override
  String get seBkStatusFailed => 'Could not load backup status.';

  @override
  String get seBkNone => 'No backup yet.';

  @override
  String seBkLast(String when, int count, String size) {
    return 'Last successful backup: $when · $count backup(s), $size';
  }

  @override
  String get seBkLatestFailed => 'Latest backup failed.';

  @override
  String seBkLatestFailedDetail(String error) {
    return 'Latest backup failed: $error';
  }

  @override
  String get seBkAuto => 'Automatic daily backup (02:00)';

  @override
  String seBkKeeps(int n) {
    return 'Keeps the last $n automatic backups. Manual backups are kept until you delete them.';
  }

  @override
  String get seBkKeepCount => 'Automatic backups to keep: ';

  @override
  String get seBkDone => 'Backup completed.';

  @override
  String get seBkNow => 'Back up now';

  @override
  String get seBkShareLatest => 'Download / share latest backup';

  @override
  String get seBkFromFile => 'Restore from file';

  @override
  String get seBkListFailed => 'Could not load backups.';

  @override
  String get seBkListEmpty => 'No backups yet.';

  @override
  String get seBkActions => 'Backup actions';

  @override
  String get seBkVerify => 'Verify';

  @override
  String get seBkShare => 'Share (Drive, WhatsApp, email…)';

  @override
  String get seBkRestoreNew => 'Restore to a new workspace';

  @override
  String get evManual => 'Manual';

  @override
  String get evAutomatic => 'Automatic';

  @override
  String get seWaLogTitle => 'WhatsApp message log';

  @override
  String get seWaNoMessages => 'No messages yet.';

  @override
  String seWaError(String error) {
    return 'Error: $error';
  }

  @override
  String get seWaLoadFailed => 'Could not load WhatsApp settings.';

  @override
  String get seWaHelp =>
      'Send what happened from WhatsApp; it becomes a draft here that someone approves. Uses the official WhatsApp Business Cloud API.';

  @override
  String get seWaNotConnected => 'Not connected yet.';

  @override
  String seWaBusinessNumber(String number, String state) {
    return 'Business number: $number · $state';
  }

  @override
  String get seWaOn => 'on';

  @override
  String get seWaOff => 'off';

  @override
  String get seWaWebhook => 'Webhook URL (public HTTPS address of this server)';

  @override
  String get seWaVerifyToken => 'Verify token';

  @override
  String get seWaUpdateConn => 'Update connection';

  @override
  String get seWaConnect => 'Connect WhatsApp Business';

  @override
  String get seWaMessageLog => 'Message log';

  @override
  String get seWaMyPhone => 'My phone';

  @override
  String get seWaNeedAdmin =>
      'An owner or admin needs to connect WhatsApp first.';

  @override
  String seWaLinked(String phone) {
    return 'Linked: $phone';
  }

  @override
  String get seWaUnlink => 'Unlink';

  @override
  String get seWaMyNumber => 'My WhatsApp number';

  @override
  String get seWaGetCode => 'Get link code';

  @override
  String seWaCode(String code) {
    return 'Code: $code';
  }

  @override
  String get seWaInstructions =>
      'Send this code in a WhatsApp message to the business number from your phone.';

  @override
  String get seWaSentIt => 'I sent it, check again';

  @override
  String get seCopy => 'Copy';

  @override
  String get seWaConnTitle => 'WhatsApp Business connection';

  @override
  String get seWaConnFallback => 'Could not save the connection.';

  @override
  String get seWaNeedPhoneId => 'Enter the numeric Phone number ID from Meta.';

  @override
  String get seWaNeedToken => 'Paste the access token.';

  @override
  String get seWaNeedSecret => 'Paste the app secret.';

  @override
  String get seWaConnHelp =>
      'From Meta for Developers → your app → WhatsApp → API Setup. Token and secret are stored encrypted.';

  @override
  String get seWaPhoneId => 'Phone number ID';

  @override
  String get seWaBusinessPhone => 'Business phone (shown to members)';

  @override
  String get seWaToken => 'Permanent access token';

  @override
  String get seWaSecret => 'App secret';

  @override
  String get seWaEnabled => 'Enabled';

  @override
  String get aiTitle => 'AI Assistant';

  @override
  String get aiSubtitle =>
      'Write in English, Urdu or Roman Urdu. The assistant prepares a draft; you check it and approve. Nothing is saved without your approval.';

  @override
  String get aiFailed => 'The assistant could not create a draft.';

  @override
  String get aiHint =>
      'e.g. \"Sold 2 goats for 90,000, cash received\" or \"Sultan weighs 42 kg\"';

  @override
  String aiVoiceFailed(String reason) {
    return 'Could not start voice input: $reason Please type instead.';
  }

  @override
  String get aiCreateDraft => 'Create draft';

  @override
  String get aiReadReceipt => 'Read a receipt';

  @override
  String get aiTabReview => 'To review';

  @override
  String get aiTabApproved => 'Approved';

  @override
  String get aiTabRejected => 'Rejected';

  @override
  String get aiDraftsFailed => 'Could not load drafts.';

  @override
  String get aiNoDrafts => 'No drafts waiting for review.';

  @override
  String get aiNothing => 'Nothing here yet.';

  @override
  String get drApproved => 'Approved and saved.';

  @override
  String get drApproveFailed => 'Could not approve this draft.';

  @override
  String get drRejectFailed => 'Could not reject this draft.';

  @override
  String drOptional(String label) {
    return '$label (optional)';
  }

  @override
  String get drChoose => 'Choose…';

  @override
  String drSourceWhatsapp(String phone) {
    return 'WhatsApp $phone';
  }

  @override
  String get drSourceWhatsappPlain => 'WhatsApp';

  @override
  String get drSourceReceipt => 'Receipt';

  @override
  String get drSourceTyped => 'Typed';

  @override
  String drSourceLine(String source, String when) {
    return '$source · $when';
  }

  @override
  String get drCheckValues =>
      'Check the values below carefully before approving.';

  @override
  String drAmountLine(String value) {
    return 'Amount $value';
  }

  @override
  String drRejected(String reason) {
    return 'Rejected: $reason';
  }

  @override
  String get drRejectedPlain => 'Rejected';

  @override
  String get drReceivedInto => 'Received into';

  @override
  String get drPaidFrom => 'Paid from';

  @override
  String get drCategory => 'Category';

  @override
  String get drAnimal => 'Animal';

  @override
  String get drLand => 'Land';

  @override
  String get drMemo => 'Memo';

  @override
  String get drType => 'Type';

  @override
  String get drDescription => 'Description';

  @override
  String get drMedicine => 'Medicine';

  @override
  String get drNextDue => 'Next due';

  @override
  String get drWeightKg => 'Weight (kg)';

  @override
  String get drApprove => 'Approve & save';

  @override
  String get drReject => 'Reject';

  @override
  String drSummaryMoney(String kind, String amount) {
    return '$kind $amount';
  }

  @override
  String get hpTitle => 'Help & Support';

  @override
  String get hpSubtitle => 'A quick guide to the app\'s modules.';

  @override
  String get hpT1 => 'Recording income & expenses';

  @override
  String get hpB1 =>
      'Use the Quick Actions tile or Bank & Accounts screen to record a transaction. The app posts a correct double-entry journal entry for you automatically.';

  @override
  String get hpT2 => 'Managing your herd';

  @override
  String get hpB2 =>
      'Add animals, health records, and breeding events from the Goats screen. The dashboard shows what is due in the next 30 days.';

  @override
  String get hpT3 => 'Agriculture & land';

  @override
  String get hpB3 =>
      'Track crops from planting to harvest on the Agriculture screen, and manage parcels, tenure, and leases under Land Records.';

  @override
  String get hpT4 => 'Backups';

  @override
  String get hpB4 =>
      'Go to Settings to take a manual backup, restore from one, or review automatic daily backups.';

  @override
  String get hpT5 => 'AI Assistant & WhatsApp';

  @override
  String get hpB5 =>
      'Send a text or receipt photo to the AI Assistant, or message your linked WhatsApp number, to get a draft record for you to review and approve.';

  @override
  String get abTitle => 'About';

  @override
  String get abTagline => 'Goat & Agriculture Manager';

  @override
  String get abVersion => 'Version';

  @override
  String get abPlatform => 'Platform';

  @override
  String get abPlatformValue => 'Web, Windows, Android, iOS';

  @override
  String get abModules => 'Modules';

  @override
  String get abModulesValue =>
      'Finance, Goat Farm, Agriculture, Land, Inventory, Milk Records, Staff, Reports, WhatsApp, AI Assistant, Backup';

  @override
  String get amTitle => 'Admin Console';

  @override
  String get amSubtitle =>
      'Platform-wide administration. Changing status or roles requires the Super Admin Owner role with MFA enabled.';

  @override
  String get amTabWorkspaces => 'Workspaces';

  @override
  String get amTabUsers => 'Users';

  @override
  String get amTabLogs => 'System Logs';

  @override
  String get amWsFailed => 'Could not load workspaces.';

  @override
  String get amNoWs => 'No workspaces exist yet.';

  @override
  String amRoleCount(int count, String role) {
    return '$count $role';
  }

  @override
  String amWsLine1(String slug, int count, String roles) {
    return '$slug · $count member(s)$roles';
  }

  @override
  String amWsOwner(String name) {
    return 'Owner: $name';
  }

  @override
  String amWsLine3(String date, int animals, int parcels, int transactions) {
    return 'Created $date · $animals animal(s) · $parcels parcel(s) · $transactions transaction(s)';
  }

  @override
  String get amFeatureFlags => 'Feature flags';

  @override
  String get amUsersFailed => 'Could not load users.';

  @override
  String get amNoWorkspaces => 'No workspaces';

  @override
  String amUserLine1(String email, String role, String mfa, String lang) {
    return '$email · $role$mfa · $lang';
  }

  @override
  String get amMfaOn => ' · MFA on';

  @override
  String get amLangEn => 'English';

  @override
  String get amLangUr => 'Urdu';

  @override
  String amJoined(String date) {
    return 'Joined $date';
  }

  @override
  String amLastLogin(String date) {
    return ' · Last login $date';
  }

  @override
  String get amNeverLogged => ' · Never logged in';

  @override
  String get amResetCodeTip => 'Generate password reset code';

  @override
  String get amOwnerLocked => 'The owner account cannot be modified here';

  @override
  String get amFilterHint => 'Filter by action';

  @override
  String get amApplyFilter => 'Apply filter';

  @override
  String get amRefresh => 'Refresh';

  @override
  String get amLogsFailed => 'Could not load the system log.';

  @override
  String get amNoLogs => 'No log entries match.';

  @override
  String get amPlatformLevel => 'platform-level';

  @override
  String get amSystem => 'system';

  @override
  String get amResetTitle => 'Password reset code';

  @override
  String amResetBody(String email) {
    return 'Read this code out to $email (phone, WhatsApp, etc.):';
  }

  @override
  String amExpires(String time) {
    return 'Expires at $time (1 hour from now).';
  }

  @override
  String amFlagsTitle(String name) {
    return 'Feature flags — $name';
  }

  @override
  String get amFlagsFailed => 'Could not load flags.';

  @override
  String get amActionFailed => 'Action failed.';

  @override
  String get amFlagCrops => 'Agriculture';

  @override
  String get fpEnterEmail => 'Enter your email';

  @override
  String get fpFailed => 'Could not process that right now.';

  @override
  String get fpEnterCode => 'Enter the 6-digit code';

  @override
  String get fpPwShort => 'Password must be at least 12 characters long';

  @override
  String get fpDone =>
      'Password reset. You can log in with your new password now.';

  @override
  String get fpInvalid => 'That code is invalid or has expired.';

  @override
  String get fpTitle => 'Reset your password';

  @override
  String get fpBack => 'Back to login';

  @override
  String get fpIntro =>
      'Enter your account email. If this app has email set up, you will receive a code. If not, ask your workspace admin or Super Admin for a code.';

  @override
  String get fpRequest => 'Request a reset code';

  @override
  String fpRequested(String email) {
    return 'A 6-digit code was requested for $email.';
  }

  @override
  String get fpCodeField => '6-digit code';

  @override
  String get fpReset => 'Reset password';

  @override
  String get fpDifferentEmail => 'Use a different email';

  @override
  String get loginForgot => 'Forgot password?';

  @override
  String get wsMinChars => 'Enter at least 2 characters';

  @override
  String get rmChannel => 'Farm reminders';

  @override
  String get rmChannelDesc => 'Vaccine, breeding and stock reminders';

  @override
  String get rmTestTitle => 'Reminders are on';

  @override
  String get rmTestBody =>
      'You will get reminders like this for vaccines, breeding and low stock.';

  @override
  String rmHealthDue(String type) {
    return 'Due: $type';
  }

  @override
  String rmHealthOverdue(String type) {
    return 'Overdue: $type';
  }

  @override
  String get rmKiddingTitle => 'Expected kidding';

  @override
  String rmKiddingBody(String dam) {
    return '$dam is due to kid';
  }

  @override
  String rmLowTitle(String name) {
    return 'Running low: $name';
  }

  @override
  String rmLowBody(String qty, String unit, String threshold) {
    return 'Only $qty $unit left (below $threshold $unit)';
  }

  @override
  String get rmFeedTitle => 'Feeding time';

  @override
  String get rmFeedBody => 'Time to feed the animals.';

  @override
  String get apPhotoFailed => 'Could not set the photo.';

  @override
  String get authTestMfa => 'The test account requires a verification code.';

  @override
  String get wsLoadFailed =>
      'Could not load workspaces. Check your connection and try again.';

  @override
  String get timeAm => 'AM';

  @override
  String get timePm => 'PM';

  @override
  String get memoReversal => 'Reversal';

  @override
  String memoReversalOf(String memo) {
    return 'Reversal of: $memo';
  }

  @override
  String get deviceAndroid => 'Android device';

  @override
  String get deviceIos => 'iPhone/iPad';

  @override
  String get deviceWindows => 'Windows PC';

  @override
  String get deviceMac => 'Mac';

  @override
  String get deviceLinux => 'Linux PC';

  @override
  String get deviceWeb => 'Web browser';

  @override
  String get deviceOther => 'Device';

  @override
  String get acctHhCash => 'Household Cash';

  @override
  String get acctHhBank => 'Household Bank Account';

  @override
  String get acctSalary => 'Salary';

  @override
  String get acctHhOtherIncome => 'Other Household Income';

  @override
  String get acctGroceries => 'Groceries';

  @override
  String get acctUtilities => 'Utilities';

  @override
  String get acctMedical => 'Medical';

  @override
  String get acctEducation => 'Education';

  @override
  String get acctTransport => 'Transport';

  @override
  String get acctHhOtherExpense => 'Other Household Expense';

  @override
  String get rpFormatCsv => 'CSV';

  @override
  String get rpFormatPdf => 'PDF';

  @override
  String get aiModelOpus => 'Claude Opus 5.5 (most capable)';

  @override
  String get aiModelSonnet => 'Claude Sonnet 5.5 (faster, lower cost)';

  @override
  String get aiModelHaiku => 'Claude Haiku 5.5 (fastest, lowest cost)';

  @override
  String get searchGroupMenu => 'Menu';

  @override
  String get ctDeleteTitle => 'Delete this contact?';

  @override
  String ctDeleteBody(String name) {
    return '$name will be removed from your customers and suppliers. Past transactions and invoices stay on record.';
  }

  @override
  String get ctDeleteFailed => 'Could not delete this contact.';

  @override
  String get ctDeleted => 'Contact deleted.';

  @override
  String get ctHasHistory =>
      'This contact has transactions or invoices, so it cannot be deleted. Mark it inactive instead.';

  @override
  String get adDeleteTitle => 'Delete this animal?';

  @override
  String adDeleteBody(String tag) {
    return '$tag will be removed together with its health, weight and milk records. This cannot be undone.';
  }

  @override
  String get adDeleted => 'Animal deleted.';

  @override
  String get adDeleteFailed => 'Could not delete this animal.';

  @override
  String get adHasHistory =>
      'This animal has transactions, breeding records, offspring or documents, so it cannot be deleted. Mark it sold or deceased instead.';

  @override
  String get seFonts => 'Fonts';

  @override
  String get seFontsHelp =>
      'Make the text of the whole app smaller or larger. The change is saved on this device.';

  @override
  String get seFontSize => 'Text size';

  @override
  String get seFontSmall => 'Small';

  @override
  String get seFontNormal => 'Normal';

  @override
  String get seFontLarge => 'Large';

  @override
  String get seFontXLarge => 'Extra large';

  @override
  String get seFontSample => 'Sample: Total Goats 24 · Active accounts 3';

  @override
  String get seFontReset => 'Back to normal';

  @override
  String get ncTabTasks => 'Tasks';

  @override
  String get ncTabCustomers => 'Customers';

  @override
  String get ncAllCaughtUp => 'You are all caught up.';

  @override
  String get seBranding => 'Logo & pictures';

  @override
  String get seBrandingHelp =>
      'Change the logo and the pictures shown in the app. No coding needed: choose a picture and it appears everywhere.';

  @override
  String get brSlotLogo => 'Logo (side menu)';

  @override
  String get brSlotHero => 'Dashboard banner';

  @override
  String get brSlotGoat => 'Goats card picture';

  @override
  String get brSlotCrops => 'Agriculture card picture';

  @override
  String get brChoose => 'Choose picture';

  @override
  String get brReplace => 'Change picture';

  @override
  String get brRemove => 'Remove';

  @override
  String get brUsingDefault => 'Using the default picture';

  @override
  String get brUsingCustom => 'Custom picture';

  @override
  String get brMonogram => 'Monogram';

  @override
  String get brMonogramHelp =>
      'Up to 3 letters shown instead of the logo until you upload a logo picture.';

  @override
  String get brMonogramSave => 'Save monogram';

  @override
  String get brSaved => 'Saved.';

  @override
  String get brRemoved => 'Picture removed.';

  @override
  String get brUploadFailed => 'Could not save this picture.';

  @override
  String get brTooLarge =>
      'This picture is too large even after shrinking. Choose a smaller one.';

  @override
  String get brBadImage =>
      'This file is not a picture the app can read. Use JPG, PNG or WEBP.';

  @override
  String get brOwnerOnly =>
      'Only the owner or an admin can change the logo and pictures.';

  @override
  String get dbCustomize => 'Customize';

  @override
  String get dbCustomizeHint =>
      'Drag the cards to rearrange them, resize or hide any card.';

  @override
  String get dbGoodDay => 'Today at your farm';

  @override
  String get dbKpiTitle => 'Key figures';

  @override
  String get dbChartEmpty =>
      'No income or expenses yet. The chart appears after your first transaction.';

  @override
  String get dbArrange => 'Arrange';

  @override
  String get dbArrangeDone => 'Done';

  @override
  String get seMenu => 'Menu';

  @override
  String get seMenuHelp =>
      'Drag the handle to change the order of the menu and use the switch to hide a page. Dashboard and Settings always stay.';

  @override
  String get seMenuReset => 'Restore default menu';

  @override
  String get seAccent => 'Accent colour';

  @override
  String get seAccentHelp =>
      'Pick the colour used for buttons, highlights and the active menu item.';

  @override
  String get seAccentDefault => 'Default';

  @override
  String get seTabWorkspace => 'Workspace';

  @override
  String get seTabSecurity => 'Security';

  @override
  String get chwTabGoat => 'Goat Farm';

  @override
  String get chwTabAgri => 'Agriculture';

  @override
  String get chwTabDomestic => 'Domestic Management';

  @override
  String get chwTabStaff => 'Staff';

  @override
  String get chwTabCalc => 'Calculator';

  @override
  String get chwTabWhatsapp => 'WhatsApp';

  @override
  String get chwLogin => 'Login';

  @override
  String get chwLogout => 'Logout';

  @override
  String get chwSignedIn => 'You are signed in';

  @override
  String get chwSearch => 'Search';

  @override
  String get chwNotifHeading => 'Notifications';

  @override
  String get chwNotif1Title => 'Goat Farm';

  @override
  String get chwNotif1Body => '2 new vaccinations';

  @override
  String get chwNotif2Title => 'Agriculture';

  @override
  String get chwNotif2Body => 'Crop spray scheduled tomorrow';

  @override
  String get chwNotif3Title => 'Staff';

  @override
  String get chwNotif3Body => 'Leave request pending';

  @override
  String get chwNotif4Title => 'Important';

  @override
  String get chwNotif4Body => 'Feed stock low';

  @override
  String get chwBankHeading => 'Bank Management';

  @override
  String get chwBankSummary => 'Bank Accounts Summary';

  @override
  String get chwTotalBalance => 'Total Balance';

  @override
  String get chwViewDetails => 'View Details';

  @override
  String get chwWeather => 'Weather';

  @override
  String get chwWeatherLine1 => '28°C • Partly Cloudy';

  @override
  String get chwWeatherLine2 => 'Humidity 62%';

  @override
  String get chwTips => 'Tips';

  @override
  String get chwTipsLine1 => 'Winter fodder care';

  @override
  String get chwTipsLine2 => 'Feed more dry hay';

  @override
  String get chwShortcut => 'Shortcut';

  @override
  String get chwShortcutLine1 => 'Add Expense';

  @override
  String get chwShortcutLine2 => 'Quick entry';

  @override
  String get chwNavHome => 'Home';

  @override
  String get chwNavFarm => 'Farm';

  @override
  String get chwNavAi => 'AI';

  @override
  String get chwNavBank => 'Bank';

  @override
  String get chwNavAlerts => 'Alerts';

  @override
  String get chwNavSettings => 'Settings';

  @override
  String get chwTestMode => 'Test Mode - Offline Preview';

  @override
  String get chwWhatsappEmpty => 'No chats yet';

  @override
  String get chwNavConnectAi => 'Connect AI';

  @override
  String get navScanner => 'Scanner';

  @override
  String get scSubtitle =>
      'Scan papers, receipts and photos and save them in the right folder.';

  @override
  String get scScanDocument => 'Scan document';

  @override
  String get scFromGallery => 'From gallery';

  @override
  String get scReadQr => 'Read QR / barcode';

  @override
  String scPages(int count) {
    return 'Pages: $count';
  }

  @override
  String get scFolder => 'Save to folder';

  @override
  String get scFolderGeneral => 'General documents';

  @override
  String get scFolderAnimal => 'Goat';

  @override
  String get scFolderLand => 'Land';

  @override
  String get scPickAnimal => 'Choose goat';

  @override
  String get scPickLand => 'Choose land';

  @override
  String get scNoAnimals => 'No goats yet. Add one in Goat Farm first.';

  @override
  String get scNoLand => 'No land yet. Add a parcel in Land first.';

  @override
  String get scChooseRecord => 'Choose which record to save under.';

  @override
  String get scTextFound => 'Text found (editable)';

  @override
  String get scReadingText => 'Reading text…';

  @override
  String get scSave => 'Save';

  @override
  String scSaving(int current, int total) {
    return 'Saving page $current of $total…';
  }

  @override
  String scSaved(int count, String folder) {
    return 'Saved $count page(s) to $folder.';
  }

  @override
  String get scOpenFolder => 'Open folder';

  @override
  String get scDiscard => 'Discard';

  @override
  String get scPermissionDenied =>
      'Camera access was denied. Allow camera for Chawli Smart Farms in the phone\'s Settings, then try again.';

  @override
  String get scUnavailable => 'Scanning is not available on this device.';

  @override
  String scFailed(String reason) {
    return 'Scanning failed: $reason';
  }

  @override
  String get scNoCodes => 'No QR code or barcode found in this photo.';

  @override
  String get scCodesFound => 'Codes found';

  @override
  String get scOpenLink => 'Open link';

  @override
  String get scCopy => 'Copy';

  @override
  String get scCopied => 'Copied';

  @override
  String get scEmptyHint => 'Nothing scanned yet. Tap Scan document to start.';

  @override
  String get waConnection => 'Connection';

  @override
  String get waTestConnection => 'Test connection';

  @override
  String get waChecking => 'Checking…';

  @override
  String get waStatusConnected => 'Connected';

  @override
  String get waStatusDegraded => 'Partly working';

  @override
  String get waStatusDisconnected => 'Not connected';

  @override
  String waCheckedAt(String time) {
    return 'Checked at $time';
  }

  @override
  String get waCheckConfig => 'WhatsApp Business details';

  @override
  String get waCheckEnabled => 'Turned on';

  @override
  String get waCheckGraph => 'WhatsApp server and access token';

  @override
  String get waCheckWebhook => 'Incoming messages (webhook)';

  @override
  String get waCheckReplies => 'Replies sent';

  @override
  String get waCheckAi => 'AI for drafts';

  @override
  String get waCheckMyLink => 'Your phone linked';

  @override
  String get waCheckVoice => 'Voice notes';

  @override
  String get waOwnerOnly =>
      'Only the owner or an admin can check the connection.';

  @override
  String get waOpenSettings => 'Open WhatsApp settings';

  @override
  String get waControlTitle => 'Control by voice or text';

  @override
  String get waControlHint =>
      'Ask a question or say what happened, exactly as you would on WhatsApp. Screens open by voice too, e.g. \"goat farm kholo\" or \"scan karo\".';

  @override
  String get waCommandField => 'Type or speak a command';

  @override
  String get waSend => 'Send';

  @override
  String get waYouSaid => 'You said';

  @override
  String get waUnderstoodAs => 'Understood as';

  @override
  String get waIntentQuery => 'Question';

  @override
  String get waIntentRecord => 'New record (draft)';

  @override
  String get waIntentBlocked => 'Blocked for safety';

  @override
  String get waIntentHelp => 'Help';

  @override
  String get waIntentLink => 'Link';

  @override
  String get waIntentOpen => 'Open screen';

  @override
  String get waResultAnswered => 'Answered';

  @override
  String get waResultDraft => 'Draft waiting for approval';

  @override
  String get waResultBlocked => 'Not done';

  @override
  String get waResultFailed => 'Failed';

  @override
  String get waResultOpened => 'Opened';

  @override
  String get waReviewDrafts => 'Review drafts';

  @override
  String get waTry => 'Try:';
}

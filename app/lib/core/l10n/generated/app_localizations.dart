import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('ur'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Chawli Smart Farms'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Grow · Manage · Earn More'**
  String get appTagline;

  /// No description provided for @loginEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get loginEmailLabel;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLabel;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginButton;

  /// No description provided for @loginEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get loginEmailRequired;

  /// No description provided for @loginEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get loginEmailInvalid;

  /// No description provided for @loginPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get loginPasswordRequired;

  /// No description provided for @loginShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get loginShowPassword;

  /// No description provided for @loginHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get loginHidePassword;

  /// No description provided for @mfaPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code from your authenticator app'**
  String get mfaPrompt;

  /// No description provided for @mfaVerifyButton.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get mfaVerifyButton;

  /// No description provided for @mfaBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to login'**
  String get mfaBackToLogin;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navHouseholdAccounts.
  ///
  /// In en, this message translates to:
  /// **'Household Accounts'**
  String get navHouseholdAccounts;

  /// No description provided for @navMyRecords.
  ///
  /// In en, this message translates to:
  /// **'My Records'**
  String get navMyRecords;

  /// No description provided for @navGoatFarm.
  ///
  /// In en, this message translates to:
  /// **'Goat Farm'**
  String get navGoatFarm;

  /// No description provided for @navCrops.
  ///
  /// In en, this message translates to:
  /// **'Agriculture'**
  String get navCrops;

  /// No description provided for @navLandRecords.
  ///
  /// In en, this message translates to:
  /// **'Land Records'**
  String get navLandRecords;

  /// No description provided for @navInventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get navInventory;

  /// No description provided for @navMilkRecords.
  ///
  /// In en, this message translates to:
  /// **'Milk Records'**
  String get navMilkRecords;

  /// No description provided for @navContacts.
  ///
  /// In en, this message translates to:
  /// **'Customers & Suppliers'**
  String get navContacts;

  /// No description provided for @navAccounts.
  ///
  /// In en, this message translates to:
  /// **'Bank & Accounts'**
  String get navAccounts;

  /// No description provided for @navInvoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get navInvoices;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports & Analytics'**
  String get navReports;

  /// No description provided for @navSavedReports.
  ///
  /// In en, this message translates to:
  /// **'Saved Reports'**
  String get navSavedReports;

  /// No description provided for @navAiAssistant.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant'**
  String get navAiAssistant;

  /// No description provided for @navNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @navCalculator.
  ///
  /// In en, this message translates to:
  /// **'Calculator'**
  String get navCalculator;

  /// No description provided for @navStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get navStaff;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @navAdminConsole.
  ///
  /// In en, this message translates to:
  /// **'Admin Console'**
  String get navAdminConsole;

  /// No description provided for @navHelp.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get navHelp;

  /// No description provided for @navAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get navAbout;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search anything...'**
  String get searchHint;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matches for “{query}”'**
  String searchNoResults(String query);

  /// No description provided for @searchNoResultsHint.
  ///
  /// In en, this message translates to:
  /// **'Try a different word or spelling.'**
  String get searchNoResultsHint;

  /// No description provided for @openMenu.
  ///
  /// In en, this message translates to:
  /// **'Open menu'**
  String get openMenu;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @dashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboardTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAccountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccountSection;

  /// No description provided for @settingsSecuritySection.
  ///
  /// In en, this message translates to:
  /// **'Multi-factor authentication'**
  String get settingsSecuritySection;

  /// No description provided for @settingsSessionsSection.
  ///
  /// In en, this message translates to:
  /// **'Active sessions'**
  String get settingsSessionsSection;

  /// No description provided for @notBuiltYet.
  ///
  /// In en, this message translates to:
  /// **'This module is not built yet.'**
  String get notBuiltYet;

  /// No description provided for @createWorkspaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your workspace'**
  String get createWorkspaceTitle;

  /// No description provided for @createWorkspaceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A workspace holds your accounts, farm, and land records. You can invite others to it later.'**
  String get createWorkspaceSubtitle;

  /// No description provided for @createWorkspaceNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Workspace name'**
  String get createWorkspaceNameLabel;

  /// No description provided for @createWorkspaceButton.
  ///
  /// In en, this message translates to:
  /// **'Create workspace'**
  String get createWorkspaceButton;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @enable.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get enable;

  /// No description provided for @disable.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get disable;

  /// No description provided for @revoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get revoke;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Goat & Agriculture Manager'**
  String get appSubtitle;

  /// No description provided for @roleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get roleOwner;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @roleManager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get roleManager;

  /// No description provided for @roleAccountant.
  ///
  /// In en, this message translates to:
  /// **'Accountant'**
  String get roleAccountant;

  /// No description provided for @roleStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get roleStaff;

  /// No description provided for @roleViewer.
  ///
  /// In en, this message translates to:
  /// **'Viewer'**
  String get roleViewer;

  /// No description provided for @roleSuperAdmin.
  ///
  /// In en, this message translates to:
  /// **'Super Admin'**
  String get roleSuperAdmin;

  /// No description provided for @searchWorkspaceSuffix.
  ///
  /// In en, this message translates to:
  /// **'workspace'**
  String get searchWorkspaceSuffix;

  /// No description provided for @renameWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Rename workspace'**
  String get renameWorkspace;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @couldNotRenameWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Could not rename the workspace.'**
  String get couldNotRenameWorkspace;

  /// No description provided for @switchWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Switch workspace'**
  String get switchWorkspace;

  /// No description provided for @syncOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection right now. These will send automatically once you are back online.'**
  String get syncOffline;

  /// No description provided for @syncOfflinePending.
  ///
  /// In en, this message translates to:
  /// **'Offline · {count} pending'**
  String syncOfflinePending(int count);

  /// No description provided for @syncNeedAttention.
  ///
  /// In en, this message translates to:
  /// **'{count} need attention'**
  String syncNeedAttention(int count);

  /// No description provided for @syncSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing {count}…'**
  String syncSyncing(int count);

  /// No description provided for @syncPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Pending sync'**
  String get syncPendingTitle;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncNoConnection.
  ///
  /// In en, this message translates to:
  /// **'No connection right now. These will send automatically once you are back online.'**
  String get syncNoConnection;

  /// No description provided for @syncNothingPending.
  ///
  /// In en, this message translates to:
  /// **'Nothing pending — everything is synced.'**
  String get syncNothingPending;

  /// No description provided for @syncRetryNow.
  ///
  /// In en, this message translates to:
  /// **'Retry now'**
  String get syncRetryNow;

  /// No description provided for @syncDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get syncDiscard;

  /// No description provided for @testModeBanner.
  ///
  /// In en, this message translates to:
  /// **'TEST MODE — login skipped. Never ship this build for real use.'**
  String get testModeBanner;

  /// No description provided for @confidentialFooter.
  ///
  /// In en, this message translates to:
  /// **'{name} · CONFIDENTIAL · INTERNAL USE ONLY'**
  String confidentialFooter(String name);

  /// No description provided for @bottomHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get bottomHome;

  /// No description provided for @bottomGoats.
  ///
  /// In en, this message translates to:
  /// **'Goats'**
  String get bottomGoats;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @timeJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get timeJustNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String timeMinutesAgo(int count);

  /// No description provided for @timeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} h ago'**
  String timeHoursAgo(int count);

  /// No description provided for @timeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} d ago'**
  String timeDaysAgo(int count);

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetails;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @kpiTotalGoats.
  ///
  /// In en, this message translates to:
  /// **'Total Goats'**
  String get kpiTotalGoats;

  /// No description provided for @kpiHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy: {count}'**
  String kpiHealthy(int count);

  /// No description provided for @kpiNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'Attention: {count}'**
  String kpiNeedsAttention(int count);

  /// No description provided for @kpiGrowing.
  ///
  /// In en, this message translates to:
  /// **'Growing'**
  String get kpiGrowing;

  /// No description provided for @kpiTotalIncome.
  ///
  /// In en, this message translates to:
  /// **'Total Income'**
  String get kpiTotalIncome;

  /// No description provided for @kpiTotalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Total Expenses'**
  String get kpiTotalExpenses;

  /// No description provided for @footerRights.
  ///
  /// In en, this message translates to:
  /// **'{name} © {year}. All rights reserved.'**
  String footerRights(String name, int year);

  /// No description provided for @footerTagline.
  ///
  /// In en, this message translates to:
  /// **'Secure • Reliable • Professional'**
  String get footerTagline;

  /// No description provided for @summaryHouseholdNet.
  ///
  /// In en, this message translates to:
  /// **'{amount} net'**
  String summaryHouseholdNet(String amount);

  /// No description provided for @summaryLandManagement.
  ///
  /// In en, this message translates to:
  /// **'Land Management'**
  String get summaryLandManagement;

  /// No description provided for @summaryPlots.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 plot} other{{count} plots}}'**
  String summaryPlots(int count);

  /// No description provided for @summaryMilkRecord.
  ///
  /// In en, this message translates to:
  /// **'Milk Record'**
  String get summaryMilkRecord;

  /// No description provided for @summaryLitersPerDay.
  ///
  /// In en, this message translates to:
  /// **'{value} L/Day'**
  String summaryLitersPerDay(String value);

  /// No description provided for @summaryOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get summaryOpen;

  /// No description provided for @summaryGrowing.
  ///
  /// In en, this message translates to:
  /// **'{count} growing'**
  String summaryGrowing(int count);

  /// No description provided for @qaNewIncome.
  ///
  /// In en, this message translates to:
  /// **'New Income'**
  String get qaNewIncome;

  /// No description provided for @qaNewExpense.
  ///
  /// In en, this message translates to:
  /// **'New Expense'**
  String get qaNewExpense;

  /// No description provided for @qaAddGoat.
  ///
  /// In en, this message translates to:
  /// **'Add Goat'**
  String get qaAddGoat;

  /// No description provided for @qaAddCrop.
  ///
  /// In en, this message translates to:
  /// **'Add Crop'**
  String get qaAddCrop;

  /// No description provided for @qaScanDocument.
  ///
  /// In en, this message translates to:
  /// **'Scan Document'**
  String get qaScanDocument;

  /// No description provided for @qaInviteMember.
  ///
  /// In en, this message translates to:
  /// **'Invite Member'**
  String get qaInviteMember;

  /// No description provided for @qaBackupNow.
  ///
  /// In en, this message translates to:
  /// **'Backup Now'**
  String get qaBackupNow;

  /// No description provided for @backupCompleted.
  ///
  /// In en, this message translates to:
  /// **'Backup completed.'**
  String get backupCompleted;

  /// No description provided for @couldNotBackUp.
  ///
  /// In en, this message translates to:
  /// **'Could not back up right now.'**
  String get couldNotBackUp;

  /// No description provided for @couldNotLoadNotifications.
  ///
  /// In en, this message translates to:
  /// **'Could not load notifications.'**
  String get couldNotLoadNotifications;

  /// No description provided for @noUnreadNotifications.
  ///
  /// In en, this message translates to:
  /// **'No unread notifications.'**
  String get noUnreadNotifications;

  /// No description provided for @couldNotLoadMilkRecords.
  ///
  /// In en, this message translates to:
  /// **'Could not load milk records.'**
  String get couldNotLoadMilkRecords;

  /// No description provided for @noMilkRecords30d.
  ///
  /// In en, this message translates to:
  /// **'No milk records yet in the last 30 days.'**
  String get noMilkRecords30d;

  /// No description provided for @litersValue.
  ///
  /// In en, this message translates to:
  /// **'{value} L'**
  String litersValue(String value);

  /// No description provided for @milkAvgPerDay.
  ///
  /// In en, this message translates to:
  /// **'Avg / day'**
  String get milkAvgPerDay;

  /// No description provided for @milkTotal30d.
  ///
  /// In en, this message translates to:
  /// **'Total (30d)'**
  String get milkTotal30d;

  /// No description provided for @topExpensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Top Expenses'**
  String get topExpensesTitle;

  /// No description provided for @couldNotLoadExpenses.
  ///
  /// In en, this message translates to:
  /// **'Could not load expenses.'**
  String get couldNotLoadExpenses;

  /// No description provided for @noExpensesPeriod.
  ///
  /// In en, this message translates to:
  /// **'No expenses recorded this period.'**
  String get noExpensesPeriod;

  /// No description provided for @couldNotLoadFarmData.
  ///
  /// In en, this message translates to:
  /// **'Could not load farm data.'**
  String get couldNotLoadFarmData;

  /// No description provided for @gfStatTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get gfStatTotal;

  /// No description provided for @gfStatHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get gfStatHealthy;

  /// No description provided for @gfStatAttention.
  ///
  /// In en, this message translates to:
  /// **'Attention'**
  String get gfStatAttention;

  /// No description provided for @gfStatBirths.
  ///
  /// In en, this message translates to:
  /// **'Births (Month)'**
  String get gfStatBirths;

  /// No description provided for @gfNothingDue.
  ///
  /// In en, this message translates to:
  /// **'Nothing due in the next 30 days.'**
  String get gfNothingDue;

  /// No description provided for @gfKiddingTask.
  ///
  /// In en, this message translates to:
  /// **'Kidding · {dam}'**
  String gfKiddingTask(String dam);

  /// No description provided for @wTitle.
  ///
  /// In en, this message translates to:
  /// **'Weather Forecast'**
  String get wTitle;

  /// No description provided for @wSetFarmLocation.
  ///
  /// In en, this message translates to:
  /// **'Set farm location'**
  String get wSetFarmLocation;

  /// No description provided for @wCityCountry.
  ///
  /// In en, this message translates to:
  /// **'City, country'**
  String get wCityCountry;

  /// No description provided for @wLocationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Lahore, Pakistan'**
  String get wLocationHint;

  /// No description provided for @wSetLocation.
  ///
  /// In en, this message translates to:
  /// **'Set location'**
  String get wSetLocation;

  /// No description provided for @wCouldNotSet.
  ///
  /// In en, this message translates to:
  /// **'Could not set that location.'**
  String get wCouldNotSet;

  /// No description provided for @wCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load the weather.'**
  String get wCouldNotLoad;

  /// No description provided for @wNoLocation.
  ///
  /// In en, this message translates to:
  /// **'No location set yet.'**
  String get wNoLocation;

  /// No description provided for @wHumidity.
  ///
  /// In en, this message translates to:
  /// **'{condition} · {percent}% humidity'**
  String wHumidity(String condition, int percent);

  /// No description provided for @wTaglineStorm.
  ///
  /// In en, this message translates to:
  /// **'Severe weather — secure the herd and shelter'**
  String get wTaglineStorm;

  /// No description provided for @wTaglineRain.
  ///
  /// In en, this message translates to:
  /// **'Rain expected — plan indoor work'**
  String get wTaglineRain;

  /// No description provided for @wTaglineHot.
  ///
  /// In en, this message translates to:
  /// **'Very hot — ensure shade and water for the herd'**
  String get wTaglineHot;

  /// No description provided for @wTaglineGood.
  ///
  /// In en, this message translates to:
  /// **'Good weather for farming'**
  String get wTaglineGood;

  /// No description provided for @wxClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get wxClear;

  /// No description provided for @wxMostlyClear.
  ///
  /// In en, this message translates to:
  /// **'Mostly clear'**
  String get wxMostlyClear;

  /// No description provided for @wxPartlyCloudy.
  ///
  /// In en, this message translates to:
  /// **'Partly cloudy'**
  String get wxPartlyCloudy;

  /// No description provided for @wxOvercast.
  ///
  /// In en, this message translates to:
  /// **'Overcast'**
  String get wxOvercast;

  /// No description provided for @wxFog.
  ///
  /// In en, this message translates to:
  /// **'Fog'**
  String get wxFog;

  /// No description provided for @wxLightDrizzle.
  ///
  /// In en, this message translates to:
  /// **'Light drizzle'**
  String get wxLightDrizzle;

  /// No description provided for @wxDrizzle.
  ///
  /// In en, this message translates to:
  /// **'Drizzle'**
  String get wxDrizzle;

  /// No description provided for @wxDenseDrizzle.
  ///
  /// In en, this message translates to:
  /// **'Dense drizzle'**
  String get wxDenseDrizzle;

  /// No description provided for @wxLightRain.
  ///
  /// In en, this message translates to:
  /// **'Light rain'**
  String get wxLightRain;

  /// No description provided for @wxRain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get wxRain;

  /// No description provided for @wxHeavyRain.
  ///
  /// In en, this message translates to:
  /// **'Heavy rain'**
  String get wxHeavyRain;

  /// No description provided for @wxLightSnow.
  ///
  /// In en, this message translates to:
  /// **'Light snow'**
  String get wxLightSnow;

  /// No description provided for @wxSnow.
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get wxSnow;

  /// No description provided for @wxHeavySnow.
  ///
  /// In en, this message translates to:
  /// **'Heavy snow'**
  String get wxHeavySnow;

  /// No description provided for @wxRainShowers.
  ///
  /// In en, this message translates to:
  /// **'Rain showers'**
  String get wxRainShowers;

  /// No description provided for @wxViolentShowers.
  ///
  /// In en, this message translates to:
  /// **'Violent showers'**
  String get wxViolentShowers;

  /// No description provided for @wxThunderstorm.
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm'**
  String get wxThunderstorm;

  /// No description provided for @wxThunderstormHail.
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm with hail'**
  String get wxThunderstormHail;

  /// No description provided for @wxUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get wxUnknown;

  /// No description provided for @financialOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Financial Overview'**
  String get financialOverviewTitle;

  /// No description provided for @periodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get periodThisMonth;

  /// No description provided for @periodLast3Months.
  ///
  /// In en, this message translates to:
  /// **'Last 3 months'**
  String get periodLast3Months;

  /// No description provided for @periodThisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get periodThisYear;

  /// No description provided for @couldNotLoadFinancialReport.
  ///
  /// In en, this message translates to:
  /// **'Could not load the financial report.'**
  String get couldNotLoadFinancialReport;

  /// No description provided for @noActivityPeriod.
  ///
  /// In en, this message translates to:
  /// **'No activity in this period yet.'**
  String get noActivityPeriod;

  /// No description provided for @legendIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get legendIncome;

  /// No description provided for @legendExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get legendExpenses;

  /// No description provided for @legendProfit.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get legendProfit;

  /// No description provided for @tipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get tipsTitle;

  /// No description provided for @tipBiggestExpense.
  ///
  /// In en, this message translates to:
  /// **'Biggest expense'**
  String get tipBiggestExpense;

  /// No description provided for @tipBiggestExpenseDetail.
  ///
  /// In en, this message translates to:
  /// **'{name} is your largest expense category this period.'**
  String tipBiggestExpenseDetail(String name);

  /// No description provided for @tipBiggestIncome.
  ///
  /// In en, this message translates to:
  /// **'Biggest income source'**
  String get tipBiggestIncome;

  /// No description provided for @tipBiggestIncomeDetail.
  ///
  /// In en, this message translates to:
  /// **'{name} is your largest income source this period.'**
  String tipBiggestIncomeDetail(String name);

  /// No description provided for @tipExpensesUp.
  ///
  /// In en, this message translates to:
  /// **'Expenses increased'**
  String get tipExpensesUp;

  /// No description provided for @tipExpensesUpDetail.
  ///
  /// In en, this message translates to:
  /// **'Expenses increased {percent}% vs last month.'**
  String tipExpensesUpDetail(String percent);

  /// No description provided for @tipExpensesDown.
  ///
  /// In en, this message translates to:
  /// **'Expenses decreased'**
  String get tipExpensesDown;

  /// No description provided for @tipExpensesDownDetail.
  ///
  /// In en, this message translates to:
  /// **'Expenses decreased {percent}% vs last month.'**
  String tipExpensesDownDetail(String percent);

  /// No description provided for @tipIncomeUp.
  ///
  /// In en, this message translates to:
  /// **'Income increased'**
  String get tipIncomeUp;

  /// No description provided for @tipIncomeUpDetail.
  ///
  /// In en, this message translates to:
  /// **'Income increased {percent}% vs last month.'**
  String tipIncomeUpDetail(String percent);

  /// No description provided for @tipIncomeDown.
  ///
  /// In en, this message translates to:
  /// **'Income decreased'**
  String get tipIncomeDown;

  /// No description provided for @tipIncomeDownDetail.
  ///
  /// In en, this message translates to:
  /// **'Income decreased {percent}% vs last month.'**
  String tipIncomeDownDetail(String percent);

  /// No description provided for @couldNotLoadCrops.
  ///
  /// In en, this message translates to:
  /// **'Could not load crops.'**
  String get couldNotLoadCrops;

  /// No description provided for @noCropsGrowing.
  ///
  /// In en, this message translates to:
  /// **'No crops growing right now.'**
  String get noCropsGrowing;

  /// No description provided for @agricultureGrowingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} crop(s) growing'**
  String agricultureGrowingCount(int count);

  /// No description provided for @unitSquareFoot.
  ///
  /// In en, this message translates to:
  /// **'sq ft'**
  String get unitSquareFoot;

  /// No description provided for @unitSquareMeter.
  ///
  /// In en, this message translates to:
  /// **'sq m'**
  String get unitSquareMeter;

  /// No description provided for @unitMarla.
  ///
  /// In en, this message translates to:
  /// **'Marla'**
  String get unitMarla;

  /// No description provided for @unitKanal.
  ///
  /// In en, this message translates to:
  /// **'Kanal'**
  String get unitKanal;

  /// No description provided for @unitAcre.
  ///
  /// In en, this message translates to:
  /// **'Acre'**
  String get unitAcre;

  /// No description provided for @unitHectare.
  ///
  /// In en, this message translates to:
  /// **'Hectare'**
  String get unitHectare;

  /// No description provided for @couldNotLoadInventory.
  ///
  /// In en, this message translates to:
  /// **'Could not load inventory.'**
  String get couldNotLoadInventory;

  /// No description provided for @allStockHealthy.
  ///
  /// In en, this message translates to:
  /// **'All stock levels are healthy.'**
  String get allStockHealthy;

  /// No description provided for @lowStockItemLow.
  ///
  /// In en, this message translates to:
  /// **'{name} low'**
  String lowStockItemLow(String name);

  /// No description provided for @lowStockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{quantity} {unit} left (threshold {threshold} {unit})'**
  String lowStockSubtitle(String quantity, String unit, String threshold);

  /// No description provided for @csNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Customers & Suppliers Notifications'**
  String get csNotificationsTitle;

  /// No description provided for @noContactActivity.
  ///
  /// In en, this message translates to:
  /// **'No new customer/supplier activity.'**
  String get noContactActivity;

  /// No description provided for @staffNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Staff Notifications'**
  String get staffNotificationsTitle;

  /// No description provided for @couldNotLoadTasks.
  ///
  /// In en, this message translates to:
  /// **'Could not load tasks.'**
  String get couldNotLoadTasks;

  /// No description provided for @noOpenTasks.
  ///
  /// In en, this message translates to:
  /// **'No open tasks.'**
  String get noOpenTasks;

  /// No description provided for @staffDueStatus.
  ///
  /// In en, this message translates to:
  /// **'Due {date} · {status}'**
  String staffDueStatus(String date, String status);

  /// No description provided for @taskStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get taskStatusPending;

  /// No description provided for @taskStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get taskStatusInProgress;

  /// No description provided for @taskStatusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get taskStatusDone;

  /// No description provided for @taskPriorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get taskPriorityLow;

  /// No description provided for @taskPriorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get taskPriorityMedium;

  /// No description provided for @taskPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get taskPriorityHigh;

  /// No description provided for @recentTransactionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent Transactions'**
  String get recentTransactionsTitle;

  /// No description provided for @couldNotLoadTransactions.
  ///
  /// In en, this message translates to:
  /// **'Could not load transactions.'**
  String get couldNotLoadTransactions;

  /// No description provided for @noTransactionsYet.
  ///
  /// In en, this message translates to:
  /// **'No transactions recorded yet.'**
  String get noTransactionsYet;

  /// No description provided for @colDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get colDate;

  /// No description provided for @colDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get colDescription;

  /// No description provided for @colAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get colAmount;

  /// No description provided for @etManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get etManual;

  /// No description provided for @etIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get etIncome;

  /// No description provided for @etExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get etExpense;

  /// No description provided for @etTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get etTransfer;

  /// No description provided for @etInvoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get etInvoice;

  /// No description provided for @etPaymentReceived.
  ///
  /// In en, this message translates to:
  /// **'Payment received'**
  String get etPaymentReceived;

  /// No description provided for @etPaymentMade.
  ///
  /// In en, this message translates to:
  /// **'Payment made'**
  String get etPaymentMade;

  /// No description provided for @etOpeningBalance.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get etOpeningBalance;

  /// No description provided for @etRecurring.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get etRecurring;

  /// No description provided for @topBusinessesTitle.
  ///
  /// In en, this message translates to:
  /// **'Top 3 Businesses — Latest International Updates'**
  String get topBusinessesTitle;

  /// No description provided for @topBusinessesShortTitle.
  ///
  /// In en, this message translates to:
  /// **'Top 3 Businesses'**
  String get topBusinessesShortTitle;

  /// No description provided for @couldNotLoadTips.
  ///
  /// In en, this message translates to:
  /// **'Could not load tips.'**
  String get couldNotLoadTips;

  /// No description provided for @noTipsYet.
  ///
  /// In en, this message translates to:
  /// **'No tips added yet.'**
  String get noTipsYet;

  /// No description provided for @readMore.
  ///
  /// In en, this message translates to:
  /// **'Read More'**
  String get readMore;

  /// No description provided for @catDairyFarm.
  ///
  /// In en, this message translates to:
  /// **'Dairy Farm'**
  String get catDairyFarm;

  /// No description provided for @layoutEditing.
  ///
  /// In en, this message translates to:
  /// **'Editing layout — drag widgets to rearrange'**
  String get layoutEditing;

  /// No description provided for @layoutHideShow.
  ///
  /// In en, this message translates to:
  /// **'Hide / Show'**
  String get layoutHideShow;

  /// No description provided for @layoutReset.
  ///
  /// In en, this message translates to:
  /// **'Reset Layout'**
  String get layoutReset;

  /// No description provided for @layoutSetDefault.
  ///
  /// In en, this message translates to:
  /// **'Set as Default'**
  String get layoutSetDefault;

  /// No description provided for @layoutSavedDefault.
  ///
  /// In en, this message translates to:
  /// **'Saved as the default layout for everyone.'**
  String get layoutSavedDefault;

  /// No description provided for @layoutHideShowTitle.
  ///
  /// In en, this message translates to:
  /// **'Hide / Show Widgets'**
  String get layoutHideShowTitle;

  /// No description provided for @couldNotLoadLayout.
  ///
  /// In en, this message translates to:
  /// **'Could not load your dashboard layout.'**
  String get couldNotLoadLayout;

  /// No description provided for @couldNotLoadWidgets.
  ///
  /// In en, this message translates to:
  /// **'Could not load widgets.'**
  String get couldNotLoadWidgets;

  /// No description provided for @layoutResize.
  ///
  /// In en, this message translates to:
  /// **'Resize'**
  String get layoutResize;

  /// No description provided for @layoutHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get layoutHide;

  /// No description provided for @layoutOptions.
  ///
  /// In en, this message translates to:
  /// **'{title} options'**
  String layoutOptions(String title);

  /// No description provided for @sizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get sizeSmall;

  /// No description provided for @sizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get sizeMedium;

  /// No description provided for @sizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get sizeLarge;

  /// No description provided for @sizeFullWidth.
  ///
  /// In en, this message translates to:
  /// **'Full width'**
  String get sizeFullWidth;

  /// No description provided for @calcError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get calcError;

  /// No description provided for @gfRecordMating.
  ///
  /// In en, this message translates to:
  /// **'Record mating'**
  String get gfRecordMating;

  /// No description provided for @gfAddAnimal.
  ///
  /// In en, this message translates to:
  /// **'Add animal'**
  String get gfAddAnimal;

  /// No description provided for @gfChooseSection.
  ///
  /// In en, this message translates to:
  /// **'Choose a section'**
  String get gfChooseSection;

  /// No description provided for @gfSectionHerd.
  ///
  /// In en, this message translates to:
  /// **'Herd'**
  String get gfSectionHerd;

  /// No description provided for @gfSectionBreeding.
  ///
  /// In en, this message translates to:
  /// **'Breeding'**
  String get gfSectionBreeding;

  /// No description provided for @gfSectionVaccinations.
  ///
  /// In en, this message translates to:
  /// **'Vaccinations'**
  String get gfSectionVaccinations;

  /// No description provided for @gfSectionTreatments.
  ///
  /// In en, this message translates to:
  /// **'Treatments'**
  String get gfSectionTreatments;

  /// No description provided for @gfSectionKidding.
  ///
  /// In en, this message translates to:
  /// **'Kidding Records'**
  String get gfSectionKidding;

  /// No description provided for @gfSectionDeworming.
  ///
  /// In en, this message translates to:
  /// **'Deworming'**
  String get gfSectionDeworming;

  /// No description provided for @gfSectionVetVisits.
  ///
  /// In en, this message translates to:
  /// **'Veterinary Visits'**
  String get gfSectionVetVisits;

  /// No description provided for @gfSectionMedications.
  ///
  /// In en, this message translates to:
  /// **'Medications'**
  String get gfSectionMedications;

  /// No description provided for @gfSectionKids.
  ///
  /// In en, this message translates to:
  /// **'Kids'**
  String get gfSectionKids;

  /// No description provided for @gfSectionNotes.
  ///
  /// In en, this message translates to:
  /// **'Important Notes'**
  String get gfSectionNotes;

  /// No description provided for @gfNoVaccinations.
  ///
  /// In en, this message translates to:
  /// **'No vaccinations recorded yet.'**
  String get gfNoVaccinations;

  /// No description provided for @gfNoTreatments.
  ///
  /// In en, this message translates to:
  /// **'No treatments recorded yet.'**
  String get gfNoTreatments;

  /// No description provided for @gfNoDeworming.
  ///
  /// In en, this message translates to:
  /// **'No deworming records yet.'**
  String get gfNoDeworming;

  /// No description provided for @gfNoVetVisits.
  ///
  /// In en, this message translates to:
  /// **'No veterinary visits recorded yet.'**
  String get gfNoVetVisits;

  /// No description provided for @gfNoMedications.
  ///
  /// In en, this message translates to:
  /// **'No medications recorded yet.'**
  String get gfNoMedications;

  /// No description provided for @gfCouldNotLoadRecords.
  ///
  /// In en, this message translates to:
  /// **'Could not load records.'**
  String get gfCouldNotLoadRecords;

  /// No description provided for @gfAddRecord.
  ///
  /// In en, this message translates to:
  /// **'Add record'**
  String get gfAddRecord;

  /// No description provided for @gfVet.
  ///
  /// In en, this message translates to:
  /// **'Vet: {name}'**
  String gfVet(String name);

  /// No description provided for @gfNextDue.
  ///
  /// In en, this message translates to:
  /// **'Next due {date} ({due})'**
  String gfNextDue(String date, String due);

  /// No description provided for @gfKiddedSummary.
  ///
  /// In en, this message translates to:
  /// **'Kidded {date} · {alive} alive of {born}'**
  String gfKiddedSummary(String date, int alive, int born);

  /// No description provided for @gfNoKiddings.
  ///
  /// In en, this message translates to:
  /// **'No kiddings recorded yet. Record a mating from the header above, then record the kidding once it happens.'**
  String get gfNoKiddings;

  /// No description provided for @gfCouldNotLoadKidding.
  ///
  /// In en, this message translates to:
  /// **'Could not load kidding records.'**
  String get gfCouldNotLoadKidding;

  /// No description provided for @gfNoKids.
  ///
  /// In en, this message translates to:
  /// **'No kids (under 6 months) on the farm right now.'**
  String get gfNoKids;

  /// No description provided for @gfCouldNotLoadHerd.
  ///
  /// In en, this message translates to:
  /// **'Could not load the herd.'**
  String get gfCouldNotLoadHerd;

  /// No description provided for @gfNoNotes.
  ///
  /// In en, this message translates to:
  /// **'No important notes yet. Add one from an animal profile.'**
  String get gfNoNotes;

  /// No description provided for @gfCouldNotLoadNotes.
  ///
  /// In en, this message translates to:
  /// **'Could not load notes.'**
  String get gfCouldNotLoadNotes;

  /// No description provided for @gfActiveAnimals.
  ///
  /// In en, this message translates to:
  /// **'Active animals'**
  String get gfActiveAnimals;

  /// No description provided for @gfFemalesMales.
  ///
  /// In en, this message translates to:
  /// **'{f} F · {m} M'**
  String gfFemalesMales(int f, int m);

  /// No description provided for @gfNeedAttention.
  ///
  /// In en, this message translates to:
  /// **'Need attention'**
  String get gfNeedAttention;

  /// No description provided for @gfHealthyCount.
  ///
  /// In en, this message translates to:
  /// **'{count} healthy'**
  String gfHealthyCount(int count);

  /// No description provided for @gfPregnant.
  ///
  /// In en, this message translates to:
  /// **'Pregnant'**
  String get gfPregnant;

  /// No description provided for @gfDueIn30.
  ///
  /// In en, this message translates to:
  /// **'{count} due in 30 days'**
  String gfDueIn30(int count);

  /// No description provided for @gfHealthTasks.
  ///
  /// In en, this message translates to:
  /// **'Health tasks'**
  String get gfHealthTasks;

  /// No description provided for @gfOverdueCount.
  ///
  /// In en, this message translates to:
  /// **'{count} overdue'**
  String gfOverdueCount(int count);

  /// No description provided for @gfCouldNotLoadOverview.
  ///
  /// In en, this message translates to:
  /// **'Could not load the farm overview.'**
  String get gfCouldNotLoadOverview;

  /// No description provided for @gfSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search tag, name, breed'**
  String get gfSearchHint;

  /// No description provided for @gfFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get gfFilterActive;

  /// No description provided for @gfFilterSold.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get gfFilterSold;

  /// No description provided for @gfFilterDeceased.
  ///
  /// In en, this message translates to:
  /// **'Deceased'**
  String get gfFilterDeceased;

  /// No description provided for @gfFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get gfFilterAll;

  /// No description provided for @gfNoAnimalsYet.
  ///
  /// In en, this message translates to:
  /// **'No animals yet. Add your first animal.'**
  String get gfNoAnimalsYet;

  /// No description provided for @gfNoAnimalsMatch.
  ///
  /// In en, this message translates to:
  /// **'No animals match.'**
  String get gfNoAnimalsMatch;

  /// No description provided for @gfCouldNotLoadAnimals.
  ///
  /// In en, this message translates to:
  /// **'Could not load animals.'**
  String get gfCouldNotLoadAnimals;

  /// No description provided for @kgValue.
  ///
  /// In en, this message translates to:
  /// **'{value} kg'**
  String kgValue(String value);

  /// No description provided for @gfNoMatings.
  ///
  /// In en, this message translates to:
  /// **'No mating records yet.'**
  String get gfNoMatings;

  /// No description provided for @gfCouldNotLoadBreeding.
  ///
  /// In en, this message translates to:
  /// **'Could not load breeding records.'**
  String get gfCouldNotLoadBreeding;

  /// No description provided for @gfBreedingTitle.
  ///
  /// In en, this message translates to:
  /// **'{dam} · {status}'**
  String gfBreedingTitle(String dam, String status);

  /// No description provided for @gfMatedSummary.
  ///
  /// In en, this message translates to:
  /// **'Mated {date} with {sire} · due {date2}{due}'**
  String gfMatedSummary(String date, String sire, String date2, String due);

  /// No description provided for @gfUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get gfUpdate;

  /// No description provided for @gfConfirmPregnant.
  ///
  /// In en, this message translates to:
  /// **'Confirm pregnant'**
  String get gfConfirmPregnant;

  /// No description provided for @gfNotPregnant.
  ///
  /// In en, this message translates to:
  /// **'Not pregnant'**
  String get gfNotPregnant;

  /// No description provided for @gfRecordKidding.
  ///
  /// In en, this message translates to:
  /// **'Record kidding'**
  String get gfRecordKidding;

  /// No description provided for @gfAborted.
  ///
  /// In en, this message translates to:
  /// **'Aborted'**
  String get gfAborted;

  /// No description provided for @gfCouldNotUpdateRecord.
  ///
  /// In en, this message translates to:
  /// **'Could not update the record.'**
  String get gfCouldNotUpdateRecord;

  /// No description provided for @hrCheckup.
  ///
  /// In en, this message translates to:
  /// **'Checkup'**
  String get hrCheckup;

  /// No description provided for @hrIllness.
  ///
  /// In en, this message translates to:
  /// **'Illness'**
  String get hrIllness;

  /// No description provided for @hrTreatment.
  ///
  /// In en, this message translates to:
  /// **'Treatment'**
  String get hrTreatment;

  /// No description provided for @hrVaccination.
  ///
  /// In en, this message translates to:
  /// **'Vaccination'**
  String get hrVaccination;

  /// No description provided for @hrDeworming.
  ///
  /// In en, this message translates to:
  /// **'Deworming'**
  String get hrDeworming;

  /// No description provided for @hrMedication.
  ///
  /// In en, this message translates to:
  /// **'Medication'**
  String get hrMedication;

  /// No description provided for @hrInjury.
  ///
  /// In en, this message translates to:
  /// **'Injury'**
  String get hrInjury;

  /// No description provided for @hrOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get hrOther;

  /// No description provided for @sexMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get sexMale;

  /// No description provided for @sexFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get sexFemale;

  /// No description provided for @hsHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get hsHealthy;

  /// No description provided for @hsSick.
  ///
  /// In en, this message translates to:
  /// **'Sick'**
  String get hsSick;

  /// No description provided for @hsUnderTreatment.
  ///
  /// In en, this message translates to:
  /// **'Under treatment'**
  String get hsUnderTreatment;

  /// No description provided for @hsQuarantined.
  ///
  /// In en, this message translates to:
  /// **'Quarantined'**
  String get hsQuarantined;

  /// No description provided for @asActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get asActive;

  /// No description provided for @asSold.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get asSold;

  /// No description provided for @asDeceased.
  ///
  /// In en, this message translates to:
  /// **'Deceased'**
  String get asDeceased;

  /// No description provided for @bsMated.
  ///
  /// In en, this message translates to:
  /// **'Mated'**
  String get bsMated;

  /// No description provided for @bsPregnant.
  ///
  /// In en, this message translates to:
  /// **'Pregnant'**
  String get bsPregnant;

  /// No description provided for @bsNotPregnant.
  ///
  /// In en, this message translates to:
  /// **'Not pregnant'**
  String get bsNotPregnant;

  /// No description provided for @bsKidded.
  ///
  /// In en, this message translates to:
  /// **'Kidded'**
  String get bsKidded;

  /// No description provided for @bsAborted.
  ///
  /// In en, this message translates to:
  /// **'Aborted'**
  String get bsAborted;

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get dueToday;

  /// No description provided for @dueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'tomorrow'**
  String get dueTomorrow;

  /// No description provided for @dueOverdue1.
  ///
  /// In en, this message translates to:
  /// **'1 day overdue'**
  String get dueOverdue1;

  /// No description provided for @dueInDays.
  ///
  /// In en, this message translates to:
  /// **'in {count} days'**
  String dueInDays(int count);

  /// No description provided for @dueOverdueDays.
  ///
  /// In en, this message translates to:
  /// **'{count} days overdue'**
  String dueOverdueDays(int count);

  /// No description provided for @ageDays.
  ///
  /// In en, this message translates to:
  /// **'{count}d'**
  String ageDays(int count);

  /// No description provided for @ageMonths.
  ///
  /// In en, this message translates to:
  /// **'{count}m'**
  String ageMonths(int count);

  /// No description provided for @ageYears.
  ///
  /// In en, this message translates to:
  /// **'{count}y'**
  String ageYears(int count);

  /// No description provided for @ageYearsMonths.
  ///
  /// In en, this message translates to:
  /// **'{years}y {months}m'**
  String ageYearsMonths(int years, int months);

  /// No description provided for @acctCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get acctCash;

  /// No description provided for @acctBank.
  ///
  /// In en, this message translates to:
  /// **'Bank Account'**
  String get acctBank;

  /// No description provided for @acctReceivable.
  ///
  /// In en, this message translates to:
  /// **'Accounts Receivable'**
  String get acctReceivable;

  /// No description provided for @acctPayable.
  ///
  /// In en, this message translates to:
  /// **'Accounts Payable'**
  String get acctPayable;

  /// No description provided for @acctOwnersEquity.
  ///
  /// In en, this message translates to:
  /// **'Owner\'s Equity'**
  String get acctOwnersEquity;

  /// No description provided for @acctSalesIncome.
  ///
  /// In en, this message translates to:
  /// **'Sales Income'**
  String get acctSalesIncome;

  /// No description provided for @acctGeneralExpense.
  ///
  /// In en, this message translates to:
  /// **'General Expense'**
  String get acctGeneralExpense;

  /// No description provided for @calcClear.
  ///
  /// In en, this message translates to:
  /// **'C'**
  String get calcClear;

  /// No description provided for @bellUnread.
  ///
  /// In en, this message translates to:
  /// **'{count} unread notifications'**
  String bellUnread(int count);

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @allCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'You are all caught up.'**
  String get allCaughtUp;

  /// No description provided for @ntHealthDueTitle.
  ///
  /// In en, this message translates to:
  /// **'{type} due: {animal}'**
  String ntHealthDueTitle(String type, String animal);

  /// No description provided for @ntHealthDueBody.
  ///
  /// In en, this message translates to:
  /// **'{description} — due {date}.'**
  String ntHealthDueBody(String description, String date);

  /// No description provided for @ntHealthOverdueTitle.
  ///
  /// In en, this message translates to:
  /// **'{type} overdue: {animal}'**
  String ntHealthOverdueTitle(String type, String animal);

  /// No description provided for @ntKiddingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Kidding expected soon: {dam}'**
  String ntKiddingSoonTitle(String dam);

  /// No description provided for @ntKiddingOverdueTitle.
  ///
  /// In en, this message translates to:
  /// **'Kidding overdue: {dam}'**
  String ntKiddingOverdueTitle(String dam);

  /// No description provided for @ntKiddingBody.
  ///
  /// In en, this message translates to:
  /// **'Expected kidding date {date}.'**
  String ntKiddingBody(String date);

  /// No description provided for @ntLeaseSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Lease ending soon: {parcel}'**
  String ntLeaseSoonTitle(String parcel);

  /// No description provided for @ntLeaseEndedTitle.
  ///
  /// In en, this message translates to:
  /// **'Lease ended: {parcel}'**
  String ntLeaseEndedTitle(String parcel);

  /// No description provided for @ntLeaseBody.
  ///
  /// In en, this message translates to:
  /// **'Lease end date {date}. Renew it or mark the land \"lease ended\".'**
  String ntLeaseBody(String date);

  /// No description provided for @ntTaskOverdueTitle.
  ///
  /// In en, this message translates to:
  /// **'Task overdue: {task}'**
  String ntTaskOverdueTitle(String task);

  /// No description provided for @ntTaskOverdueBody.
  ///
  /// In en, this message translates to:
  /// **'Assigned to {assignee}, was due {date}.'**
  String ntTaskOverdueBody(String assignee, String date);

  /// No description provided for @ntDeliveryLateTitle.
  ///
  /// In en, this message translates to:
  /// **'Delivery late: {contact}'**
  String ntDeliveryLateTitle(String contact);

  /// No description provided for @ntDeliveryLateBody.
  ///
  /// In en, this message translates to:
  /// **'Expected {date}.'**
  String ntDeliveryLateBody(String date);

  /// No description provided for @ntApprovalTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction awaiting approval'**
  String get ntApprovalTitle;

  /// No description provided for @ntApprovalBody.
  ///
  /// In en, this message translates to:
  /// **'{what} needs an owner or admin to approve or reject it.'**
  String ntApprovalBody(String what);

  /// No description provided for @ntTaskAssignedTitle.
  ///
  /// In en, this message translates to:
  /// **'New task assigned: {task}'**
  String ntTaskAssignedTitle(String task);

  /// No description provided for @ntTaskAssignedBody.
  ///
  /// In en, this message translates to:
  /// **'Due {date} — {priority} priority.'**
  String ntTaskAssignedBody(String date, String priority);

  /// No description provided for @ntTaskDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Task done by {assignee}'**
  String ntTaskDoneTitle(String assignee);

  /// No description provided for @ntContactAddedCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'New customer added: {name}'**
  String ntContactAddedCustomerTitle(String name);

  /// No description provided for @ntContactAddedCustomerBody.
  ///
  /// In en, this message translates to:
  /// **'Customer \"{name}\" was added to the directory.'**
  String ntContactAddedCustomerBody(String name);

  /// No description provided for @ntContactAddedSupplierTitle.
  ///
  /// In en, this message translates to:
  /// **'New supplier added: {name}'**
  String ntContactAddedSupplierTitle(String name);

  /// No description provided for @ntContactAddedSupplierBody.
  ///
  /// In en, this message translates to:
  /// **'Supplier \"{name}\" was added to the directory.'**
  String ntContactAddedSupplierBody(String name);

  /// No description provided for @ntPaymentReceivedTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment received from {name}'**
  String ntPaymentReceivedTitle(String name);

  /// No description provided for @ntPaymentReceivedBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} received.'**
  String ntPaymentReceivedBody(String amount);

  /// No description provided for @ntBackupCopyFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup copy failed'**
  String get ntBackupCopyFailedTitle;

  /// No description provided for @ntBackupCopyFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Not copied to {failed} of {total} places'**
  String ntBackupCopyFailedBody(int failed, int total);

  /// No description provided for @ntBackupRestoredTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get ntBackupRestoredTitle;

  /// No description provided for @ntBackupRestoredBody.
  ///
  /// In en, this message translates to:
  /// **'\"{workspace}\" was created from the backup of {date}. Your original workspace was not changed.'**
  String ntBackupRestoredBody(String workspace, String date);

  /// No description provided for @evAsset.
  ///
  /// In en, this message translates to:
  /// **'Asset'**
  String get evAsset;

  /// No description provided for @evLiability.
  ///
  /// In en, this message translates to:
  /// **'Liability'**
  String get evLiability;

  /// No description provided for @evEquity.
  ///
  /// In en, this message translates to:
  /// **'Equity'**
  String get evEquity;

  /// No description provided for @evCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get evCash;

  /// No description provided for @evBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get evBank;

  /// No description provided for @evReceivable.
  ///
  /// In en, this message translates to:
  /// **'Receivable'**
  String get evReceivable;

  /// No description provided for @evPayable.
  ///
  /// In en, this message translates to:
  /// **'Payable'**
  String get evPayable;

  /// No description provided for @evGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get evGeneral;

  /// No description provided for @evCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get evCustomer;

  /// No description provided for @evSupplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get evSupplier;

  /// No description provided for @evBoth.
  ///
  /// In en, this message translates to:
  /// **'Customer & supplier'**
  String get evBoth;

  /// No description provided for @evDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get evDelivered;

  /// No description provided for @evPosted.
  ///
  /// In en, this message translates to:
  /// **'Posted'**
  String get evPosted;

  /// No description provided for @evPendingApproval.
  ///
  /// In en, this message translates to:
  /// **'Awaiting approval'**
  String get evPendingApproval;

  /// No description provided for @evRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get evRejected;

  /// No description provided for @evDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get evDraft;

  /// No description provided for @evIssued.
  ///
  /// In en, this message translates to:
  /// **'Issued'**
  String get evIssued;

  /// No description provided for @evPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get evPaid;

  /// No description provided for @evDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get evDaily;

  /// No description provided for @evWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get evWeekly;

  /// No description provided for @evMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get evMonthly;

  /// No description provided for @evYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get evYearly;

  /// No description provided for @evBornOnFarm.
  ///
  /// In en, this message translates to:
  /// **'Born on farm'**
  String get evBornOnFarm;

  /// No description provided for @evPurchased.
  ///
  /// In en, this message translates to:
  /// **'Purchased'**
  String get evPurchased;

  /// No description provided for @evGifted.
  ///
  /// In en, this message translates to:
  /// **'Gifted'**
  String get evGifted;

  /// No description provided for @evNatural.
  ///
  /// In en, this message translates to:
  /// **'Natural'**
  String get evNatural;

  /// No description provided for @evArtificialInsemination.
  ///
  /// In en, this message translates to:
  /// **'Artificial insemination'**
  String get evArtificialInsemination;

  /// No description provided for @evSpeciesGoat.
  ///
  /// In en, this message translates to:
  /// **'Goat'**
  String get evSpeciesGoat;

  /// No description provided for @evOwned.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get evOwned;

  /// No description provided for @evLeasedIn.
  ///
  /// In en, this message translates to:
  /// **'Leased in'**
  String get evLeasedIn;

  /// No description provided for @evLeasedOut.
  ///
  /// In en, this message translates to:
  /// **'Leased out'**
  String get evLeasedOut;

  /// No description provided for @evRentedOut.
  ///
  /// In en, this message translates to:
  /// **'Rented out'**
  String get evRentedOut;

  /// No description provided for @evLeaseEnded.
  ///
  /// In en, this message translates to:
  /// **'Lease ended'**
  String get evLeaseEnded;

  /// No description provided for @evAnimal.
  ///
  /// In en, this message translates to:
  /// **'Animal'**
  String get evAnimal;

  /// No description provided for @evLand.
  ///
  /// In en, this message translates to:
  /// **'Land'**
  String get evLand;

  /// No description provided for @evTransaction.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get evTransaction;

  /// No description provided for @evContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get evContact;

  /// No description provided for @evHousehold.
  ///
  /// In en, this message translates to:
  /// **'Household'**
  String get evHousehold;

  /// No description provided for @evPlanted.
  ///
  /// In en, this message translates to:
  /// **'Planted'**
  String get evPlanted;

  /// No description provided for @evHarvested.
  ///
  /// In en, this message translates to:
  /// **'Harvested'**
  String get evHarvested;

  /// No description provided for @evFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get evFailed;

  /// No description provided for @evSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get evSent;

  /// No description provided for @evSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get evSkipped;

  /// No description provided for @evPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get evPending;

  /// No description provided for @evScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get evScheduled;

  /// No description provided for @evRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get evRunning;

  /// No description provided for @evCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get evCompleted;

  /// No description provided for @evAiText.
  ///
  /// In en, this message translates to:
  /// **'From typed text'**
  String get evAiText;

  /// No description provided for @evAiReceipt.
  ///
  /// In en, this message translates to:
  /// **'From a receipt photo'**
  String get evAiReceipt;

  /// No description provided for @evWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'From WhatsApp'**
  String get evWhatsapp;

  /// No description provided for @evAnimalHealth.
  ///
  /// In en, this message translates to:
  /// **'Animal health'**
  String get evAnimalHealth;

  /// No description provided for @evAnimalWeight.
  ///
  /// In en, this message translates to:
  /// **'Animal weight'**
  String get evAnimalWeight;

  /// No description provided for @evApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get evApproved;

  /// No description provided for @evInbound.
  ///
  /// In en, this message translates to:
  /// **'Inbound'**
  String get evInbound;

  /// No description provided for @evOutbound.
  ///
  /// In en, this message translates to:
  /// **'Outbound'**
  String get evOutbound;

  /// No description provided for @evReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get evReceived;

  /// No description provided for @evProcessed.
  ///
  /// In en, this message translates to:
  /// **'Processed'**
  String get evProcessed;

  /// No description provided for @evIgnored.
  ///
  /// In en, this message translates to:
  /// **'Ignored'**
  String get evIgnored;

  /// No description provided for @evUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get evUser;

  /// No description provided for @ncFarmHealth.
  ///
  /// In en, this message translates to:
  /// **'Animal health reminders'**
  String get ncFarmHealth;

  /// No description provided for @ncFarmBreeding.
  ///
  /// In en, this message translates to:
  /// **'Kidding reminders'**
  String get ncFarmBreeding;

  /// No description provided for @ncLandLease.
  ///
  /// In en, this message translates to:
  /// **'Lease reminders'**
  String get ncLandLease;

  /// No description provided for @ncApprovals.
  ///
  /// In en, this message translates to:
  /// **'Transactions awaiting approval'**
  String get ncApprovals;

  /// No description provided for @ncDrafts.
  ///
  /// In en, this message translates to:
  /// **'Drafts to review'**
  String get ncDrafts;

  /// No description provided for @ncBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup results'**
  String get ncBackup;

  /// No description provided for @ncAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get ncAnnouncement;

  /// No description provided for @ncStaffTask.
  ///
  /// In en, this message translates to:
  /// **'Staff task updates'**
  String get ncStaffTask;

  /// No description provided for @ncContactActivity.
  ///
  /// In en, this message translates to:
  /// **'Customer and supplier activity'**
  String get ncContactActivity;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get commonUpdate;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get commonNo;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @commonFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get commonFilter;

  /// No description provided for @commonExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get commonExport;

  /// No description provided for @commonPrint.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get commonPrint;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get commonSend;

  /// No description provided for @commonRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get commonRemove;

  /// No description provided for @commonDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get commonDownload;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get commonLoading;

  /// No description provided for @commonClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

  /// No description provided for @commonNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get commonNotSet;

  /// No description provided for @commonNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get commonNone;

  /// No description provided for @commonAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get commonAll;

  /// No description provided for @commonToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get commonToday;

  /// No description provided for @commonYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get commonYesterday;

  /// No description provided for @commonThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get commonThisWeek;

  /// No description provided for @commonThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get commonThisMonth;

  /// No description provided for @commonThisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get commonThisYear;

  /// No description provided for @commonNoData.
  ///
  /// In en, this message translates to:
  /// **'No data found.'**
  String get commonNoData;

  /// No description provided for @commonUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get commonUnknown;

  /// No description provided for @commonTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get commonTotal;

  /// No description provided for @commonNet.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get commonNet;

  /// No description provided for @commonStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get commonStatus;

  /// No description provided for @commonDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get commonDate;

  /// No description provided for @commonNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get commonNotes;

  /// No description provided for @commonName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get commonName;

  /// No description provided for @commonAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get commonAmount;

  /// No description provided for @commonActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get commonActions;

  /// No description provided for @commonDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get commonDetails;

  /// No description provided for @commonDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get commonDescription;

  /// No description provided for @commonType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get commonType;

  /// No description provided for @commonTags.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get commonTags;

  /// No description provided for @commonEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get commonEmail;

  /// No description provided for @commonPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get commonPhone;

  /// No description provided for @commonAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get commonAddress;

  /// No description provided for @couldNotSave.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Please try again.'**
  String get couldNotSave;

  /// No description provided for @errNoConnection.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check your connection.'**
  String get errNoConnection;

  /// No description provided for @errBadRequest.
  ///
  /// In en, this message translates to:
  /// **'Please check the values you entered.'**
  String get errBadRequest;

  /// No description provided for @errUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Please log in again.'**
  String get errUnauthorized;

  /// No description provided for @errForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to do this.'**
  String get errForbidden;

  /// No description provided for @errNotFound.
  ///
  /// In en, this message translates to:
  /// **'This record was not found.'**
  String get errNotFound;

  /// No description provided for @errConflict.
  ///
  /// In en, this message translates to:
  /// **'This clashes with an existing record, for example the same tag or code is already in use.'**
  String get errConflict;

  /// No description provided for @errPrecondition.
  ///
  /// In en, this message translates to:
  /// **'Someone else changed this record. Reload it and try again.'**
  String get errPrecondition;

  /// No description provided for @errTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment and try again.'**
  String get errTooMany;

  /// No description provided for @errServer.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on the server. Please try again.'**
  String get errServer;

  /// No description provided for @errRejected.
  ///
  /// In en, this message translates to:
  /// **'The server rejected this.'**
  String get errRejected;

  /// No description provided for @errOutboxRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Will retry automatically.'**
  String get errOutboxRetry;

  /// No description provided for @nsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get nsTitle;

  /// No description provided for @nsTabInbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get nsTabInbox;

  /// No description provided for @nsTabRules.
  ///
  /// In en, this message translates to:
  /// **'Automatic rules'**
  String get nsTabRules;

  /// No description provided for @nsTabDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery log'**
  String get nsTabDelivery;

  /// No description provided for @nsSendButton.
  ///
  /// In en, this message translates to:
  /// **'Send notification'**
  String get nsSendButton;

  /// No description provided for @nsUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get nsUnread;

  /// No description provided for @nsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get nsMarkAllRead;

  /// No description provided for @nsCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load notifications.'**
  String get nsCouldNotLoad;

  /// No description provided for @nsNoUnread.
  ///
  /// In en, this message translates to:
  /// **'No unread notifications.'**
  String get nsNoUnread;

  /// No description provided for @nsNoneYet.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet.'**
  String get nsNoneYet;

  /// No description provided for @nsRulesSaved.
  ///
  /// In en, this message translates to:
  /// **'Rules saved.'**
  String get nsRulesSaved;

  /// No description provided for @nsCouldNotSaveRules.
  ///
  /// In en, this message translates to:
  /// **'Could not save the rules.'**
  String get nsCouldNotSaveRules;

  /// No description provided for @nsNoNewReminders.
  ///
  /// In en, this message translates to:
  /// **'No new reminders.'**
  String get nsNoNewReminders;

  /// No description provided for @nsSentReminders.
  ///
  /// In en, this message translates to:
  /// **'Sent {count} new reminder(s).'**
  String nsSentReminders(int count);

  /// No description provided for @nsCouldNotRun.
  ///
  /// In en, this message translates to:
  /// **'Could not run the rules.'**
  String get nsCouldNotRun;

  /// No description provided for @nsCouldNotLoadRules.
  ///
  /// In en, this message translates to:
  /// **'Could not load the rules.'**
  String get nsCouldNotLoadRules;

  /// No description provided for @nsRulesHelp.
  ///
  /// In en, this message translates to:
  /// **'Reminders are checked every 10 minutes. Each person gets a reminder once; they choose email or in-app in Settings.'**
  String get nsRulesHelp;

  /// No description provided for @nsSaveRules.
  ///
  /// In en, this message translates to:
  /// **'Save rules'**
  String get nsSaveRules;

  /// No description provided for @nsCheckNow.
  ///
  /// In en, this message translates to:
  /// **'Check now'**
  String get nsCheckNow;

  /// No description provided for @nsCouldNotLoadLog.
  ///
  /// In en, this message translates to:
  /// **'Could not load the delivery log.'**
  String get nsCouldNotLoadLog;

  /// No description provided for @nsNoEmails.
  ///
  /// In en, this message translates to:
  /// **'No emails sent yet.'**
  String get nsNoEmails;

  /// No description provided for @nsEmailTo.
  ///
  /// In en, this message translates to:
  /// **'Email to {recipient}'**
  String nsEmailTo(String recipient);

  /// No description provided for @nsAttempts.
  ///
  /// In en, this message translates to:
  /// **'{status} · {attempts} attempt(s) · {when}'**
  String nsAttempts(String status, int attempts, String when);

  /// No description provided for @nsLastError.
  ///
  /// In en, this message translates to:
  /// **'Last error: {error}'**
  String nsLastError(String error);

  /// No description provided for @nsSendTitle.
  ///
  /// In en, this message translates to:
  /// **'Send notification'**
  String get nsSendTitle;

  /// No description provided for @nsSendFallback.
  ///
  /// In en, this message translates to:
  /// **'Could not send the notification.'**
  String get nsSendFallback;

  /// No description provided for @nsEnterTitleMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter a title and a message.'**
  String get nsEnterTitleMessage;

  /// No description provided for @nsChooseRole.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one role.'**
  String get nsChooseRole;

  /// No description provided for @nsSentTo.
  ///
  /// In en, this message translates to:
  /// **'Sent to {count} member(s).'**
  String nsSentTo(int count);

  /// No description provided for @nsFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title *'**
  String get nsFieldTitle;

  /// No description provided for @nsFieldMessage.
  ///
  /// In en, this message translates to:
  /// **'Message *'**
  String get nsFieldMessage;

  /// No description provided for @nsImportance.
  ///
  /// In en, this message translates to:
  /// **'Importance'**
  String get nsImportance;

  /// No description provided for @nsImpNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get nsImpNormal;

  /// No description provided for @nsImpImportant.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get nsImpImportant;

  /// No description provided for @nsImpUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get nsImpUrgent;

  /// No description provided for @nsSendTo.
  ///
  /// In en, this message translates to:
  /// **'Send to'**
  String get nsSendTo;

  /// No description provided for @adAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add animal'**
  String get adAddTitle;

  /// No description provided for @adAddFallback.
  ///
  /// In en, this message translates to:
  /// **'Could not add the animal.'**
  String get adAddFallback;

  /// No description provided for @adTagInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a tag number (letters, digits, - / .).'**
  String get adTagInvalid;

  /// No description provided for @adTagField.
  ///
  /// In en, this message translates to:
  /// **'Tag number *'**
  String get adTagField;

  /// No description provided for @adSexField.
  ///
  /// In en, this message translates to:
  /// **'Sex *'**
  String get adSexField;

  /// No description provided for @adBreedField.
  ///
  /// In en, this message translates to:
  /// **'Breed'**
  String get adBreedField;

  /// No description provided for @adBreedHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Beetal, Teddy'**
  String get adBreedHint;

  /// No description provided for @adDobField.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get adDobField;

  /// No description provided for @adAcquiredBy.
  ///
  /// In en, this message translates to:
  /// **'Acquired by'**
  String get adAcquiredBy;

  /// No description provided for @adAcquisitionDate.
  ///
  /// In en, this message translates to:
  /// **'Acquisition date'**
  String get adAcquisitionDate;

  /// No description provided for @adSire.
  ///
  /// In en, this message translates to:
  /// **'Sire (father)'**
  String get adSire;

  /// No description provided for @adDam.
  ///
  /// In en, this message translates to:
  /// **'Dam (mother)'**
  String get adDam;

  /// No description provided for @adColor.
  ///
  /// In en, this message translates to:
  /// **'Color / markings'**
  String get adColor;

  /// No description provided for @adOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner (if held for someone else)'**
  String get adOwner;

  /// No description provided for @adDiet.
  ///
  /// In en, this message translates to:
  /// **'Dietary restrictions'**
  String get adDiet;

  /// No description provided for @adEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit {tag}'**
  String adEditTitle(String tag);

  /// No description provided for @adEditFallback.
  ///
  /// In en, this message translates to:
  /// **'Could not save the profile.'**
  String get adEditFallback;

  /// No description provided for @adConflict.
  ///
  /// In en, this message translates to:
  /// **'Someone else updated this animal just now. Reloaded the latest — please try again.'**
  String get adConflict;

  /// No description provided for @adTplCdt.
  ///
  /// In en, this message translates to:
  /// **'CDT Vaccination'**
  String get adTplCdt;

  /// No description provided for @adTplCdtDesc.
  ///
  /// In en, this message translates to:
  /// **'CDT (enterotoxemia/tetanus) vaccination'**
  String get adTplCdtDesc;

  /// No description provided for @adTplCdtMed.
  ///
  /// In en, this message translates to:
  /// **'CDT vaccine'**
  String get adTplCdtMed;

  /// No description provided for @adTplDeworm.
  ///
  /// In en, this message translates to:
  /// **'Deworming'**
  String get adTplDeworm;

  /// No description provided for @adTplDewormDesc.
  ///
  /// In en, this message translates to:
  /// **'Routine deworming'**
  String get adTplDewormDesc;

  /// No description provided for @adTplDewormMed.
  ///
  /// In en, this message translates to:
  /// **'Dewormer'**
  String get adTplDewormMed;

  /// No description provided for @adTplCheckup.
  ///
  /// In en, this message translates to:
  /// **'Routine Checkup'**
  String get adTplCheckup;

  /// No description provided for @adTplCheckupDesc.
  ///
  /// In en, this message translates to:
  /// **'Routine health checkup'**
  String get adTplCheckupDesc;

  /// No description provided for @adTplHoof.
  ///
  /// In en, this message translates to:
  /// **'Hoof Trimming'**
  String get adTplHoof;

  /// No description provided for @adTplHoofDesc.
  ///
  /// In en, this message translates to:
  /// **'Hoof trimming'**
  String get adTplHoofDesc;

  /// No description provided for @adHealthTitle.
  ///
  /// In en, this message translates to:
  /// **'Add health record'**
  String get adHealthTitle;

  /// No description provided for @adHealthFallback.
  ///
  /// In en, this message translates to:
  /// **'Could not save the health record.'**
  String get adHealthFallback;

  /// No description provided for @adSelectAnimal.
  ///
  /// In en, this message translates to:
  /// **'Select an animal.'**
  String get adSelectAnimal;

  /// No description provided for @adEnterDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter a description.'**
  String get adEnterDescription;

  /// No description provided for @adNextDueBefore.
  ///
  /// In en, this message translates to:
  /// **'Next due date cannot be before the record date.'**
  String get adNextDueBefore;

  /// No description provided for @adHealthSummary.
  ///
  /// In en, this message translates to:
  /// **'Health record: {type}'**
  String adHealthSummary(String type);

  /// No description provided for @adQueued.
  ///
  /// In en, this message translates to:
  /// **'No connection — saved and will post automatically once you are back online.'**
  String get adQueued;

  /// No description provided for @adAnimalField.
  ///
  /// In en, this message translates to:
  /// **'Animal *'**
  String get adAnimalField;

  /// No description provided for @adQuickTemplates.
  ///
  /// In en, this message translates to:
  /// **'Quick templates'**
  String get adQuickTemplates;

  /// No description provided for @adDescriptionField.
  ///
  /// In en, this message translates to:
  /// **'Description *'**
  String get adDescriptionField;

  /// No description provided for @adMedicineField.
  ///
  /// In en, this message translates to:
  /// **'Medicine / vaccine'**
  String get adMedicineField;

  /// No description provided for @adDosageField.
  ///
  /// In en, this message translates to:
  /// **'Dosage'**
  String get adDosageField;

  /// No description provided for @adVetField.
  ///
  /// In en, this message translates to:
  /// **'Veterinarian'**
  String get adVetField;

  /// No description provided for @adNextDueField.
  ///
  /// In en, this message translates to:
  /// **'Next due (follow-up / booster)'**
  String get adNextDueField;

  /// No description provided for @adWeightTitle.
  ///
  /// In en, this message translates to:
  /// **'Record weight'**
  String get adWeightTitle;

  /// No description provided for @adWeightFallback.
  ///
  /// In en, this message translates to:
  /// **'Could not save the weight.'**
  String get adWeightFallback;

  /// No description provided for @adWeightInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a weight in kg, e.g. 32.5'**
  String get adWeightInvalid;

  /// No description provided for @adWeightSummary.
  ///
  /// In en, this message translates to:
  /// **'Weight: {value} kg'**
  String adWeightSummary(String value);

  /// No description provided for @adWeightField.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg) *'**
  String get adWeightField;

  /// No description provided for @adKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get adKg;

  /// No description provided for @adExitTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark {tag} as sold or deceased'**
  String adExitTitle(String tag);

  /// No description provided for @adExitFallback.
  ///
  /// In en, this message translates to:
  /// **'Could not update the animal.'**
  String get adExitFallback;

  /// No description provided for @adExitWarning.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone. The animal\'s full history is kept. Record the sale money separately as income.'**
  String get adExitWarning;

  /// No description provided for @adReasonField.
  ///
  /// In en, this message translates to:
  /// **'Reason / buyer (optional)'**
  String get adReasonField;

  /// No description provided for @brRecordMating.
  ///
  /// In en, this message translates to:
  /// **'Record mating'**
  String get brRecordMating;

  /// No description provided for @brMatingFallback.
  ///
  /// In en, this message translates to:
  /// **'Could not save the mating record.'**
  String get brMatingFallback;

  /// No description provided for @brChooseDam.
  ///
  /// In en, this message translates to:
  /// **'Choose the doe (dam).'**
  String get brChooseDam;

  /// No description provided for @brNotBoth.
  ///
  /// In en, this message translates to:
  /// **'Choose a buck from the farm or type an outside sire, not both.'**
  String get brNotBoth;

  /// No description provided for @brDamField.
  ///
  /// In en, this message translates to:
  /// **'Doe (dam) *'**
  String get brDamField;

  /// No description provided for @brSireField.
  ///
  /// In en, this message translates to:
  /// **'Buck (sire) from this farm'**
  String get brSireField;

  /// No description provided for @brOutsideSire.
  ///
  /// In en, this message translates to:
  /// **'…or outside sire / AI straw'**
  String get brOutsideSire;

  /// No description provided for @brMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get brMethod;

  /// No description provided for @brMatingDate.
  ///
  /// In en, this message translates to:
  /// **'Mating date'**
  String get brMatingDate;

  /// No description provided for @brExpectedKidding.
  ///
  /// In en, this message translates to:
  /// **'Expected kidding: {date} (150 days)'**
  String brExpectedKidding(String date);

  /// No description provided for @brMoreKids.
  ///
  /// In en, this message translates to:
  /// **'More live kids listed than born.'**
  String get brMoreKids;

  /// No description provided for @brTagEveryKid.
  ///
  /// In en, this message translates to:
  /// **'Give every kid a tag number.'**
  String get brTagEveryKid;

  /// No description provided for @brTagsDifferent.
  ///
  /// In en, this message translates to:
  /// **'Kid tag numbers must be different.'**
  String get brTagsDifferent;

  /// No description provided for @brRecordKidding.
  ///
  /// In en, this message translates to:
  /// **'Record kidding · {dam}'**
  String brRecordKidding(String dam);

  /// No description provided for @brKiddingFallback.
  ///
  /// In en, this message translates to:
  /// **'Could not record the kidding.'**
  String get brKiddingFallback;

  /// No description provided for @brKiddingDate.
  ///
  /// In en, this message translates to:
  /// **'Kidding date'**
  String get brKiddingDate;

  /// No description provided for @brTotalKids.
  ///
  /// In en, this message translates to:
  /// **'Total kids born (incl. stillborn)'**
  String get brTotalKids;

  /// No description provided for @brLiveKids.
  ///
  /// In en, this message translates to:
  /// **'Live kids to register'**
  String get brLiveKids;

  /// No description provided for @brKidTag.
  ///
  /// In en, this message translates to:
  /// **'Kid {n} tag *'**
  String brKidTag(int n);

  /// No description provided for @brAddKid.
  ///
  /// In en, this message translates to:
  /// **'Add kid'**
  String get brAddKid;

  /// No description provided for @brComplications.
  ///
  /// In en, this message translates to:
  /// **'Complications (optional)'**
  String get brComplications;

  /// No description provided for @dtBackToHerd.
  ///
  /// In en, this message translates to:
  /// **'Back to herd'**
  String get dtBackToHerd;

  /// No description provided for @dtCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load this animal.'**
  String get dtCouldNotLoad;

  /// No description provided for @dtHealthFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update health status.'**
  String get dtHealthFailed;

  /// No description provided for @dtEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get dtEditProfile;

  /// No description provided for @dtActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get dtActions;

  /// No description provided for @dtMarkExit.
  ///
  /// In en, this message translates to:
  /// **'Mark sold / deceased'**
  String get dtMarkExit;

  /// No description provided for @dtChangeHealth.
  ///
  /// In en, this message translates to:
  /// **'Change health status'**
  String get dtChangeHealth;

  /// No description provided for @dtProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get dtProfile;

  /// No description provided for @dtTagNumber.
  ///
  /// In en, this message translates to:
  /// **'Tag number'**
  String get dtTagNumber;

  /// No description provided for @dtSpeciesBreed.
  ///
  /// In en, this message translates to:
  /// **'Species / breed'**
  String get dtSpeciesBreed;

  /// No description provided for @dtBorn.
  ///
  /// In en, this message translates to:
  /// **'Born'**
  String get dtBorn;

  /// No description provided for @dtAcquired.
  ///
  /// In en, this message translates to:
  /// **'Acquired'**
  String get dtAcquired;

  /// No description provided for @dtColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get dtColor;

  /// No description provided for @dtOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get dtOwner;

  /// No description provided for @dtSire.
  ///
  /// In en, this message translates to:
  /// **'Sire'**
  String get dtSire;

  /// No description provided for @dtDam.
  ///
  /// In en, this message translates to:
  /// **'Dam'**
  String get dtDam;

  /// No description provided for @dtDiet.
  ///
  /// In en, this message translates to:
  /// **'Diet'**
  String get dtDiet;

  /// No description provided for @dtExit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get dtExit;

  /// No description provided for @dtOffspring.
  ///
  /// In en, this message translates to:
  /// **'Offspring ({n})'**
  String dtOffspring(int n);

  /// No description provided for @dtFinances.
  ///
  /// In en, this message translates to:
  /// **'Finances'**
  String get dtFinances;

  /// No description provided for @dtFinancesFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load finances.'**
  String get dtFinancesFailed;

  /// No description provided for @dtIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get dtIncome;

  /// No description provided for @dtExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get dtExpenses;

  /// No description provided for @dtFinanceNote.
  ///
  /// In en, this message translates to:
  /// **'From income and expenses tagged with this animal in Bank & Accounts.'**
  String get dtFinanceNote;

  /// No description provided for @dtWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get dtWeight;

  /// No description provided for @dtRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get dtRecord;

  /// No description provided for @dtWeightsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load weights.'**
  String get dtWeightsFailed;

  /// No description provided for @dtNoWeights.
  ///
  /// In en, this message translates to:
  /// **'No weights recorded.'**
  String get dtNoWeights;

  /// No description provided for @dtKgValue.
  ///
  /// In en, this message translates to:
  /// **'{value} kg'**
  String dtKgValue(String value);

  /// No description provided for @dtHealthVet.
  ///
  /// In en, this message translates to:
  /// **'Health & vet records'**
  String get dtHealthVet;

  /// No description provided for @dtHealthFailedLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load health records.'**
  String get dtHealthFailedLoad;

  /// No description provided for @dtNoHealth.
  ///
  /// In en, this message translates to:
  /// **'No health records yet.'**
  String get dtNoHealth;

  /// No description provided for @dtVet.
  ///
  /// In en, this message translates to:
  /// **'Vet: {name}'**
  String dtVet(String name);

  /// No description provided for @dtNextDue.
  ///
  /// In en, this message translates to:
  /// **'Next due {date} ({when})'**
  String dtNextDue(String date, String when);

  /// No description provided for @lnTitle.
  ///
  /// In en, this message translates to:
  /// **'Land Records'**
  String get lnTitle;

  /// No description provided for @lnAdd.
  ///
  /// In en, this message translates to:
  /// **'Add land'**
  String get lnAdd;

  /// No description provided for @lnAllLandSummary.
  ///
  /// In en, this message translates to:
  /// **'All land: income {income} · expenses {expense} · net {net}'**
  String lnAllLandSummary(String income, String expense, String net);

  /// No description provided for @lnFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get lnFilterActive;

  /// No description provided for @lnFilterLeaseEnded.
  ///
  /// In en, this message translates to:
  /// **'Lease ended'**
  String get lnFilterLeaseEnded;

  /// No description provided for @lnFilterSold.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get lnFilterSold;

  /// No description provided for @lnCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load land records.'**
  String get lnCouldNotLoad;

  /// No description provided for @lnEmpty.
  ///
  /// In en, this message translates to:
  /// **'No land recorded yet. Add your first field or plot.'**
  String get lnEmpty;

  /// No description provided for @lnNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No land matches.'**
  String get lnNoMatch;

  /// No description provided for @lnNetValue.
  ///
  /// In en, this message translates to:
  /// **'Net {value}'**
  String lnNetValue(String value);

  /// No description provided for @lnAreaAcre.
  ///
  /// In en, this message translates to:
  /// **'{n} acre'**
  String lnAreaAcre(int n);

  /// No description provided for @lnAreaKanal.
  ///
  /// In en, this message translates to:
  /// **'{n} kanal'**
  String lnAreaKanal(int n);

  /// No description provided for @lnAreaMarla.
  ///
  /// In en, this message translates to:
  /// **'{n} marla'**
  String lnAreaMarla(int n);

  /// No description provided for @lnAreaSqFt.
  ///
  /// In en, this message translates to:
  /// **'{n} sq ft'**
  String lnAreaSqFt(String n);

  /// No description provided for @lnNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name for this land.'**
  String get lnNameRequired;

  /// No description provided for @lnAreaInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the area, e.g. 12 or 2.5'**
  String get lnAreaInvalid;

  /// No description provided for @lnLeaseEndBefore.
  ///
  /// In en, this message translates to:
  /// **'Lease end cannot be before lease start.'**
  String get lnLeaseEndBefore;

  /// No description provided for @lnAddFallback.
  ///
  /// In en, this message translates to:
  /// **'Could not add the land record.'**
  String get lnAddFallback;

  /// No description provided for @lnNameField.
  ///
  /// In en, this message translates to:
  /// **'Name *'**
  String get lnNameField;

  /// No description provided for @lnNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. North field'**
  String get lnNameHint;

  /// No description provided for @lnAreaField.
  ///
  /// In en, this message translates to:
  /// **'Area *'**
  String get lnAreaField;

  /// No description provided for @lnUnitField.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get lnUnitField;

  /// No description provided for @lnUnitHint.
  ///
  /// In en, this message translates to:
  /// **'1 kanal = 20 marla · 1 acre = 8 kanal · 1 marla = 272.25 sq ft'**
  String get lnUnitHint;

  /// No description provided for @lnLocationField.
  ///
  /// In en, this message translates to:
  /// **'Location (village / tehsil / district)'**
  String get lnLocationField;

  /// No description provided for @lnSurveyField.
  ///
  /// In en, this message translates to:
  /// **'Khasra / survey number'**
  String get lnSurveyField;

  /// No description provided for @lnTenureField.
  ///
  /// In en, this message translates to:
  /// **'Tenure'**
  String get lnTenureField;

  /// No description provided for @lnOwnerField.
  ///
  /// In en, this message translates to:
  /// **'Owner name (as on record)'**
  String get lnOwnerField;

  /// No description provided for @lnUseField.
  ///
  /// In en, this message translates to:
  /// **'Land use'**
  String get lnUseField;

  /// No description provided for @lnUseHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. wheat, fodder, orchard'**
  String get lnUseHint;

  /// No description provided for @lnLandlord.
  ///
  /// In en, this message translates to:
  /// **'Landlord (contact)'**
  String get lnLandlord;

  /// No description provided for @lnTenant.
  ///
  /// In en, this message translates to:
  /// **'Tenant (contact)'**
  String get lnTenant;

  /// No description provided for @lnLeaseStart.
  ///
  /// In en, this message translates to:
  /// **'Lease start'**
  String get lnLeaseStart;

  /// No description provided for @lnLeaseEnd.
  ///
  /// In en, this message translates to:
  /// **'Lease end'**
  String get lnLeaseEnd;

  /// No description provided for @lnLeaseTerms.
  ///
  /// In en, this message translates to:
  /// **'Lease terms (rent, payment schedule)'**
  String get lnLeaseTerms;

  /// No description provided for @lnEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String lnEditTitle(String name);

  /// No description provided for @lnEditFallback.
  ///
  /// In en, this message translates to:
  /// **'Could not save the land record.'**
  String get lnEditFallback;

  /// No description provided for @lnConflict.
  ///
  /// In en, this message translates to:
  /// **'Someone else updated this land record just now. Reloaded the latest — please try again.'**
  String get lnConflict;

  /// No description provided for @lnLandlordCurrent.
  ///
  /// In en, this message translates to:
  /// **'Landlord (currently: {name})'**
  String lnLandlordCurrent(String name);

  /// No description provided for @lnTenantCurrent.
  ///
  /// In en, this message translates to:
  /// **'Tenant (currently: {name})'**
  String lnTenantCurrent(String name);

  /// No description provided for @lnNoneName.
  ///
  /// In en, this message translates to:
  /// **'none'**
  String get lnNoneName;

  /// No description provided for @lnLeaveUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Leave unchanged'**
  String get lnLeaveUnchanged;

  /// No description provided for @lnStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the status.'**
  String get lnStatusFailed;

  /// No description provided for @lnDetailFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load this land record.'**
  String get lnDetailFailed;

  /// No description provided for @lnBackToLand.
  ///
  /// In en, this message translates to:
  /// **'Back to land'**
  String get lnBackToLand;

  /// No description provided for @lnChangeStatus.
  ///
  /// In en, this message translates to:
  /// **'Change status'**
  String get lnChangeStatus;

  /// No description provided for @lnMarkStatus.
  ///
  /// In en, this message translates to:
  /// **'Mark as {status}'**
  String lnMarkStatus(String status);

  /// No description provided for @lnDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get lnDetails;

  /// No description provided for @lnLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get lnLocation;

  /// No description provided for @lnSurveyShort.
  ///
  /// In en, this message translates to:
  /// **'Khasra / survey no.'**
  String get lnSurveyShort;

  /// No description provided for @lnOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get lnOwner;

  /// No description provided for @lnLandUse.
  ///
  /// In en, this message translates to:
  /// **'Land use'**
  String get lnLandUse;

  /// No description provided for @lnAcquired.
  ///
  /// In en, this message translates to:
  /// **'Acquired'**
  String get lnAcquired;

  /// No description provided for @lnLeasePeriod.
  ///
  /// In en, this message translates to:
  /// **'Lease period'**
  String get lnLeasePeriod;

  /// No description provided for @lnLeaseTermsShort.
  ///
  /// In en, this message translates to:
  /// **'Lease terms'**
  String get lnLeaseTermsShort;

  /// No description provided for @lnLocationOnMap.
  ///
  /// In en, this message translates to:
  /// **'Location on map'**
  String get lnLocationOnMap;

  /// No description provided for @lnNoPin.
  ///
  /// In en, this message translates to:
  /// **'No location pin set yet.'**
  String get lnNoPin;

  /// No description provided for @lnChangeLocation.
  ///
  /// In en, this message translates to:
  /// **'Change location'**
  String get lnChangeLocation;

  /// No description provided for @lnSetLocation.
  ///
  /// In en, this message translates to:
  /// **'Set location'**
  String get lnSetLocation;

  /// No description provided for @lnArea.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get lnArea;

  /// No description provided for @lnAsRecorded.
  ///
  /// In en, this message translates to:
  /// **'As recorded'**
  String get lnAsRecorded;

  /// No description provided for @lnBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Breakdown'**
  String get lnBreakdown;

  /// No description provided for @lnMarlaNote.
  ///
  /// In en, this message translates to:
  /// **'Marla = 272.25 sq ft (revenue standard).'**
  String get lnMarlaNote;

  /// No description provided for @lnFinances.
  ///
  /// In en, this message translates to:
  /// **'Finances'**
  String get lnFinances;

  /// No description provided for @lnFinancesNote.
  ///
  /// In en, this message translates to:
  /// **'Crop sales, rent, labor, irrigation, fertilizer: record them in Bank & Accounts and choose this land.'**
  String get lnFinancesNote;

  /// No description provided for @lnSetLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Set location — {name}'**
  String lnSetLocationTitle(String name);

  /// No description provided for @lnTapMapOrType.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to drop a pin, or type a latitude/longitude below'**
  String get lnTapMapOrType;

  /// No description provided for @lnTapMapShort.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to drop a pin, or type coordinates below.'**
  String get lnTapMapShort;

  /// No description provided for @lnLatitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get lnLatitude;

  /// No description provided for @lnLongitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get lnLongitude;

  /// No description provided for @lnUseCoords.
  ///
  /// In en, this message translates to:
  /// **'Use these coordinates'**
  String get lnUseCoords;

  /// No description provided for @dtLandlordShort.
  ///
  /// In en, this message translates to:
  /// **'Landlord'**
  String get dtLandlordShort;

  /// No description provided for @dtTenantShort.
  ///
  /// In en, this message translates to:
  /// **'Tenant'**
  String get dtTenantShort;

  /// No description provided for @crTitle.
  ///
  /// In en, this message translates to:
  /// **'Agriculture'**
  String get crTitle;

  /// No description provided for @crAdd.
  ///
  /// In en, this message translates to:
  /// **'Add crop'**
  String get crAdd;

  /// No description provided for @crSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Agriculture — planting through harvest, tied to your land parcels.'**
  String get crSubtitle;

  /// No description provided for @crLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load crops.'**
  String get crLoadFailed;

  /// No description provided for @crEmpty.
  ///
  /// In en, this message translates to:
  /// **'No crops yet.'**
  String get crEmpty;

  /// No description provided for @crHarvestTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark harvested — {name}'**
  String crHarvestTitle(String name);

  /// No description provided for @crYieldQty.
  ///
  /// In en, this message translates to:
  /// **'Yield quantity'**
  String get crYieldQty;

  /// No description provided for @crYieldUnit.
  ///
  /// In en, this message translates to:
  /// **'Yield unit'**
  String get crYieldUnit;

  /// No description provided for @crUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update this crop.'**
  String get crUpdateFailed;

  /// No description provided for @crDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete this crop.'**
  String get crDeleteFailed;

  /// No description provided for @crYield.
  ///
  /// In en, this message translates to:
  /// **'Yield: {qty} {unit}'**
  String crYield(String qty, String unit);

  /// No description provided for @crMarkHarvested.
  ///
  /// In en, this message translates to:
  /// **'Mark harvested'**
  String get crMarkHarvested;

  /// No description provided for @crNeedName.
  ///
  /// In en, this message translates to:
  /// **'Enter a crop name'**
  String get crNeedName;

  /// No description provided for @crNeedArea.
  ///
  /// In en, this message translates to:
  /// **'Enter the planted area'**
  String get crNeedArea;

  /// No description provided for @crNameField.
  ///
  /// In en, this message translates to:
  /// **'Crop name'**
  String get crNameField;

  /// No description provided for @crNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Wheat'**
  String get crNameHint;

  /// No description provided for @crAreaField.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get crAreaField;

  /// No description provided for @crParcelField.
  ///
  /// In en, this message translates to:
  /// **'Land parcel (optional)'**
  String get crParcelField;

  /// No description provided for @ivTitle.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get ivTitle;

  /// No description provided for @ivAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get ivAddItem;

  /// No description provided for @ivSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Feed, medicine, and supply stock — restock below the threshold to clear a Low Stock alert.'**
  String get ivSubtitle;

  /// No description provided for @ivAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get ivAllCategories;

  /// No description provided for @ivLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load inventory.'**
  String get ivLoadFailed;

  /// No description provided for @ivEmpty.
  ///
  /// In en, this message translates to:
  /// **'No inventory items yet.'**
  String get ivEmpty;

  /// No description provided for @ivUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update quantity — {name}'**
  String ivUpdateTitle(String name);

  /// No description provided for @ivQuantityUnit.
  ///
  /// In en, this message translates to:
  /// **'Quantity ({unit})'**
  String ivQuantityUnit(String unit);

  /// No description provided for @ivUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the quantity.'**
  String get ivUpdateFailed;

  /// No description provided for @ivDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete this item.'**
  String get ivDeleteFailed;

  /// No description provided for @ivRowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{category} · {qty} {unit} (threshold {threshold} {unit})'**
  String ivRowSubtitle(
    String category,
    String qty,
    String unit,
    String threshold,
  );

  /// No description provided for @ivAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add inventory item'**
  String get ivAddTitle;

  /// No description provided for @ivNeedName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get ivNeedName;

  /// No description provided for @ivNeedCategory.
  ///
  /// In en, this message translates to:
  /// **'Enter a category'**
  String get ivNeedCategory;

  /// No description provided for @ivNeedQuantity.
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity'**
  String get ivNeedQuantity;

  /// No description provided for @ivNeedUnit.
  ///
  /// In en, this message translates to:
  /// **'Enter a unit'**
  String get ivNeedUnit;

  /// No description provided for @ivCategoryField.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get ivCategoryField;

  /// No description provided for @ivPresetFeed.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get ivPresetFeed;

  /// No description provided for @ivPresetMedicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get ivPresetMedicine;

  /// No description provided for @ivPresetSupplies.
  ///
  /// In en, this message translates to:
  /// **'Supplies'**
  String get ivPresetSupplies;

  /// No description provided for @ivPresetEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get ivPresetEquipment;

  /// No description provided for @ivQuantityField.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get ivQuantityField;

  /// No description provided for @ivUnitField.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get ivUnitField;

  /// No description provided for @ivUnitHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. kg, bags'**
  String get ivUnitHint;

  /// No description provided for @ivThresholdField.
  ///
  /// In en, this message translates to:
  /// **'Low stock threshold'**
  String get ivThresholdField;

  /// No description provided for @mkTitle.
  ///
  /// In en, this message translates to:
  /// **'Milk Records'**
  String get mkTitle;

  /// No description provided for @mkAdd.
  ///
  /// In en, this message translates to:
  /// **'Add record'**
  String get mkAdd;

  /// No description provided for @mkSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Per-animal dairy log — date, quantity in liters.'**
  String get mkSubtitle;

  /// No description provided for @mkTotal30.
  ///
  /// In en, this message translates to:
  /// **'Total (30d)'**
  String get mkTotal30;

  /// No description provided for @mkAvgDay.
  ///
  /// In en, this message translates to:
  /// **'Average / day'**
  String get mkAvgDay;

  /// No description provided for @mkRecords.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get mkRecords;

  /// No description provided for @mkLiters.
  ///
  /// In en, this message translates to:
  /// **'{v} L'**
  String mkLiters(String v);

  /// No description provided for @mkAllAnimals.
  ///
  /// In en, this message translates to:
  /// **'All animals'**
  String get mkAllAnimals;

  /// No description provided for @mkLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load milk records.'**
  String get mkLoadFailed;

  /// No description provided for @mkEmpty.
  ///
  /// In en, this message translates to:
  /// **'No milk records yet.'**
  String get mkEmpty;

  /// No description provided for @mkDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete this record.'**
  String get mkDeleteFailed;

  /// No description provided for @mkRowTitle.
  ///
  /// In en, this message translates to:
  /// **'{qty} L — {animal}'**
  String mkRowTitle(String qty, String animal);

  /// No description provided for @mkAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add milk record'**
  String get mkAddTitle;

  /// No description provided for @mkNeedAnimal.
  ///
  /// In en, this message translates to:
  /// **'Select an animal'**
  String get mkNeedAnimal;

  /// No description provided for @mkNeedQty.
  ///
  /// In en, this message translates to:
  /// **'Enter the quantity in liters'**
  String get mkNeedQty;

  /// No description provided for @mkHerdFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the herd.'**
  String get mkHerdFailed;

  /// No description provided for @mkAnimalField.
  ///
  /// In en, this message translates to:
  /// **'Animal'**
  String get mkAnimalField;

  /// No description provided for @mkQtyField.
  ///
  /// In en, this message translates to:
  /// **'Quantity (liters)'**
  String get mkQtyField;

  /// No description provided for @mkNotesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get mkNotesOptional;

  /// No description provided for @acTitle.
  ///
  /// In en, this message translates to:
  /// **'Bank & Accounts'**
  String get acTitle;

  /// No description provided for @acAddAccount.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get acAddAccount;

  /// No description provided for @acTabAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get acTabAccounts;

  /// No description provided for @acTabBudgets.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get acTabBudgets;

  /// No description provided for @acTabRecurring.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get acTabRecurring;

  /// No description provided for @acLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load accounts.'**
  String get acLoadFailed;

  /// No description provided for @acRecordTx.
  ///
  /// In en, this message translates to:
  /// **'Record a transaction'**
  String get acRecordTx;

  /// No description provided for @acRecordIncome.
  ///
  /// In en, this message translates to:
  /// **'Record income'**
  String get acRecordIncome;

  /// No description provided for @acRecordExpense.
  ///
  /// In en, this message translates to:
  /// **'Record expense'**
  String get acRecordExpense;

  /// No description provided for @acTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer between accounts'**
  String get acTransfer;

  /// No description provided for @acNoAccounts.
  ///
  /// In en, this message translates to:
  /// **'No accounts yet.'**
  String get acNoAccounts;

  /// No description provided for @acSystemAccount.
  ///
  /// In en, this message translates to:
  /// **'System account'**
  String get acSystemAccount;

  /// No description provided for @acCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create the account.'**
  String get acCreateFailed;

  /// No description provided for @acCodeField.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get acCodeField;

  /// No description provided for @acCodeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1050'**
  String get acCodeHint;

  /// No description provided for @acTypeField.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get acTypeField;

  /// No description provided for @acCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get acCreate;

  /// No description provided for @acStatement.
  ///
  /// In en, this message translates to:
  /// **'Statement'**
  String get acStatement;

  /// No description provided for @acReconFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update reconciliation.'**
  String get acReconFailed;

  /// No description provided for @acStatementFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load statement.'**
  String get acStatementFailed;

  /// No description provided for @acNoActivity.
  ///
  /// In en, this message translates to:
  /// **'No activity on this account yet.'**
  String get acNoActivity;

  /// No description provided for @acReconciledOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} reconciled'**
  String acReconciledOf(int done, int total);

  /// No description provided for @acBalance.
  ///
  /// In en, this message translates to:
  /// **'Bal: {value}'**
  String acBalance(String value);

  /// No description provided for @acAddBudget.
  ///
  /// In en, this message translates to:
  /// **'Add budget'**
  String get acAddBudget;

  /// No description provided for @acBudgetsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load budgets.'**
  String get acBudgetsFailed;

  /// No description provided for @acNoBudgets.
  ///
  /// In en, this message translates to:
  /// **'No budgets yet. Set a spending/income limit per account and period.'**
  String get acNoBudgets;

  /// No description provided for @acBudgeted.
  ///
  /// In en, this message translates to:
  /// **'{amount} budgeted'**
  String acBudgeted(String amount);

  /// No description provided for @acProgressFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load progress.'**
  String get acProgressFailed;

  /// No description provided for @acSpentSoFar.
  ///
  /// In en, this message translates to:
  /// **'{amount} spent so far'**
  String acSpentSoFar(String amount);

  /// No description provided for @acSpentPct.
  ///
  /// In en, this message translates to:
  /// **'{amount} spent ({pct}%) · {remaining} remaining'**
  String acSpentPct(String amount, String pct, String remaining);

  /// No description provided for @acAllRequired.
  ///
  /// In en, this message translates to:
  /// **'All fields are required.'**
  String get acAllRequired;

  /// No description provided for @acPeriodOrder.
  ///
  /// In en, this message translates to:
  /// **'The period end must be on or after the start.'**
  String get acPeriodOrder;

  /// No description provided for @acBudgetCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create the budget.'**
  String get acBudgetCreateFailed;

  /// No description provided for @acAccountField.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get acAccountField;

  /// No description provided for @acBudgetAmount.
  ///
  /// In en, this message translates to:
  /// **'Budgeted amount'**
  String get acBudgetAmount;

  /// No description provided for @acPeriodStart.
  ///
  /// In en, this message translates to:
  /// **'Period start'**
  String get acPeriodStart;

  /// No description provided for @acPeriodEnd.
  ///
  /// In en, this message translates to:
  /// **'Period end'**
  String get acPeriodEnd;

  /// No description provided for @acFillRequired.
  ///
  /// In en, this message translates to:
  /// **'Fill in all required fields.'**
  String get acFillRequired;

  /// No description provided for @acSummaryIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get acSummaryIncome;

  /// No description provided for @acSummaryExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get acSummaryExpense;

  /// No description provided for @acSummaryTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get acSummaryTransfer;

  /// No description provided for @acPost.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get acPost;

  /// No description provided for @acReceivedInto.
  ///
  /// In en, this message translates to:
  /// **'Received into'**
  String get acReceivedInto;

  /// No description provided for @acPaidFrom.
  ///
  /// In en, this message translates to:
  /// **'Paid from'**
  String get acPaidFrom;

  /// No description provided for @acTransferFrom.
  ///
  /// In en, this message translates to:
  /// **'Transfer from'**
  String get acTransferFrom;

  /// No description provided for @acTransferTo.
  ///
  /// In en, this message translates to:
  /// **'Transfer to'**
  String get acTransferTo;

  /// No description provided for @acCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get acCategory;

  /// No description provided for @acMemoOptional.
  ///
  /// In en, this message translates to:
  /// **'Memo (optional)'**
  String get acMemoOptional;

  /// No description provided for @acAnimalOptional.
  ///
  /// In en, this message translates to:
  /// **'Animal (optional)'**
  String get acAnimalOptional;

  /// No description provided for @acLandOptional.
  ///
  /// In en, this message translates to:
  /// **'Land (optional)'**
  String get acLandOptional;

  /// No description provided for @acAddTemplate.
  ///
  /// In en, this message translates to:
  /// **'Add template'**
  String get acAddTemplate;

  /// No description provided for @acTemplatesFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load recurring templates.'**
  String get acTemplatesFailed;

  /// No description provided for @acNoTemplates.
  ///
  /// In en, this message translates to:
  /// **'No recurring templates yet — e.g. monthly rent, a recurring salary.'**
  String get acNoTemplates;

  /// No description provided for @acPostedAmount.
  ///
  /// In en, this message translates to:
  /// **'Posted {amount}.'**
  String acPostedAmount(String amount);

  /// No description provided for @acRunFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not run this template.'**
  String get acRunFailed;

  /// No description provided for @acUpdateTemplateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update this template.'**
  String get acUpdateTemplateFailed;

  /// No description provided for @acFreqNext.
  ///
  /// In en, this message translates to:
  /// **'{freq} · next run {date}'**
  String acFreqNext(String freq, String date);

  /// No description provided for @acRunNow.
  ///
  /// In en, this message translates to:
  /// **'Run now'**
  String get acRunNow;

  /// No description provided for @acTwoDifferent.
  ///
  /// In en, this message translates to:
  /// **'The two accounts must be different.'**
  String get acTwoDifferent;

  /// No description provided for @acTemplateCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create the template.'**
  String get acTemplateCreateFailed;

  /// No description provided for @acAddTemplateTitle.
  ///
  /// In en, this message translates to:
  /// **'Add recurring template'**
  String get acAddTemplateTitle;

  /// No description provided for @acTemplateName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get acTemplateName;

  /// No description provided for @acTemplateNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. \"Monthly rent\"'**
  String get acTemplateNameHint;

  /// No description provided for @acFromAccount.
  ///
  /// In en, this message translates to:
  /// **'From account'**
  String get acFromAccount;

  /// No description provided for @acToAccount.
  ///
  /// In en, this message translates to:
  /// **'To account'**
  String get acToAccount;

  /// No description provided for @acFrequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get acFrequency;

  /// No description provided for @acNextRunDate.
  ///
  /// In en, this message translates to:
  /// **'Next run date'**
  String get acNextRunDate;

  /// No description provided for @inTitle.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get inTitle;

  /// No description provided for @inNew.
  ///
  /// In en, this message translates to:
  /// **'New invoice'**
  String get inNew;

  /// No description provided for @inSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Itemized invoices, linked to the same real ledger as the rest of Finance.'**
  String get inSubtitle;

  /// No description provided for @inLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load invoices.'**
  String get inLoadFailed;

  /// No description provided for @inEmpty.
  ///
  /// In en, this message translates to:
  /// **'No invoices yet.'**
  String get inEmpty;

  /// No description provided for @inPdfFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not download the PDF.'**
  String get inPdfFailed;

  /// No description provided for @inPickIncome.
  ///
  /// In en, this message translates to:
  /// **'Issue invoice — pick the income account'**
  String get inPickIncome;

  /// No description provided for @inIssueFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not issue this invoice.'**
  String get inIssueFailed;

  /// No description provided for @inPickCash.
  ///
  /// In en, this message translates to:
  /// **'Mark paid — which account received it?'**
  String get inPickCash;

  /// No description provided for @inPaidFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not mark this invoice paid.'**
  String get inPaidFailed;

  /// No description provided for @inDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete this invoice.'**
  String get inDeleteFailed;

  /// No description provided for @inRowTitle.
  ///
  /// In en, this message translates to:
  /// **'{number} — {total}'**
  String inRowTitle(String number, String total);

  /// No description provided for @inNoCustomer.
  ///
  /// In en, this message translates to:
  /// **'No customer'**
  String get inNoCustomer;

  /// No description provided for @inDownloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get inDownloadPdf;

  /// No description provided for @inIssue.
  ///
  /// In en, this message translates to:
  /// **'Issue'**
  String get inIssue;

  /// No description provided for @inDeleteDraft.
  ///
  /// In en, this message translates to:
  /// **'Delete draft'**
  String get inDeleteDraft;

  /// No description provided for @inMarkPaid.
  ///
  /// In en, this message translates to:
  /// **'Mark paid'**
  String get inMarkPaid;

  /// No description provided for @inCreateIssue.
  ///
  /// In en, this message translates to:
  /// **'Create & issue'**
  String get inCreateIssue;

  /// No description provided for @inSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save as draft'**
  String get inSaveDraft;

  /// No description provided for @inFillRows.
  ///
  /// In en, this message translates to:
  /// **'Fill in every item row (description, quantity, unit price)'**
  String get inFillRows;

  /// No description provided for @inPickIncomeNow.
  ///
  /// In en, this message translates to:
  /// **'Pick an income account to issue now'**
  String get inPickIncomeNow;

  /// No description provided for @inCustomerOptional.
  ///
  /// In en, this message translates to:
  /// **'Customer (optional)'**
  String get inCustomerOptional;

  /// No description provided for @inIssueDate.
  ///
  /// In en, this message translates to:
  /// **'Issue date'**
  String get inIssueDate;

  /// No description provided for @inDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date (optional)'**
  String get inDueDate;

  /// No description provided for @inItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get inItems;

  /// No description provided for @inQty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get inQty;

  /// No description provided for @inPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get inPrice;

  /// No description provided for @inAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get inAddItem;

  /// No description provided for @inIssueNow.
  ///
  /// In en, this message translates to:
  /// **'Issue now (posts to the ledger immediately)'**
  String get inIssueNow;

  /// No description provided for @inIssueNowOff.
  ///
  /// In en, this message translates to:
  /// **'Off = saved as a draft you can issue later'**
  String get inIssueNowOff;

  /// No description provided for @inIncomeAccount.
  ///
  /// In en, this message translates to:
  /// **'Income account'**
  String get inIncomeAccount;

  /// No description provided for @ctTitle.
  ///
  /// In en, this message translates to:
  /// **'Customers & Suppliers'**
  String get ctTitle;

  /// No description provided for @ctAdd.
  ///
  /// In en, this message translates to:
  /// **'Add contact'**
  String get ctAdd;

  /// No description provided for @ctLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load contacts.'**
  String get ctLoadFailed;

  /// No description provided for @ctEmpty.
  ///
  /// In en, this message translates to:
  /// **'No customers or suppliers yet.'**
  String get ctEmpty;

  /// No description provided for @ctDetailFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load this contact.'**
  String get ctDetailFailed;

  /// No description provided for @ctNotFound.
  ///
  /// In en, this message translates to:
  /// **'Contact not found.'**
  String get ctNotFound;

  /// No description provided for @ctBackToList.
  ///
  /// In en, this message translates to:
  /// **'Back to Customers & Suppliers'**
  String get ctBackToList;

  /// No description provided for @ctActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get ctActive;

  /// No description provided for @ctInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get ctInactive;

  /// No description provided for @ctDeliveryTracking.
  ///
  /// In en, this message translates to:
  /// **'Delivery tracking'**
  String get ctDeliveryTracking;

  /// No description provided for @ctDeliveriesFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load deliveries.'**
  String get ctDeliveriesFailed;

  /// No description provided for @ctNoDeliveries.
  ///
  /// In en, this message translates to:
  /// **'No deliveries tracked yet.'**
  String get ctNoDeliveries;

  /// No description provided for @ctDeliveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Ordered {order} · Expected {expected}'**
  String ctDeliveryTitle(String order, String expected);

  /// No description provided for @ctLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get ctLate;

  /// No description provided for @ctDeliveryUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the delivery.'**
  String get ctDeliveryUpdateFailed;

  /// No description provided for @ctMarkDelivered.
  ///
  /// In en, this message translates to:
  /// **'Mark delivered'**
  String get ctMarkDelivered;

  /// No description provided for @ctAddDelivery.
  ///
  /// In en, this message translates to:
  /// **'Add delivery'**
  String get ctAddDelivery;

  /// No description provided for @ctOrderDate.
  ///
  /// In en, this message translates to:
  /// **'Order date'**
  String get ctOrderDate;

  /// No description provided for @ctExpectedDate.
  ///
  /// In en, this message translates to:
  /// **'Expected delivery date'**
  String get ctExpectedDate;

  /// No description provided for @ctAddFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not add the contact.'**
  String get ctAddFailed;

  /// No description provided for @ctEmailOptional.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get ctEmailOptional;

  /// No description provided for @ctPhoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get ctPhoneOptional;

  /// No description provided for @rpSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get rpSummary;

  /// No description provided for @rpMonthlyTrend.
  ///
  /// In en, this message translates to:
  /// **'Monthly trend'**
  String get rpMonthlyTrend;

  /// No description provided for @rpIncomeByCategory.
  ///
  /// In en, this message translates to:
  /// **'Income by category'**
  String get rpIncomeByCategory;

  /// No description provided for @rpExpensesByCategory.
  ///
  /// In en, this message translates to:
  /// **'Expenses by category'**
  String get rpExpensesByCategory;

  /// No description provided for @rpAssets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get rpAssets;

  /// No description provided for @rpLiabilities.
  ///
  /// In en, this message translates to:
  /// **'Liabilities'**
  String get rpLiabilities;

  /// No description provided for @rpEquity.
  ///
  /// In en, this message translates to:
  /// **'Equity'**
  String get rpEquity;

  /// No description provided for @rpCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get rpCheck;

  /// No description provided for @rpTrialBalance.
  ///
  /// In en, this message translates to:
  /// **'Trial balance'**
  String get rpTrialBalance;

  /// No description provided for @rpHerdMovement.
  ///
  /// In en, this message translates to:
  /// **'Herd movement'**
  String get rpHerdMovement;

  /// No description provided for @rpKidding.
  ///
  /// In en, this message translates to:
  /// **'Kidding'**
  String get rpKidding;

  /// No description provided for @rpHealthEvents.
  ///
  /// In en, this message translates to:
  /// **'Health events'**
  String get rpHealthEvents;

  /// No description provided for @rpProfitByAnimal.
  ///
  /// In en, this message translates to:
  /// **'Profit by animal'**
  String get rpProfitByAnimal;

  /// No description provided for @rpWeightGainFirstAndLastWeighingInThePerio.
  ///
  /// In en, this message translates to:
  /// **'Weight gain (first and last weighing in the period)'**
  String get rpWeightGainFirstAndLastWeighingInThePerio;

  /// No description provided for @rpByParcel.
  ///
  /// In en, this message translates to:
  /// **'By parcel'**
  String get rpByParcel;

  /// No description provided for @rpByCategory.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get rpByCategory;

  /// No description provided for @rpActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get rpActivity;

  /// No description provided for @rpRecordedActionsByMember.
  ///
  /// In en, this message translates to:
  /// **'Recorded actions by member'**
  String get rpRecordedActionsByMember;

  /// No description provided for @rpReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get rpReport;

  /// No description provided for @rpMetric.
  ///
  /// In en, this message translates to:
  /// **'Metric'**
  String get rpMetric;

  /// No description provided for @rpAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get rpAmount;

  /// No description provided for @rpMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get rpMonth;

  /// No description provided for @rpIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get rpIncome;

  /// No description provided for @rpExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get rpExpenses;

  /// No description provided for @rpNet.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get rpNet;

  /// No description provided for @rpCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get rpCode;

  /// No description provided for @rpAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get rpAccount;

  /// No description provided for @rpBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get rpBalance;

  /// No description provided for @rpLine.
  ///
  /// In en, this message translates to:
  /// **'Line'**
  String get rpLine;

  /// No description provided for @rpType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get rpType;

  /// No description provided for @rpDebit.
  ///
  /// In en, this message translates to:
  /// **'Debit'**
  String get rpDebit;

  /// No description provided for @rpCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get rpCredit;

  /// No description provided for @rpValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get rpValue;

  /// No description provided for @rpRecords.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get rpRecords;

  /// No description provided for @rpTag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get rpTag;

  /// No description provided for @rpName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get rpName;

  /// No description provided for @rpStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get rpStatus;

  /// No description provided for @rpBreed.
  ///
  /// In en, this message translates to:
  /// **'Breed'**
  String get rpBreed;

  /// No description provided for @rpSex.
  ///
  /// In en, this message translates to:
  /// **'Sex'**
  String get rpSex;

  /// No description provided for @rpFirst.
  ///
  /// In en, this message translates to:
  /// **'First'**
  String get rpFirst;

  /// No description provided for @rpKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get rpKg;

  /// No description provided for @rpLast.
  ///
  /// In en, this message translates to:
  /// **'Last'**
  String get rpLast;

  /// No description provided for @rpGainKg.
  ///
  /// In en, this message translates to:
  /// **'Gain kg'**
  String get rpGainKg;

  /// No description provided for @rpDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get rpDays;

  /// No description provided for @rpGDay.
  ///
  /// In en, this message translates to:
  /// **'g/day'**
  String get rpGDay;

  /// No description provided for @rpLand.
  ///
  /// In en, this message translates to:
  /// **'Land'**
  String get rpLand;

  /// No description provided for @rpTenure.
  ///
  /// In en, this message translates to:
  /// **'Tenure'**
  String get rpTenure;

  /// No description provided for @rpKanal.
  ///
  /// In en, this message translates to:
  /// **'Kanal'**
  String get rpKanal;

  /// No description provided for @rpCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get rpCategory;

  /// No description provided for @rpWhenUTC.
  ///
  /// In en, this message translates to:
  /// **'When (UTC)'**
  String get rpWhenUTC;

  /// No description provided for @rpUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get rpUser;

  /// No description provided for @rpAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get rpAction;

  /// No description provided for @rpArea.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get rpArea;

  /// No description provided for @rpRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get rpRecord;

  /// No description provided for @rpIP.
  ///
  /// In en, this message translates to:
  /// **'IP'**
  String get rpIP;

  /// No description provided for @rpCount.
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get rpCount;

  /// No description provided for @rpMember.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get rpMember;

  /// No description provided for @rpActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get rpActions;

  /// No description provided for @rpTotalIncome.
  ///
  /// In en, this message translates to:
  /// **'Total income'**
  String get rpTotalIncome;

  /// No description provided for @rpTotalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Total expenses'**
  String get rpTotalExpenses;

  /// No description provided for @rpNetProfit.
  ///
  /// In en, this message translates to:
  /// **'Net profit'**
  String get rpNetProfit;

  /// No description provided for @rpCashAndBankMoneyIn.
  ///
  /// In en, this message translates to:
  /// **'Cash and bank: money in'**
  String get rpCashAndBankMoneyIn;

  /// No description provided for @rpCashAndBankMoneyOut.
  ///
  /// In en, this message translates to:
  /// **'Cash and bank: money out'**
  String get rpCashAndBankMoneyOut;

  /// No description provided for @rpCashAndBankNetChange.
  ///
  /// In en, this message translates to:
  /// **'Cash and bank: net change'**
  String get rpCashAndBankNetChange;

  /// No description provided for @rpTotalAssets.
  ///
  /// In en, this message translates to:
  /// **'Total assets'**
  String get rpTotalAssets;

  /// No description provided for @rpTotalLiabilities.
  ///
  /// In en, this message translates to:
  /// **'Total liabilities'**
  String get rpTotalLiabilities;

  /// No description provided for @rpTotalEquity.
  ///
  /// In en, this message translates to:
  /// **'Total equity'**
  String get rpTotalEquity;

  /// No description provided for @rpCurrentEarningsIncomeExpensesNotYetClose.
  ///
  /// In en, this message translates to:
  /// **'Current earnings (income - expenses, not yet closed)'**
  String get rpCurrentEarningsIncomeExpensesNotYetClose;

  /// No description provided for @rpDifferenceMustBe000.
  ///
  /// In en, this message translates to:
  /// **'Difference (must be 0.00)'**
  String get rpDifferenceMustBe000;

  /// No description provided for @rpAnimalsOnTheFarmNow.
  ///
  /// In en, this message translates to:
  /// **'Animals on the farm now'**
  String get rpAnimalsOnTheFarmNow;

  /// No description provided for @rpBornOnTheFarmPeriod.
  ///
  /// In en, this message translates to:
  /// **'Born on the farm (period)'**
  String get rpBornOnTheFarmPeriod;

  /// No description provided for @rpPurchasedPeriod.
  ///
  /// In en, this message translates to:
  /// **'Purchased (period)'**
  String get rpPurchasedPeriod;

  /// No description provided for @rpSoldPeriod.
  ///
  /// In en, this message translates to:
  /// **'Sold (period)'**
  String get rpSoldPeriod;

  /// No description provided for @rpDiedPeriod.
  ///
  /// In en, this message translates to:
  /// **'Died (period)'**
  String get rpDiedPeriod;

  /// No description provided for @rpMortalityDeathsHerdNowAnimalsThatLeftInT.
  ///
  /// In en, this message translates to:
  /// **'Mortality % (deaths / herd now + animals that left in the period)'**
  String get rpMortalityDeathsHerdNowAnimalsThatLeftInT;

  /// No description provided for @rpKiddingsRecorded.
  ///
  /// In en, this message translates to:
  /// **'Kiddings recorded'**
  String get rpKiddingsRecorded;

  /// No description provided for @rpKidsBornInclStillborn.
  ///
  /// In en, this message translates to:
  /// **'Kids born (incl. stillborn)'**
  String get rpKidsBornInclStillborn;

  /// No description provided for @rpKidsAliveAtBirth.
  ///
  /// In en, this message translates to:
  /// **'Kids alive at birth'**
  String get rpKidsAliveAtBirth;

  /// No description provided for @rpKidSurvival.
  ///
  /// In en, this message translates to:
  /// **'Kid survival'**
  String get rpKidSurvival;

  /// No description provided for @rpAverageLitterSize.
  ///
  /// In en, this message translates to:
  /// **'Average litter size'**
  String get rpAverageLitterSize;

  /// No description provided for @rpTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get rpTotal;

  /// No description provided for @rpLedger.
  ///
  /// In en, this message translates to:
  /// **'Ledger'**
  String get rpLedger;

  /// No description provided for @rpDrafts.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get rpDrafts;

  /// No description provided for @rpBackups.
  ///
  /// In en, this message translates to:
  /// **'Backups'**
  String get rpBackups;

  /// No description provided for @rpNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get rpNotifications;

  /// No description provided for @rpDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get rpDocuments;

  /// No description provided for @rpAI.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get rpAI;

  /// No description provided for @rpWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get rpWhatsApp;

  /// No description provided for @rpEntriesPosted.
  ///
  /// In en, this message translates to:
  /// **'Entries posted'**
  String get rpEntriesPosted;

  /// No description provided for @rpReversals.
  ///
  /// In en, this message translates to:
  /// **'Reversals'**
  String get rpReversals;

  /// No description provided for @rpRejectedEntries.
  ///
  /// In en, this message translates to:
  /// **'Rejected entries'**
  String get rpRejectedEntries;

  /// No description provided for @rpAwaitingApprovalNow.
  ///
  /// In en, this message translates to:
  /// **'Awaiting approval now'**
  String get rpAwaitingApprovalNow;

  /// No description provided for @rpCreatedAndStillPending.
  ///
  /// In en, this message translates to:
  /// **'Created and still pending'**
  String get rpCreatedAndStillPending;

  /// No description provided for @rpApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get rpApproved;

  /// No description provided for @rpRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rpRejected;

  /// No description provided for @rpCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get rpCompleted;

  /// No description provided for @rpFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get rpFailed;

  /// No description provided for @rpCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get rpCreated;

  /// No description provided for @rpEmailsSent.
  ///
  /// In en, this message translates to:
  /// **'Emails sent'**
  String get rpEmailsSent;

  /// No description provided for @rpEmailsFailed.
  ///
  /// In en, this message translates to:
  /// **'Emails failed'**
  String get rpEmailsFailed;

  /// No description provided for @rpUploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get rpUploaded;

  /// No description provided for @rpRequestsSucceeded.
  ///
  /// In en, this message translates to:
  /// **'Requests succeeded'**
  String get rpRequestsSucceeded;

  /// No description provided for @rpRequestsFailed.
  ///
  /// In en, this message translates to:
  /// **'Requests failed'**
  String get rpRequestsFailed;

  /// No description provided for @rpMessagesProcessed.
  ///
  /// In en, this message translates to:
  /// **'Messages processed'**
  String get rpMessagesProcessed;

  /// No description provided for @rpMessagesIgnoredFailed.
  ///
  /// In en, this message translates to:
  /// **'Messages ignored / failed'**
  String get rpMessagesIgnoredFailed;

  /// No description provided for @rpScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports & Analytics'**
  String get rpScreenTitle;

  /// No description provided for @rpListFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the report list.'**
  String get rpListFailed;

  /// No description provided for @rpNoneAvailable.
  ///
  /// In en, this message translates to:
  /// **'No reports are available for your role yet.'**
  String get rpNoneAvailable;

  /// No description provided for @rpExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not export the report.'**
  String get rpExportFailed;

  /// No description provided for @rpReportField.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get rpReportField;

  /// No description provided for @rpAsOf.
  ///
  /// In en, this message translates to:
  /// **'As of'**
  String get rpAsOf;

  /// No description provided for @rpFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get rpFrom;

  /// No description provided for @rpTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get rpTo;

  /// No description provided for @rpFormatExcel.
  ///
  /// In en, this message translates to:
  /// **'Excel'**
  String get rpFormatExcel;

  /// No description provided for @rpSaveThis.
  ///
  /// In en, this message translates to:
  /// **'Save this report'**
  String get rpSaveThis;

  /// No description provided for @rpLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load this report.'**
  String get rpLoadFailed;

  /// No description provided for @rpNoDataPeriod.
  ///
  /// In en, this message translates to:
  /// **'No data for this period.'**
  String get rpNoDataPeriod;

  /// No description provided for @rpSaved.
  ///
  /// In en, this message translates to:
  /// **'Report saved.'**
  String get rpSaved;

  /// No description provided for @rpSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save this report.'**
  String get rpSaveFailed;

  /// No description provided for @rpPeriodAsOf.
  ///
  /// In en, this message translates to:
  /// **'As of {date}'**
  String rpPeriodAsOf(String date);

  /// No description provided for @rpAuditTitle.
  ///
  /// In en, this message translates to:
  /// **'Actions matching \"{action}\"'**
  String rpAuditTitle(String action);

  /// No description provided for @rpAuditLatest.
  ///
  /// In en, this message translates to:
  /// **'{title} (latest 2000)'**
  String rpAuditLatest(String title);

  /// No description provided for @rnFinancialSummary.
  ///
  /// In en, this message translates to:
  /// **'Financial Summary'**
  String get rnFinancialSummary;

  /// No description provided for @rnBalanceSheet.
  ///
  /// In en, this message translates to:
  /// **'Balance Sheet'**
  String get rnBalanceSheet;

  /// No description provided for @rnTrialBalance.
  ///
  /// In en, this message translates to:
  /// **'Trial Balance'**
  String get rnTrialBalance;

  /// No description provided for @rnLandIncomeExpenses.
  ///
  /// In en, this message translates to:
  /// **'Land Income & Expenses'**
  String get rnLandIncomeExpenses;

  /// No description provided for @rnFarmPerformance.
  ///
  /// In en, this message translates to:
  /// **'Farm Performance'**
  String get rnFarmPerformance;

  /// No description provided for @rnAnimalGrowth.
  ///
  /// In en, this message translates to:
  /// **'Animal Growth'**
  String get rnAnimalGrowth;

  /// No description provided for @rnAuditLog.
  ///
  /// In en, this message translates to:
  /// **'Audit Log'**
  String get rnAuditLog;

  /// No description provided for @rnOperations.
  ///
  /// In en, this message translates to:
  /// **'Operations'**
  String get rnOperations;

  /// No description provided for @srTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved Reports'**
  String get srTitle;

  /// No description provided for @srSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save a report from the Reports screen — reopening one re-runs it with today\'s real figures.'**
  String get srSubtitle;

  /// No description provided for @srLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load saved reports.'**
  String get srLoadFailed;

  /// No description provided for @srEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved reports yet — open Reports & Analytics, set up a report, then tap \"Save this report\".'**
  String get srEmpty;

  /// No description provided for @srSubtitleRow.
  ///
  /// In en, this message translates to:
  /// **'{report} · Saved {date}'**
  String srSubtitleRow(String report, String date);

  /// No description provided for @srOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get srOpen;

  /// No description provided for @srDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete this saved report.'**
  String get srDeleteFailed;

  /// No description provided for @hhTitle.
  ///
  /// In en, this message translates to:
  /// **'Household Accounts'**
  String get hhTitle;

  /// No description provided for @hhSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Family money — separate from the farm\'s own books.'**
  String get hhSubtitle;

  /// No description provided for @hhExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get hhExpense;

  /// No description provided for @hhIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get hhIncome;

  /// No description provided for @hhSummaryFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the summary.'**
  String get hhSummaryFailed;

  /// No description provided for @hhIncomeDays.
  ///
  /// In en, this message translates to:
  /// **'Income ({days}d)'**
  String hhIncomeDays(int days);

  /// No description provided for @hhExpensesDays.
  ///
  /// In en, this message translates to:
  /// **'Expenses ({days}d)'**
  String hhExpensesDays(int days);

  /// No description provided for @hhRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent entries'**
  String get hhRecent;

  /// No description provided for @hhEntriesFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load entries.'**
  String get hhEntriesFailed;

  /// No description provided for @hhEmpty.
  ///
  /// In en, this message translates to:
  /// **'No household entries yet — record income or an expense above.'**
  String get hhEmpty;

  /// No description provided for @hhReverseTitle.
  ///
  /// In en, this message translates to:
  /// **'Reverse this entry?'**
  String get hhReverseTitle;

  /// No description provided for @hhReverseBody.
  ///
  /// In en, this message translates to:
  /// **'Posted entries are never edited or deleted — this records an equal, opposite entry to cancel it out.'**
  String get hhReverseBody;

  /// No description provided for @hhReverse.
  ///
  /// In en, this message translates to:
  /// **'Reverse'**
  String get hhReverse;

  /// No description provided for @hhReverseFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not reverse this entry.'**
  String get hhReverseFailed;

  /// No description provided for @hhReversed.
  ///
  /// In en, this message translates to:
  /// **'Reversed'**
  String get hhReversed;

  /// No description provided for @hhRecordIncome.
  ///
  /// In en, this message translates to:
  /// **'Record household income'**
  String get hhRecordIncome;

  /// No description provided for @hhRecordExpense.
  ///
  /// In en, this message translates to:
  /// **'Record household expense'**
  String get hhRecordExpense;

  /// No description provided for @hhPickCash.
  ///
  /// In en, this message translates to:
  /// **'Select a cash/bank account'**
  String get hhPickCash;

  /// No description provided for @hhPickIncomeCat.
  ///
  /// In en, this message translates to:
  /// **'Select an income category'**
  String get hhPickIncomeCat;

  /// No description provided for @hhPickExpenseCat.
  ///
  /// In en, this message translates to:
  /// **'Select an expense category'**
  String get hhPickExpenseCat;

  /// No description provided for @hhEnterAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount'**
  String get hhEnterAmount;

  /// No description provided for @hhAccountsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load household accounts.'**
  String get hhAccountsFailed;

  /// No description provided for @hhCashBank.
  ///
  /// In en, this message translates to:
  /// **'Cash / Bank account'**
  String get hhCashBank;

  /// No description provided for @hhIncomeCat.
  ///
  /// In en, this message translates to:
  /// **'Income category'**
  String get hhIncomeCat;

  /// No description provided for @hhExpenseCat.
  ///
  /// In en, this message translates to:
  /// **'Expense category'**
  String get hhExpenseCat;

  /// No description provided for @stTitle.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get stTitle;

  /// No description provided for @stTabMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get stTabMembers;

  /// No description provided for @stTabTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get stTabTasks;

  /// No description provided for @stMembersHelp.
  ///
  /// In en, this message translates to:
  /// **'Everyone with access to \"{name}\", and the role each one holds.'**
  String stMembersHelp(String name);

  /// No description provided for @stInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite member'**
  String get stInvite;

  /// No description provided for @stLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load staff.'**
  String get stLoadFailed;

  /// No description provided for @stFilterOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get stFilterOverdue;

  /// No description provided for @stSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by staff name or task title'**
  String get stSearchHint;

  /// No description provided for @stAssignTask.
  ///
  /// In en, this message translates to:
  /// **'Assign task'**
  String get stAssignTask;

  /// No description provided for @stTasksFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load tasks.'**
  String get stTasksFailed;

  /// No description provided for @stNoTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks match.'**
  String get stNoTasks;

  /// No description provided for @stDueLine.
  ///
  /// In en, this message translates to:
  /// **'{name} · Due {date}'**
  String stDueLine(String name, String date);

  /// No description provided for @stRoleChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not change this member\'s role.'**
  String get stRoleChangeFailed;

  /// No description provided for @stRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this member?'**
  String get stRemoveTitle;

  /// No description provided for @stRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will lose access to this workspace. Their past activity stays on record.'**
  String stRemoveBody(String name);

  /// No description provided for @stRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not remove this member.'**
  String get stRemoveFailed;

  /// No description provided for @stJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined {date}'**
  String stJoined(String date);

  /// No description provided for @stLastActive.
  ///
  /// In en, this message translates to:
  /// **'Last active {date}'**
  String stLastActive(String date);

  /// No description provided for @stChangeRole.
  ///
  /// In en, this message translates to:
  /// **'Change role'**
  String get stChangeRole;

  /// No description provided for @stRemoveFromWs.
  ///
  /// In en, this message translates to:
  /// **'Remove from workspace'**
  String get stRemoveFromWs;

  /// No description provided for @stInviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite a member'**
  String get stInviteTitle;

  /// No description provided for @stRoleField.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get stRoleField;

  /// No description provided for @stInviteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the invite.'**
  String get stInviteFailed;

  /// No description provided for @stInviteSend.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get stInviteSend;

  /// No description provided for @stEditTask.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get stEditTask;

  /// No description provided for @stAssignATask.
  ///
  /// In en, this message translates to:
  /// **'Assign a task'**
  String get stAssignATask;

  /// No description provided for @stAssign.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get stAssign;

  /// No description provided for @stNeedTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter a task title'**
  String get stNeedTitle;

  /// No description provided for @stNeedAssignee.
  ///
  /// In en, this message translates to:
  /// **'Choose who this is assigned to'**
  String get stNeedAssignee;

  /// No description provided for @stTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Task title'**
  String get stTaskTitle;

  /// No description provided for @stAssignTo.
  ///
  /// In en, this message translates to:
  /// **'Assign to'**
  String get stAssignTo;

  /// No description provided for @stPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get stPriority;

  /// No description provided for @stModule.
  ///
  /// In en, this message translates to:
  /// **'Related module'**
  String get stModule;

  /// No description provided for @stDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get stDueDate;

  /// No description provided for @stDueTime.
  ///
  /// In en, this message translates to:
  /// **'Due time'**
  String get stDueTime;

  /// No description provided for @stUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the task.'**
  String get stUpdateFailed;

  /// No description provided for @stDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this task?'**
  String get stDeleteTitle;

  /// No description provided for @stDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the task.'**
  String get stDeleteFailed;

  /// No description provided for @stAssignedTo.
  ///
  /// In en, this message translates to:
  /// **'Assigned to'**
  String get stAssignedTo;

  /// No description provided for @stAssignedBy.
  ///
  /// In en, this message translates to:
  /// **'Assigned by'**
  String get stAssignedBy;

  /// No description provided for @stModuleShort.
  ///
  /// In en, this message translates to:
  /// **'Module'**
  String get stModuleShort;

  /// No description provided for @stDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get stDue;

  /// No description provided for @stMarkStatus.
  ///
  /// In en, this message translates to:
  /// **'Mark {status}'**
  String stMarkStatus(String status);

  /// No description provided for @dcTitle.
  ///
  /// In en, this message translates to:
  /// **'My Records'**
  String get dcTitle;

  /// No description provided for @dcVoiceNote.
  ///
  /// In en, this message translates to:
  /// **'Voice note'**
  String get dcVoiceNote;

  /// No description provided for @dcScanDocument.
  ///
  /// In en, this message translates to:
  /// **'Scan document'**
  String get dcScanDocument;

  /// No description provided for @dcUploadDocument.
  ///
  /// In en, this message translates to:
  /// **'Upload document'**
  String get dcUploadDocument;

  /// No description provided for @dcSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Photos and documents from every module, encrypted at rest. Attach files to an animal or land record from its page.'**
  String get dcSubtitle;

  /// No description provided for @dcSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search title or file name'**
  String get dcSearchHint;

  /// No description provided for @dcAllModules.
  ///
  /// In en, this message translates to:
  /// **'All modules'**
  String get dcAllModules;

  /// No description provided for @dcModuleGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get dcModuleGeneral;

  /// No description provided for @dcModuleTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get dcModuleTransactions;

  /// No description provided for @dcModuleContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get dcModuleContacts;

  /// No description provided for @dcLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load documents.'**
  String get dcLoadFailed;

  /// No description provided for @dcNoDocuments.
  ///
  /// In en, this message translates to:
  /// **'No documents found.'**
  String get dcNoDocuments;

  /// No description provided for @dcTooBig.
  ///
  /// In en, this message translates to:
  /// **'Files may be at most 10 MB.'**
  String get dcTooBig;

  /// No description provided for @dcUploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded {name}'**
  String dcUploaded(String name);

  /// No description provided for @dcUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not upload the file.'**
  String get dcUploadFailed;

  /// No description provided for @dcOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the document.'**
  String get dcOpenFailed;

  /// No description provided for @dcDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete document?'**
  String get dcDeleteTitle;

  /// No description provided for @dcDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" will be permanently deleted.'**
  String dcDeleteBody(String title);

  /// No description provided for @dcDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the document.'**
  String get dcDeleteFailed;

  /// No description provided for @dcTextIn.
  ///
  /// In en, this message translates to:
  /// **'Text in \"{title}\"'**
  String dcTextIn(String title);

  /// No description provided for @dcTextExtracted.
  ///
  /// In en, this message translates to:
  /// **'text extracted'**
  String get dcTextExtracted;

  /// No description provided for @dcActions.
  ///
  /// In en, this message translates to:
  /// **'Document actions'**
  String get dcActions;

  /// No description provided for @dcView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get dcView;

  /// No description provided for @dcViewText.
  ///
  /// In en, this message translates to:
  /// **'View extracted text'**
  String get dcViewText;

  /// No description provided for @dcPhotosDocs.
  ///
  /// In en, this message translates to:
  /// **'Photos & documents'**
  String get dcPhotosDocs;

  /// No description provided for @dcScanShort.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get dcScanShort;

  /// No description provided for @dcUploadShort.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get dcUploadShort;

  /// No description provided for @dcNoneYet.
  ///
  /// In en, this message translates to:
  /// **'No photos or documents yet. JPEG, PNG, WEBP or PDF up to 10 MB.'**
  String get dcNoneYet;

  /// No description provided for @dcScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan a document'**
  String get dcScanTitle;

  /// No description provided for @dcTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get dcTakePhoto;

  /// No description provided for @dcChoosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get dcChoosePhoto;

  /// No description provided for @dcOcrFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read text from this photo automatically — you can still type it below.'**
  String get dcOcrFailed;

  /// No description provided for @dcScannedName.
  ///
  /// In en, this message translates to:
  /// **'Scanned document'**
  String get dcScannedName;

  /// No description provided for @dcSaveScanned.
  ///
  /// In en, this message translates to:
  /// **'Save scanned document'**
  String get dcSaveScanned;

  /// No description provided for @dcTitleField.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get dcTitleField;

  /// No description provided for @dcNoOcr.
  ///
  /// In en, this message translates to:
  /// **'On-device text recognition needs the Android or iOS app on this platform — type the text below by hand if you would like it saved and searchable.'**
  String get dcNoOcr;

  /// No description provided for @dcTextOnPhoto.
  ///
  /// In en, this message translates to:
  /// **'Text on this photo (optional, editable)'**
  String get dcTextOnPhoto;

  /// No description provided for @dcVoiceDefault.
  ///
  /// In en, this message translates to:
  /// **'Voice note'**
  String get dcVoiceDefault;

  /// No description provided for @dcSaveVoice.
  ///
  /// In en, this message translates to:
  /// **'Save voice note'**
  String get dcSaveVoice;

  /// No description provided for @dcVoiceNeedText.
  ///
  /// In en, this message translates to:
  /// **'Record or type the note first.'**
  String get dcVoiceNeedText;

  /// No description provided for @dcNoteField.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get dcNoteField;

  /// No description provided for @dcNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the mic and speak, or type here'**
  String get dcNoteHint;

  /// No description provided for @dcVoiceCouldNotStart.
  ///
  /// In en, this message translates to:
  /// **'Could not start voice input: {reason} Please type the note instead.'**
  String dcVoiceCouldNotStart(String reason);

  /// No description provided for @dcListening.
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get dcListening;

  /// No description provided for @vcUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition is not available on this device.'**
  String get vcUnavailable;

  /// No description provided for @vcCouldNotListen.
  ///
  /// In en, this message translates to:
  /// **'Could not start listening.'**
  String get vcCouldNotListen;

  /// No description provided for @vcStop.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get vcStop;

  /// No description provided for @vcSpeak.
  ///
  /// In en, this message translates to:
  /// **'Speak instead of typing'**
  String get vcSpeak;

  /// No description provided for @fsBytes.
  ///
  /// In en, this message translates to:
  /// **'{n} B'**
  String fsBytes(int n);

  /// No description provided for @fsKb.
  ///
  /// In en, this message translates to:
  /// **'{n} KB'**
  String fsKb(int n);

  /// No description provided for @fsMb.
  ///
  /// In en, this message translates to:
  /// **'{n} MB'**
  String fsMb(String n);

  /// No description provided for @seName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get seName;

  /// No description provided for @sePlatformRole.
  ///
  /// In en, this message translates to:
  /// **'Platform role'**
  String get sePlatformRole;

  /// No description provided for @seChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get seChangePassword;

  /// No description provided for @seChangeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get seChangeEmail;

  /// No description provided for @seEnterCurrentPw.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password'**
  String get seEnterCurrentPw;

  /// No description provided for @seNewPwShort.
  ///
  /// In en, this message translates to:
  /// **'New password must be at least 12 characters long'**
  String get seNewPwShort;

  /// No description provided for @seCurrentPw.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get seCurrentPw;

  /// No description provided for @seNewPw.
  ///
  /// In en, this message translates to:
  /// **'New password (12+ characters)'**
  String get seNewPw;

  /// No description provided for @seValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get seValidEmail;

  /// No description provided for @seCurrentEmail.
  ///
  /// In en, this message translates to:
  /// **'Current: {email}'**
  String seCurrentEmail(String email);

  /// No description provided for @seNewEmail.
  ///
  /// In en, this message translates to:
  /// **'New email'**
  String get seNewEmail;

  /// No description provided for @seAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get seAppearance;

  /// No description provided for @seAppearanceHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose how the app looks.'**
  String get seAppearanceHelp;

  /// No description provided for @seDayNight.
  ///
  /// In en, this message translates to:
  /// **'Day / Night'**
  String get seDayNight;

  /// No description provided for @seDayNightHelp.
  ///
  /// In en, this message translates to:
  /// **'\"Auto\" follows your device\'s own light/dark setting. Pick Day or Night to override it in this app only.'**
  String get seDayNightHelp;

  /// No description provided for @seAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get seAuto;

  /// No description provided for @seDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get seDay;

  /// No description provided for @seNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get seNight;

  /// No description provided for @thModernBlue.
  ///
  /// In en, this message translates to:
  /// **'Modern Blue'**
  String get thModernBlue;

  /// No description provided for @thProfessional.
  ///
  /// In en, this message translates to:
  /// **'Professional'**
  String get thProfessional;

  /// No description provided for @thLuxury.
  ///
  /// In en, this message translates to:
  /// **'Luxury Black & Gold'**
  String get thLuxury;

  /// No description provided for @seLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get seLanguage;

  /// No description provided for @seSessionsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load sessions.'**
  String get seSessionsFailed;

  /// No description provided for @seNoSessions.
  ///
  /// In en, this message translates to:
  /// **'No active sessions.'**
  String get seNoSessions;

  /// No description provided for @seUnknownDevice.
  ///
  /// In en, this message translates to:
  /// **'Unknown device'**
  String get seUnknownDevice;

  /// No description provided for @seSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Signed in {when}'**
  String seSignedIn(String when);

  /// No description provided for @seReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get seReminders;

  /// No description provided for @seRemindersHelp.
  ///
  /// In en, this message translates to:
  /// **'Local notifications on this device for vaccine and breeding due dates, low stock, and a daily feeding reminder. Free — no account needed. They are refreshed each time you open the app, so keep the app updated to stay current.'**
  String get seRemindersHelp;

  /// No description provided for @seRemindersOn.
  ///
  /// In en, this message translates to:
  /// **'Reminders on this device'**
  String get seRemindersOn;

  /// No description provided for @seFeedingReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily feeding reminder'**
  String get seFeedingReminder;

  /// No description provided for @seScheduling.
  ///
  /// In en, this message translates to:
  /// **'Scheduling reminders…'**
  String get seScheduling;

  /// No description provided for @seScheduleFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not schedule reminders on this device.'**
  String get seScheduleFailed;

  /// No description provided for @seScheduled.
  ///
  /// In en, this message translates to:
  /// **'Reminders are scheduled.'**
  String get seScheduled;

  /// No description provided for @seTestSent.
  ///
  /// In en, this message translates to:
  /// **'Sent — check your notifications.'**
  String get seTestSent;

  /// No description provided for @seTestFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send a notification. Check this device/browser allows notifications for this app.'**
  String get seTestFailed;

  /// No description provided for @seSendTest.
  ///
  /// In en, this message translates to:
  /// **'Send a test notification'**
  String get seSendTest;

  /// No description provided for @seMfaEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get seMfaEnabled;

  /// No description provided for @seMfaNotEnabled.
  ///
  /// In en, this message translates to:
  /// **'Not enabled on your account'**
  String get seMfaNotEnabled;

  /// No description provided for @seMfaDisableTitle.
  ///
  /// In en, this message translates to:
  /// **'Disable MFA'**
  String get seMfaDisableTitle;

  /// No description provided for @seMfaEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter your current 6-digit code to confirm.'**
  String get seMfaEnterCode;

  /// No description provided for @seMfaInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid code'**
  String get seMfaInvalid;

  /// No description provided for @seMfaDisable.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get seMfaDisable;

  /// No description provided for @seMfaScan.
  ///
  /// In en, this message translates to:
  /// **'Scan this with your authenticator app (Google Authenticator, Authy, etc.), or enter the key manually.'**
  String get seMfaScan;

  /// No description provided for @seMfaConfirmField.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code to confirm'**
  String get seMfaConfirmField;

  /// No description provided for @seNpSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save your preferences.'**
  String get seNpSaveFailed;

  /// No description provided for @seNpLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load notification settings.'**
  String get seNpLoadFailed;

  /// No description provided for @seNpEmailOk.
  ///
  /// In en, this message translates to:
  /// **'Choose where each kind of notification reaches you.'**
  String get seNpEmailOk;

  /// No description provided for @seNpEmailOff.
  ///
  /// In en, this message translates to:
  /// **'Email is not set up on this server yet (SMTP), so only in-app notifications are available.'**
  String get seNpEmailOff;

  /// No description provided for @seNpInApp.
  ///
  /// In en, this message translates to:
  /// **'In-app'**
  String get seNpInApp;

  /// No description provided for @seNpEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get seNpEmail;

  /// No description provided for @seQuietHours.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get seQuietHours;

  /// No description provided for @seQuietOff.
  ///
  /// In en, this message translates to:
  /// **'Off. Emails can arrive at any time.'**
  String get seQuietOff;

  /// No description provided for @seQuietOn.
  ///
  /// In en, this message translates to:
  /// **'Emails wait from {start} to {end} ({zone}). In-app notifications still appear.'**
  String seQuietOn(String start, String end, String zone);

  /// No description provided for @seQuietSet.
  ///
  /// In en, this message translates to:
  /// **'Set quiet hours'**
  String get seQuietSet;

  /// No description provided for @seQuietChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get seQuietChange;

  /// No description provided for @seQuietTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get seQuietTurnOff;

  /// No description provided for @seAiTitle.
  ///
  /// In en, this message translates to:
  /// **'AI assistant'**
  String get seAiTitle;

  /// No description provided for @seAiAddKey.
  ///
  /// In en, this message translates to:
  /// **'Add API key'**
  String get seAiAddKey;

  /// No description provided for @seAiHelp.
  ///
  /// In en, this message translates to:
  /// **'Keys are stored encrypted and never shown again. If one provider fails, the next is tried. AI only prepares drafts; people approve them.'**
  String get seAiHelp;

  /// No description provided for @seAiLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load AI settings.'**
  String get seAiLoadFailed;

  /// No description provided for @seAiNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set up. Manual entry works without AI.'**
  String get seAiNotSet;

  /// No description provided for @seAiKeyHint.
  ///
  /// In en, this message translates to:
  /// **'{model} · key …{hint}'**
  String seAiKeyHint(String model, String hint);

  /// No description provided for @seAiUsage.
  ///
  /// In en, this message translates to:
  /// **'This month: {requests} request(s), {failures} failed, {tokens} tokens'**
  String seAiUsage(int requests, int failures, int tokens);

  /// No description provided for @seAiLimit.
  ///
  /// In en, this message translates to:
  /// **'Limit {n}/month'**
  String seAiLimit(int n);

  /// No description provided for @seAiTestOk.
  ///
  /// In en, this message translates to:
  /// **'✓ Connection works'**
  String get seAiTestOk;

  /// No description provided for @seAiTestFail.
  ///
  /// In en, this message translates to:
  /// **'Connection failed'**
  String get seAiTestFail;

  /// No description provided for @seAiTestFailDetail.
  ///
  /// In en, this message translates to:
  /// **'Failed: {message}'**
  String seAiTestFailDetail(String message);

  /// No description provided for @seAiRemoved.
  ///
  /// In en, this message translates to:
  /// **'API key removed.'**
  String get seAiRemoved;

  /// No description provided for @seAiTest.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get seAiTest;

  /// No description provided for @seAiAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Anthropic API key'**
  String get seAiAddTitle;

  /// No description provided for @seAiSaveFallback.
  ///
  /// In en, this message translates to:
  /// **'Could not save the API key.'**
  String get seAiSaveFallback;

  /// No description provided for @seAiPasteKey.
  ///
  /// In en, this message translates to:
  /// **'Paste the full API key.'**
  String get seAiPasteKey;

  /// No description provided for @seAiLimitInvalid.
  ///
  /// In en, this message translates to:
  /// **'The monthly limit must be a whole number above 0.'**
  String get seAiLimitInvalid;

  /// No description provided for @seAiKeyField.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get seAiKeyField;

  /// No description provided for @seAiModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get seAiModel;

  /// No description provided for @seAiOrder.
  ///
  /// In en, this message translates to:
  /// **'Order (1 is tried first)'**
  String get seAiOrder;

  /// No description provided for @seAiMonthlyLimit.
  ///
  /// In en, this message translates to:
  /// **'Monthly request limit (optional)'**
  String get seAiMonthlyLimit;

  /// No description provided for @seSomethingWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get seSomethingWrong;

  /// No description provided for @seTipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Top 3 Businesses tips'**
  String get seTipsTitle;

  /// No description provided for @seTipsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add tip'**
  String get seTipsAdd;

  /// No description provided for @seTipsHelp.
  ///
  /// In en, this message translates to:
  /// **'Shown on the dashboard — the newest active tip per category.'**
  String get seTipsHelp;

  /// No description provided for @seTipsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load tips.'**
  String get seTipsFailed;

  /// No description provided for @seTipsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tips yet.'**
  String get seTipsEmpty;

  /// No description provided for @seTipDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this tip?'**
  String get seTipDeleteTitle;

  /// No description provided for @seTipDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the tip.'**
  String get seTipDeleteFailed;

  /// No description provided for @seTipUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the tip.'**
  String get seTipUpdateFailed;

  /// No description provided for @seTipRow.
  ///
  /// In en, this message translates to:
  /// **'{category} · {state}'**
  String seTipRow(String category, String state);

  /// No description provided for @seTipAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a tip'**
  String get seTipAddTitle;

  /// No description provided for @seTipNeedTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter a title'**
  String get seTipNeedTitle;

  /// No description provided for @seTipNeedBody.
  ///
  /// In en, this message translates to:
  /// **'Enter a short tip'**
  String get seTipNeedBody;

  /// No description provided for @seTipBodyField.
  ///
  /// In en, this message translates to:
  /// **'Tip (2-3 lines)'**
  String get seTipBodyField;

  /// No description provided for @seTipImageUrl.
  ///
  /// In en, this message translates to:
  /// **'Image URL (optional)'**
  String get seTipImageUrl;

  /// No description provided for @seTipReadMore.
  ///
  /// In en, this message translates to:
  /// **'Read More URL (optional)'**
  String get seTipReadMore;

  /// No description provided for @seBkRestoredTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get seBkRestoredTitle;

  /// No description provided for @seBkRestoredBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" was created. Your current workspace was not changed.\n\nOpen the restored workspace now?'**
  String seBkRestoredBody(String name);

  /// No description provided for @seBkStay.
  ///
  /// In en, this message translates to:
  /// **'Stay here'**
  String get seBkStay;

  /// No description provided for @seBkOpen.
  ///
  /// In en, this message translates to:
  /// **'Open it'**
  String get seBkOpen;

  /// No description provided for @seBkValid.
  ///
  /// In en, this message translates to:
  /// **'Backup is valid'**
  String get seBkValid;

  /// No description provided for @seBkInvalid.
  ///
  /// In en, this message translates to:
  /// **'Backup failed verification'**
  String get seBkInvalid;

  /// No description provided for @seBkValidBody.
  ///
  /// In en, this message translates to:
  /// **'The file is intact, unmodified, and every transaction balances. It can be restored.'**
  String get seBkValidBody;

  /// No description provided for @seBkInvalidBody.
  ///
  /// In en, this message translates to:
  /// **'The file did not pass the integrity check.'**
  String get seBkInvalidBody;

  /// No description provided for @seBkShareSubject.
  ///
  /// In en, this message translates to:
  /// **'Chawli Smart Farms backup — {day}'**
  String seBkShareSubject(String day);

  /// No description provided for @seBkShareText.
  ///
  /// In en, this message translates to:
  /// **'Farm data backup from {day}. Save it somewhere safe — Google Drive, OneDrive, WhatsApp, or email it to yourself.'**
  String seBkShareText(String day);

  /// No description provided for @seBkRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore this backup?'**
  String get seBkRestoreTitle;

  /// No description provided for @seBkRestoreBody.
  ///
  /// In en, this message translates to:
  /// **'The backup is verified first, then restored into a NEW workspace. Your current workspace stays exactly as it is.'**
  String get seBkRestoreBody;

  /// No description provided for @seBkRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get seBkRestore;

  /// No description provided for @seBkDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this backup?'**
  String get seBkDeleteTitle;

  /// No description provided for @seBkDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The backup file will be permanently deleted.'**
  String get seBkDeleteBody;

  /// No description provided for @seBkDeleted.
  ///
  /// In en, this message translates to:
  /// **'Backup deleted.'**
  String get seBkDeleted;

  /// No description provided for @seBkTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup & restore'**
  String get seBkTitle;

  /// No description provided for @seBkHelp.
  ///
  /// In en, this message translates to:
  /// **'Encrypted backups of all records and documents in this workspace, stored on this server.'**
  String get seBkHelp;

  /// No description provided for @seBkManual.
  ///
  /// In en, this message translates to:
  /// **'Tip: add Google Drive, Dropbox, OneDrive, a NAS or a folder under “Backup destinations” to copy every backup there automatically. You can still download or share a backup file yourself.'**
  String get seBkManual;

  /// No description provided for @seBkStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load backup status.'**
  String get seBkStatusFailed;

  /// No description provided for @seBkNone.
  ///
  /// In en, this message translates to:
  /// **'No backup yet.'**
  String get seBkNone;

  /// No description provided for @seBkLast.
  ///
  /// In en, this message translates to:
  /// **'Last successful backup: {when} · {count} backup(s), {size}'**
  String seBkLast(String when, int count, String size);

  /// No description provided for @seBkLatestFailed.
  ///
  /// In en, this message translates to:
  /// **'Latest backup failed.'**
  String get seBkLatestFailed;

  /// No description provided for @seBkLatestFailedDetail.
  ///
  /// In en, this message translates to:
  /// **'Latest backup failed: {error}'**
  String seBkLatestFailedDetail(String error);

  /// No description provided for @seBkAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic daily backup (02:00)'**
  String get seBkAuto;

  /// No description provided for @seBkKeeps.
  ///
  /// In en, this message translates to:
  /// **'Keeps the last {n} automatic backups. Manual backups are kept until you delete them.'**
  String seBkKeeps(int n);

  /// No description provided for @seBkKeepCount.
  ///
  /// In en, this message translates to:
  /// **'Automatic backups to keep: '**
  String get seBkKeepCount;

  /// No description provided for @seBkDone.
  ///
  /// In en, this message translates to:
  /// **'Backup completed.'**
  String get seBkDone;

  /// No description provided for @seBkNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get seBkNow;

  /// No description provided for @seBkShareLatest.
  ///
  /// In en, this message translates to:
  /// **'Download / share latest backup'**
  String get seBkShareLatest;

  /// No description provided for @seBkFromFile.
  ///
  /// In en, this message translates to:
  /// **'Restore from file'**
  String get seBkFromFile;

  /// No description provided for @seBkListFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load backups.'**
  String get seBkListFailed;

  /// No description provided for @seBkListEmpty.
  ///
  /// In en, this message translates to:
  /// **'No backups yet.'**
  String get seBkListEmpty;

  /// No description provided for @seBkActions.
  ///
  /// In en, this message translates to:
  /// **'Backup actions'**
  String get seBkActions;

  /// No description provided for @seBkVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get seBkVerify;

  /// No description provided for @seBkShare.
  ///
  /// In en, this message translates to:
  /// **'Share (Drive, WhatsApp, email…)'**
  String get seBkShare;

  /// No description provided for @seBkRestoreNew.
  ///
  /// In en, this message translates to:
  /// **'Restore to a new workspace'**
  String get seBkRestoreNew;

  /// No description provided for @evManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get evManual;

  /// No description provided for @evAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get evAutomatic;

  /// No description provided for @seWaLogTitle.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp message log'**
  String get seWaLogTitle;

  /// No description provided for @seWaNoMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages yet.'**
  String get seWaNoMessages;

  /// No description provided for @seWaError.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String seWaError(String error);

  /// No description provided for @seWaLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load WhatsApp settings.'**
  String get seWaLoadFailed;

  /// No description provided for @seWaHelp.
  ///
  /// In en, this message translates to:
  /// **'Send what happened from WhatsApp; it becomes a draft here that someone approves. Uses the official WhatsApp Business Cloud API.'**
  String get seWaHelp;

  /// No description provided for @seWaNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected yet.'**
  String get seWaNotConnected;

  /// No description provided for @seWaBusinessNumber.
  ///
  /// In en, this message translates to:
  /// **'Business number: {number} · {state}'**
  String seWaBusinessNumber(String number, String state);

  /// No description provided for @seWaOn.
  ///
  /// In en, this message translates to:
  /// **'on'**
  String get seWaOn;

  /// No description provided for @seWaOff.
  ///
  /// In en, this message translates to:
  /// **'off'**
  String get seWaOff;

  /// No description provided for @seWaWebhook.
  ///
  /// In en, this message translates to:
  /// **'Webhook URL (public HTTPS address of this server)'**
  String get seWaWebhook;

  /// No description provided for @seWaVerifyToken.
  ///
  /// In en, this message translates to:
  /// **'Verify token'**
  String get seWaVerifyToken;

  /// No description provided for @seWaUpdateConn.
  ///
  /// In en, this message translates to:
  /// **'Update connection'**
  String get seWaUpdateConn;

  /// No description provided for @seWaConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect WhatsApp Business'**
  String get seWaConnect;

  /// No description provided for @seWaMessageLog.
  ///
  /// In en, this message translates to:
  /// **'Message log'**
  String get seWaMessageLog;

  /// No description provided for @seWaMyPhone.
  ///
  /// In en, this message translates to:
  /// **'My phone'**
  String get seWaMyPhone;

  /// No description provided for @seWaNeedAdmin.
  ///
  /// In en, this message translates to:
  /// **'An owner or admin needs to connect WhatsApp first.'**
  String get seWaNeedAdmin;

  /// No description provided for @seWaLinked.
  ///
  /// In en, this message translates to:
  /// **'Linked: {phone}'**
  String seWaLinked(String phone);

  /// No description provided for @seWaUnlink.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get seWaUnlink;

  /// No description provided for @seWaMyNumber.
  ///
  /// In en, this message translates to:
  /// **'My WhatsApp number'**
  String get seWaMyNumber;

  /// No description provided for @seWaGetCode.
  ///
  /// In en, this message translates to:
  /// **'Get link code'**
  String get seWaGetCode;

  /// No description provided for @seWaCode.
  ///
  /// In en, this message translates to:
  /// **'Code: {code}'**
  String seWaCode(String code);

  /// No description provided for @seWaInstructions.
  ///
  /// In en, this message translates to:
  /// **'Send this code in a WhatsApp message to the business number from your phone.'**
  String get seWaInstructions;

  /// No description provided for @seWaSentIt.
  ///
  /// In en, this message translates to:
  /// **'I sent it, check again'**
  String get seWaSentIt;

  /// No description provided for @seCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get seCopy;

  /// No description provided for @seWaConnTitle.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp Business connection'**
  String get seWaConnTitle;

  /// No description provided for @seWaConnFallback.
  ///
  /// In en, this message translates to:
  /// **'Could not save the connection.'**
  String get seWaConnFallback;

  /// No description provided for @seWaNeedPhoneId.
  ///
  /// In en, this message translates to:
  /// **'Enter the numeric Phone number ID from Meta.'**
  String get seWaNeedPhoneId;

  /// No description provided for @seWaNeedToken.
  ///
  /// In en, this message translates to:
  /// **'Paste the access token.'**
  String get seWaNeedToken;

  /// No description provided for @seWaNeedSecret.
  ///
  /// In en, this message translates to:
  /// **'Paste the app secret.'**
  String get seWaNeedSecret;

  /// No description provided for @seWaConnHelp.
  ///
  /// In en, this message translates to:
  /// **'From Meta for Developers → your app → WhatsApp → API Setup. Token and secret are stored encrypted.'**
  String get seWaConnHelp;

  /// No description provided for @seWaPhoneId.
  ///
  /// In en, this message translates to:
  /// **'Phone number ID'**
  String get seWaPhoneId;

  /// No description provided for @seWaBusinessPhone.
  ///
  /// In en, this message translates to:
  /// **'Business phone (shown to members)'**
  String get seWaBusinessPhone;

  /// No description provided for @seWaToken.
  ///
  /// In en, this message translates to:
  /// **'Permanent access token'**
  String get seWaToken;

  /// No description provided for @seWaSecret.
  ///
  /// In en, this message translates to:
  /// **'App secret'**
  String get seWaSecret;

  /// No description provided for @seWaEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get seWaEnabled;

  /// No description provided for @aiTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant'**
  String get aiTitle;

  /// No description provided for @aiSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Write in English, Urdu or Roman Urdu. The assistant prepares a draft; you check it and approve. Nothing is saved without your approval.'**
  String get aiSubtitle;

  /// No description provided for @aiFailed.
  ///
  /// In en, this message translates to:
  /// **'The assistant could not create a draft.'**
  String get aiFailed;

  /// No description provided for @aiHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. \"Sold 2 goats for 90,000, cash received\" or \"Sultan weighs 42 kg\"'**
  String get aiHint;

  /// No description provided for @aiVoiceFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start voice input: {reason} Please type instead.'**
  String aiVoiceFailed(String reason);

  /// No description provided for @aiCreateDraft.
  ///
  /// In en, this message translates to:
  /// **'Create draft'**
  String get aiCreateDraft;

  /// No description provided for @aiReadReceipt.
  ///
  /// In en, this message translates to:
  /// **'Read a receipt'**
  String get aiReadReceipt;

  /// No description provided for @aiTabReview.
  ///
  /// In en, this message translates to:
  /// **'To review'**
  String get aiTabReview;

  /// No description provided for @aiTabApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get aiTabApproved;

  /// No description provided for @aiTabRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get aiTabRejected;

  /// No description provided for @aiDraftsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load drafts.'**
  String get aiDraftsFailed;

  /// No description provided for @aiNoDrafts.
  ///
  /// In en, this message translates to:
  /// **'No drafts waiting for review.'**
  String get aiNoDrafts;

  /// No description provided for @aiNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get aiNothing;

  /// No description provided for @drApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved and saved.'**
  String get drApproved;

  /// No description provided for @drApproveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not approve this draft.'**
  String get drApproveFailed;

  /// No description provided for @drRejectFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not reject this draft.'**
  String get drRejectFailed;

  /// No description provided for @drOptional.
  ///
  /// In en, this message translates to:
  /// **'{label} (optional)'**
  String drOptional(String label);

  /// No description provided for @drChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose…'**
  String get drChoose;

  /// No description provided for @drSourceWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp {phone}'**
  String drSourceWhatsapp(String phone);

  /// No description provided for @drSourceWhatsappPlain.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get drSourceWhatsappPlain;

  /// No description provided for @drSourceReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get drSourceReceipt;

  /// No description provided for @drSourceTyped.
  ///
  /// In en, this message translates to:
  /// **'Typed'**
  String get drSourceTyped;

  /// No description provided for @drSourceLine.
  ///
  /// In en, this message translates to:
  /// **'{source} · {when}'**
  String drSourceLine(String source, String when);

  /// No description provided for @drCheckValues.
  ///
  /// In en, this message translates to:
  /// **'Check the values below carefully before approving.'**
  String get drCheckValues;

  /// No description provided for @drAmountLine.
  ///
  /// In en, this message translates to:
  /// **'Amount {value}'**
  String drAmountLine(String value);

  /// No description provided for @drRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected: {reason}'**
  String drRejected(String reason);

  /// No description provided for @drRejectedPlain.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get drRejectedPlain;

  /// No description provided for @drReceivedInto.
  ///
  /// In en, this message translates to:
  /// **'Received into'**
  String get drReceivedInto;

  /// No description provided for @drPaidFrom.
  ///
  /// In en, this message translates to:
  /// **'Paid from'**
  String get drPaidFrom;

  /// No description provided for @drCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get drCategory;

  /// No description provided for @drAnimal.
  ///
  /// In en, this message translates to:
  /// **'Animal'**
  String get drAnimal;

  /// No description provided for @drLand.
  ///
  /// In en, this message translates to:
  /// **'Land'**
  String get drLand;

  /// No description provided for @drMemo.
  ///
  /// In en, this message translates to:
  /// **'Memo'**
  String get drMemo;

  /// No description provided for @drType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get drType;

  /// No description provided for @drDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get drDescription;

  /// No description provided for @drMedicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get drMedicine;

  /// No description provided for @drNextDue.
  ///
  /// In en, this message translates to:
  /// **'Next due'**
  String get drNextDue;

  /// No description provided for @drWeightKg.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get drWeightKg;

  /// No description provided for @drApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve & save'**
  String get drApprove;

  /// No description provided for @drReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get drReject;

  /// No description provided for @drSummaryMoney.
  ///
  /// In en, this message translates to:
  /// **'{kind} {amount}'**
  String drSummaryMoney(String kind, String amount);

  /// No description provided for @hpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get hpTitle;

  /// No description provided for @hpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A quick guide to the app\'s modules.'**
  String get hpSubtitle;

  /// No description provided for @hpT1.
  ///
  /// In en, this message translates to:
  /// **'Recording income & expenses'**
  String get hpT1;

  /// No description provided for @hpB1.
  ///
  /// In en, this message translates to:
  /// **'Use the Quick Actions tile or Bank & Accounts screen to record a transaction. The app posts a correct double-entry journal entry for you automatically.'**
  String get hpB1;

  /// No description provided for @hpT2.
  ///
  /// In en, this message translates to:
  /// **'Managing your herd'**
  String get hpT2;

  /// No description provided for @hpB2.
  ///
  /// In en, this message translates to:
  /// **'Add animals, health records, and breeding events from the Goats screen. The dashboard shows what is due in the next 30 days.'**
  String get hpB2;

  /// No description provided for @hpT3.
  ///
  /// In en, this message translates to:
  /// **'Agriculture & land'**
  String get hpT3;

  /// No description provided for @hpB3.
  ///
  /// In en, this message translates to:
  /// **'Track crops from planting to harvest on the Agriculture screen, and manage parcels, tenure, and leases under Land Records.'**
  String get hpB3;

  /// No description provided for @hpT4.
  ///
  /// In en, this message translates to:
  /// **'Backups'**
  String get hpT4;

  /// No description provided for @hpB4.
  ///
  /// In en, this message translates to:
  /// **'Go to Settings to take a manual backup, restore from one, or review automatic daily backups.'**
  String get hpB4;

  /// No description provided for @hpT5.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant & WhatsApp'**
  String get hpT5;

  /// No description provided for @hpB5.
  ///
  /// In en, this message translates to:
  /// **'Send a text or receipt photo to the AI Assistant, or message your linked WhatsApp number, to get a draft record for you to review and approve.'**
  String get hpB5;

  /// No description provided for @abTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get abTitle;

  /// No description provided for @abTagline.
  ///
  /// In en, this message translates to:
  /// **'Goat & Agriculture Manager'**
  String get abTagline;

  /// No description provided for @abVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get abVersion;

  /// No description provided for @abPlatform.
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get abPlatform;

  /// No description provided for @abPlatformValue.
  ///
  /// In en, this message translates to:
  /// **'Web, Windows, Android, iOS'**
  String get abPlatformValue;

  /// No description provided for @abModules.
  ///
  /// In en, this message translates to:
  /// **'Modules'**
  String get abModules;

  /// No description provided for @abModulesValue.
  ///
  /// In en, this message translates to:
  /// **'Finance, Goat Farm, Agriculture, Land, Inventory, Milk Records, Staff, Reports, WhatsApp, AI Assistant, Backup'**
  String get abModulesValue;

  /// No description provided for @amTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin Console'**
  String get amTitle;

  /// No description provided for @amSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Platform-wide administration. Changing status or roles requires the Super Admin Owner role with MFA enabled.'**
  String get amSubtitle;

  /// No description provided for @amTabWorkspaces.
  ///
  /// In en, this message translates to:
  /// **'Workspaces'**
  String get amTabWorkspaces;

  /// No description provided for @amTabUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get amTabUsers;

  /// No description provided for @amTabLogs.
  ///
  /// In en, this message translates to:
  /// **'System Logs'**
  String get amTabLogs;

  /// No description provided for @amWsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load workspaces.'**
  String get amWsFailed;

  /// No description provided for @amNoWs.
  ///
  /// In en, this message translates to:
  /// **'No workspaces exist yet.'**
  String get amNoWs;

  /// No description provided for @amRoleCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {role}'**
  String amRoleCount(int count, String role);

  /// No description provided for @amWsLine1.
  ///
  /// In en, this message translates to:
  /// **'{slug} · {count} member(s){roles}'**
  String amWsLine1(String slug, int count, String roles);

  /// No description provided for @amWsOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner: {name}'**
  String amWsOwner(String name);

  /// No description provided for @amWsLine3.
  ///
  /// In en, this message translates to:
  /// **'Created {date} · {animals} animal(s) · {parcels} parcel(s) · {transactions} transaction(s)'**
  String amWsLine3(String date, int animals, int parcels, int transactions);

  /// No description provided for @amFeatureFlags.
  ///
  /// In en, this message translates to:
  /// **'Feature flags'**
  String get amFeatureFlags;

  /// No description provided for @amUsersFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load users.'**
  String get amUsersFailed;

  /// No description provided for @amNoWorkspaces.
  ///
  /// In en, this message translates to:
  /// **'No workspaces'**
  String get amNoWorkspaces;

  /// No description provided for @amUserLine1.
  ///
  /// In en, this message translates to:
  /// **'{email} · {role}{mfa} · {lang}'**
  String amUserLine1(String email, String role, String mfa, String lang);

  /// No description provided for @amMfaOn.
  ///
  /// In en, this message translates to:
  /// **' · MFA on'**
  String get amMfaOn;

  /// No description provided for @amLangEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get amLangEn;

  /// No description provided for @amLangUr.
  ///
  /// In en, this message translates to:
  /// **'Urdu'**
  String get amLangUr;

  /// No description provided for @amJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined {date}'**
  String amJoined(String date);

  /// No description provided for @amLastLogin.
  ///
  /// In en, this message translates to:
  /// **' · Last login {date}'**
  String amLastLogin(String date);

  /// No description provided for @amNeverLogged.
  ///
  /// In en, this message translates to:
  /// **' · Never logged in'**
  String get amNeverLogged;

  /// No description provided for @amResetCodeTip.
  ///
  /// In en, this message translates to:
  /// **'Generate password reset code'**
  String get amResetCodeTip;

  /// No description provided for @amOwnerLocked.
  ///
  /// In en, this message translates to:
  /// **'The owner account cannot be modified here'**
  String get amOwnerLocked;

  /// No description provided for @amFilterHint.
  ///
  /// In en, this message translates to:
  /// **'Filter by action'**
  String get amFilterHint;

  /// No description provided for @amApplyFilter.
  ///
  /// In en, this message translates to:
  /// **'Apply filter'**
  String get amApplyFilter;

  /// No description provided for @amRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get amRefresh;

  /// No description provided for @amLogsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the system log.'**
  String get amLogsFailed;

  /// No description provided for @amNoLogs.
  ///
  /// In en, this message translates to:
  /// **'No log entries match.'**
  String get amNoLogs;

  /// No description provided for @amPlatformLevel.
  ///
  /// In en, this message translates to:
  /// **'platform-level'**
  String get amPlatformLevel;

  /// No description provided for @amSystem.
  ///
  /// In en, this message translates to:
  /// **'system'**
  String get amSystem;

  /// No description provided for @amResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Password reset code'**
  String get amResetTitle;

  /// No description provided for @amResetBody.
  ///
  /// In en, this message translates to:
  /// **'Read this code out to {email} (phone, WhatsApp, etc.):'**
  String amResetBody(String email);

  /// No description provided for @amExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires at {time} (1 hour from now).'**
  String amExpires(String time);

  /// No description provided for @amFlagsTitle.
  ///
  /// In en, this message translates to:
  /// **'Feature flags — {name}'**
  String amFlagsTitle(String name);

  /// No description provided for @amFlagsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load flags.'**
  String get amFlagsFailed;

  /// No description provided for @amActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Action failed.'**
  String get amActionFailed;

  /// No description provided for @amFlagCrops.
  ///
  /// In en, this message translates to:
  /// **'Agriculture'**
  String get amFlagCrops;

  /// No description provided for @fpEnterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get fpEnterEmail;

  /// No description provided for @fpFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not process that right now.'**
  String get fpFailed;

  /// No description provided for @fpEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code'**
  String get fpEnterCode;

  /// No description provided for @fpPwShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 12 characters long'**
  String get fpPwShort;

  /// No description provided for @fpDone.
  ///
  /// In en, this message translates to:
  /// **'Password reset. You can log in with your new password now.'**
  String get fpDone;

  /// No description provided for @fpInvalid.
  ///
  /// In en, this message translates to:
  /// **'That code is invalid or has expired.'**
  String get fpInvalid;

  /// No description provided for @fpTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get fpTitle;

  /// No description provided for @fpBack.
  ///
  /// In en, this message translates to:
  /// **'Back to login'**
  String get fpBack;

  /// No description provided for @fpIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter your account email. If this app has email set up, you will receive a code. If not, ask your workspace admin or Super Admin for a code.'**
  String get fpIntro;

  /// No description provided for @fpRequest.
  ///
  /// In en, this message translates to:
  /// **'Request a reset code'**
  String get fpRequest;

  /// No description provided for @fpRequested.
  ///
  /// In en, this message translates to:
  /// **'A 6-digit code was requested for {email}.'**
  String fpRequested(String email);

  /// No description provided for @fpCodeField.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get fpCodeField;

  /// No description provided for @fpReset.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get fpReset;

  /// No description provided for @fpDifferentEmail.
  ///
  /// In en, this message translates to:
  /// **'Use a different email'**
  String get fpDifferentEmail;

  /// No description provided for @loginForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get loginForgot;

  /// No description provided for @wsMinChars.
  ///
  /// In en, this message translates to:
  /// **'Enter at least 2 characters'**
  String get wsMinChars;

  /// No description provided for @rmChannel.
  ///
  /// In en, this message translates to:
  /// **'Farm reminders'**
  String get rmChannel;

  /// No description provided for @rmChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Vaccine, breeding and stock reminders'**
  String get rmChannelDesc;

  /// No description provided for @rmTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders are on'**
  String get rmTestTitle;

  /// No description provided for @rmTestBody.
  ///
  /// In en, this message translates to:
  /// **'You will get reminders like this for vaccines, breeding and low stock.'**
  String get rmTestBody;

  /// No description provided for @rmHealthDue.
  ///
  /// In en, this message translates to:
  /// **'Due: {type}'**
  String rmHealthDue(String type);

  /// No description provided for @rmHealthOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue: {type}'**
  String rmHealthOverdue(String type);

  /// No description provided for @rmKiddingTitle.
  ///
  /// In en, this message translates to:
  /// **'Expected kidding'**
  String get rmKiddingTitle;

  /// No description provided for @rmKiddingBody.
  ///
  /// In en, this message translates to:
  /// **'{dam} is due to kid'**
  String rmKiddingBody(String dam);

  /// No description provided for @rmLowTitle.
  ///
  /// In en, this message translates to:
  /// **'Running low: {name}'**
  String rmLowTitle(String name);

  /// No description provided for @rmLowBody.
  ///
  /// In en, this message translates to:
  /// **'Only {qty} {unit} left (below {threshold} {unit})'**
  String rmLowBody(String qty, String unit, String threshold);

  /// No description provided for @rmFeedTitle.
  ///
  /// In en, this message translates to:
  /// **'Feeding time'**
  String get rmFeedTitle;

  /// No description provided for @rmFeedBody.
  ///
  /// In en, this message translates to:
  /// **'Time to feed the animals.'**
  String get rmFeedBody;

  /// No description provided for @apPhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not set the photo.'**
  String get apPhotoFailed;

  /// No description provided for @authTestMfa.
  ///
  /// In en, this message translates to:
  /// **'The test account requires a verification code.'**
  String get authTestMfa;

  /// No description provided for @wsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load workspaces. Check your connection and try again.'**
  String get wsLoadFailed;

  /// No description provided for @timeAm.
  ///
  /// In en, this message translates to:
  /// **'AM'**
  String get timeAm;

  /// No description provided for @timePm.
  ///
  /// In en, this message translates to:
  /// **'PM'**
  String get timePm;

  /// No description provided for @memoReversal.
  ///
  /// In en, this message translates to:
  /// **'Reversal'**
  String get memoReversal;

  /// No description provided for @memoReversalOf.
  ///
  /// In en, this message translates to:
  /// **'Reversal of: {memo}'**
  String memoReversalOf(String memo);

  /// No description provided for @deviceAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android device'**
  String get deviceAndroid;

  /// No description provided for @deviceIos.
  ///
  /// In en, this message translates to:
  /// **'iPhone/iPad'**
  String get deviceIos;

  /// No description provided for @deviceWindows.
  ///
  /// In en, this message translates to:
  /// **'Windows PC'**
  String get deviceWindows;

  /// No description provided for @deviceMac.
  ///
  /// In en, this message translates to:
  /// **'Mac'**
  String get deviceMac;

  /// No description provided for @deviceLinux.
  ///
  /// In en, this message translates to:
  /// **'Linux PC'**
  String get deviceLinux;

  /// No description provided for @deviceWeb.
  ///
  /// In en, this message translates to:
  /// **'Web browser'**
  String get deviceWeb;

  /// No description provided for @deviceOther.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get deviceOther;

  /// No description provided for @acctHhCash.
  ///
  /// In en, this message translates to:
  /// **'Household Cash'**
  String get acctHhCash;

  /// No description provided for @acctHhBank.
  ///
  /// In en, this message translates to:
  /// **'Household Bank Account'**
  String get acctHhBank;

  /// No description provided for @acctSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get acctSalary;

  /// No description provided for @acctHhOtherIncome.
  ///
  /// In en, this message translates to:
  /// **'Other Household Income'**
  String get acctHhOtherIncome;

  /// No description provided for @acctGroceries.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get acctGroceries;

  /// No description provided for @acctUtilities.
  ///
  /// In en, this message translates to:
  /// **'Utilities'**
  String get acctUtilities;

  /// No description provided for @acctMedical.
  ///
  /// In en, this message translates to:
  /// **'Medical'**
  String get acctMedical;

  /// No description provided for @acctEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get acctEducation;

  /// No description provided for @acctTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get acctTransport;

  /// No description provided for @acctHhOtherExpense.
  ///
  /// In en, this message translates to:
  /// **'Other Household Expense'**
  String get acctHhOtherExpense;

  /// No description provided for @rpFormatCsv.
  ///
  /// In en, this message translates to:
  /// **'CSV'**
  String get rpFormatCsv;

  /// No description provided for @rpFormatPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get rpFormatPdf;

  /// No description provided for @aiModelOpus.
  ///
  /// In en, this message translates to:
  /// **'Claude Opus 5.5 (most capable)'**
  String get aiModelOpus;

  /// No description provided for @aiModelSonnet.
  ///
  /// In en, this message translates to:
  /// **'Claude Sonnet 5.5 (faster, lower cost)'**
  String get aiModelSonnet;

  /// No description provided for @aiModelHaiku.
  ///
  /// In en, this message translates to:
  /// **'Claude Haiku 5.5 (fastest, lowest cost)'**
  String get aiModelHaiku;

  /// No description provided for @searchGroupMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get searchGroupMenu;

  /// No description provided for @ctDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this contact?'**
  String get ctDeleteTitle;

  /// No description provided for @ctDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will be removed from your customers and suppliers. Past transactions and invoices stay on record.'**
  String ctDeleteBody(String name);

  /// No description provided for @ctDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete this contact.'**
  String get ctDeleteFailed;

  /// No description provided for @ctDeleted.
  ///
  /// In en, this message translates to:
  /// **'Contact deleted.'**
  String get ctDeleted;

  /// No description provided for @ctHasHistory.
  ///
  /// In en, this message translates to:
  /// **'This contact has transactions or invoices, so it cannot be deleted. Mark it inactive instead.'**
  String get ctHasHistory;

  /// No description provided for @adDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this animal?'**
  String get adDeleteTitle;

  /// No description provided for @adDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'{tag} will be removed together with its health, weight and milk records. This cannot be undone.'**
  String adDeleteBody(String tag);

  /// No description provided for @adDeleted.
  ///
  /// In en, this message translates to:
  /// **'Animal deleted.'**
  String get adDeleted;

  /// No description provided for @adDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete this animal.'**
  String get adDeleteFailed;

  /// No description provided for @adHasHistory.
  ///
  /// In en, this message translates to:
  /// **'This animal has transactions, breeding records, offspring or documents, so it cannot be deleted. Mark it sold or deceased instead.'**
  String get adHasHistory;

  /// No description provided for @seFonts.
  ///
  /// In en, this message translates to:
  /// **'Fonts'**
  String get seFonts;

  /// No description provided for @seFontsHelp.
  ///
  /// In en, this message translates to:
  /// **'Make the text of the whole app smaller or larger. The change is saved on this device.'**
  String get seFontsHelp;

  /// No description provided for @seFontSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get seFontSize;

  /// No description provided for @seFontSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get seFontSmall;

  /// No description provided for @seFontNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get seFontNormal;

  /// No description provided for @seFontLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get seFontLarge;

  /// No description provided for @seFontXLarge.
  ///
  /// In en, this message translates to:
  /// **'Extra large'**
  String get seFontXLarge;

  /// No description provided for @seFontSample.
  ///
  /// In en, this message translates to:
  /// **'Sample: Total Goats 24 · Active accounts 3'**
  String get seFontSample;

  /// No description provided for @seFontReset.
  ///
  /// In en, this message translates to:
  /// **'Back to normal'**
  String get seFontReset;

  /// No description provided for @ncTabTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get ncTabTasks;

  /// No description provided for @ncTabCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get ncTabCustomers;

  /// No description provided for @ncAllCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'You are all caught up.'**
  String get ncAllCaughtUp;

  /// No description provided for @seBranding.
  ///
  /// In en, this message translates to:
  /// **'Logo & pictures'**
  String get seBranding;

  /// No description provided for @seBrandingHelp.
  ///
  /// In en, this message translates to:
  /// **'Change the logo and the pictures shown in the app. No coding needed: choose a picture and it appears everywhere.'**
  String get seBrandingHelp;

  /// No description provided for @brSlotLogo.
  ///
  /// In en, this message translates to:
  /// **'Logo (side menu)'**
  String get brSlotLogo;

  /// No description provided for @brSlotHero.
  ///
  /// In en, this message translates to:
  /// **'Dashboard banner'**
  String get brSlotHero;

  /// No description provided for @brSlotGoat.
  ///
  /// In en, this message translates to:
  /// **'Goats card picture'**
  String get brSlotGoat;

  /// No description provided for @brSlotCrops.
  ///
  /// In en, this message translates to:
  /// **'Agriculture card picture'**
  String get brSlotCrops;

  /// No description provided for @brChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose picture'**
  String get brChoose;

  /// No description provided for @brReplace.
  ///
  /// In en, this message translates to:
  /// **'Change picture'**
  String get brReplace;

  /// No description provided for @brRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get brRemove;

  /// No description provided for @brUsingDefault.
  ///
  /// In en, this message translates to:
  /// **'Using the default picture'**
  String get brUsingDefault;

  /// No description provided for @brUsingCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom picture'**
  String get brUsingCustom;

  /// No description provided for @brMonogram.
  ///
  /// In en, this message translates to:
  /// **'Monogram'**
  String get brMonogram;

  /// No description provided for @brMonogramHelp.
  ///
  /// In en, this message translates to:
  /// **'Up to 3 letters shown instead of the logo until you upload a logo picture.'**
  String get brMonogramHelp;

  /// No description provided for @brMonogramSave.
  ///
  /// In en, this message translates to:
  /// **'Save monogram'**
  String get brMonogramSave;

  /// No description provided for @brSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get brSaved;

  /// No description provided for @brRemoved.
  ///
  /// In en, this message translates to:
  /// **'Picture removed.'**
  String get brRemoved;

  /// No description provided for @brUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save this picture.'**
  String get brUploadFailed;

  /// No description provided for @brTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This picture is too large even after shrinking. Choose a smaller one.'**
  String get brTooLarge;

  /// No description provided for @brBadImage.
  ///
  /// In en, this message translates to:
  /// **'This file is not a picture the app can read. Use JPG, PNG or WEBP.'**
  String get brBadImage;

  /// No description provided for @brOwnerOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the owner or an admin can change the logo and pictures.'**
  String get brOwnerOnly;

  /// No description provided for @dbCustomize.
  ///
  /// In en, this message translates to:
  /// **'Customize'**
  String get dbCustomize;

  /// No description provided for @dbCustomizeHint.
  ///
  /// In en, this message translates to:
  /// **'Drag the cards to rearrange them, resize or hide any card.'**
  String get dbCustomizeHint;

  /// No description provided for @dbGoodDay.
  ///
  /// In en, this message translates to:
  /// **'Today at your farm'**
  String get dbGoodDay;

  /// No description provided for @dbKpiTitle.
  ///
  /// In en, this message translates to:
  /// **'Key figures'**
  String get dbKpiTitle;

  /// No description provided for @dbChartEmpty.
  ///
  /// In en, this message translates to:
  /// **'No income or expenses yet. The chart appears after your first transaction.'**
  String get dbChartEmpty;

  /// No description provided for @dbArrange.
  ///
  /// In en, this message translates to:
  /// **'Arrange'**
  String get dbArrange;

  /// No description provided for @dbArrangeDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get dbArrangeDone;

  /// No description provided for @seMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get seMenu;

  /// No description provided for @seMenuHelp.
  ///
  /// In en, this message translates to:
  /// **'Drag the handle to change the order of the menu and use the switch to hide a page. Dashboard and Settings always stay.'**
  String get seMenuHelp;

  /// No description provided for @seMenuReset.
  ///
  /// In en, this message translates to:
  /// **'Restore default menu'**
  String get seMenuReset;

  /// No description provided for @seAccent.
  ///
  /// In en, this message translates to:
  /// **'Accent colour'**
  String get seAccent;

  /// No description provided for @seAccentHelp.
  ///
  /// In en, this message translates to:
  /// **'Pick the colour used for buttons, highlights and the active menu item.'**
  String get seAccentHelp;

  /// No description provided for @seAccentDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get seAccentDefault;

  /// No description provided for @seTabWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Workspace'**
  String get seTabWorkspace;

  /// No description provided for @seTabSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get seTabSecurity;

  /// No description provided for @chwTabGoat.
  ///
  /// In en, this message translates to:
  /// **'Goat Farm'**
  String get chwTabGoat;

  /// No description provided for @chwTabAgri.
  ///
  /// In en, this message translates to:
  /// **'Agriculture'**
  String get chwTabAgri;

  /// No description provided for @chwTabDomestic.
  ///
  /// In en, this message translates to:
  /// **'Domestic Management'**
  String get chwTabDomestic;

  /// No description provided for @chwTabStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get chwTabStaff;

  /// No description provided for @chwTabCalc.
  ///
  /// In en, this message translates to:
  /// **'Calculator'**
  String get chwTabCalc;

  /// No description provided for @chwTabWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get chwTabWhatsapp;

  /// No description provided for @chwLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get chwLogin;

  /// No description provided for @chwLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get chwLogout;

  /// No description provided for @chwSignedIn.
  ///
  /// In en, this message translates to:
  /// **'You are signed in'**
  String get chwSignedIn;

  /// No description provided for @chwSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get chwSearch;

  /// No description provided for @chwNotifHeading.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get chwNotifHeading;

  /// No description provided for @chwNotif1Title.
  ///
  /// In en, this message translates to:
  /// **'Goat Farm'**
  String get chwNotif1Title;

  /// No description provided for @chwNotif1Body.
  ///
  /// In en, this message translates to:
  /// **'2 new vaccinations'**
  String get chwNotif1Body;

  /// No description provided for @chwNotif2Title.
  ///
  /// In en, this message translates to:
  /// **'Agriculture'**
  String get chwNotif2Title;

  /// No description provided for @chwNotif2Body.
  ///
  /// In en, this message translates to:
  /// **'Crop spray scheduled tomorrow'**
  String get chwNotif2Body;

  /// No description provided for @chwNotif3Title.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get chwNotif3Title;

  /// No description provided for @chwNotif3Body.
  ///
  /// In en, this message translates to:
  /// **'Leave request pending'**
  String get chwNotif3Body;

  /// No description provided for @chwNotif4Title.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get chwNotif4Title;

  /// No description provided for @chwNotif4Body.
  ///
  /// In en, this message translates to:
  /// **'Feed stock low'**
  String get chwNotif4Body;

  /// No description provided for @chwBankHeading.
  ///
  /// In en, this message translates to:
  /// **'Bank Management'**
  String get chwBankHeading;

  /// No description provided for @chwBankSummary.
  ///
  /// In en, this message translates to:
  /// **'Bank Accounts Summary'**
  String get chwBankSummary;

  /// No description provided for @chwTotalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total Balance'**
  String get chwTotalBalance;

  /// No description provided for @chwViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get chwViewDetails;

  /// No description provided for @chwWeather.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get chwWeather;

  /// No description provided for @chwWeatherLine1.
  ///
  /// In en, this message translates to:
  /// **'28°C • Partly Cloudy'**
  String get chwWeatherLine1;

  /// No description provided for @chwWeatherLine2.
  ///
  /// In en, this message translates to:
  /// **'Humidity 62%'**
  String get chwWeatherLine2;

  /// No description provided for @chwTips.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get chwTips;

  /// No description provided for @chwTipsLine1.
  ///
  /// In en, this message translates to:
  /// **'Winter fodder care'**
  String get chwTipsLine1;

  /// No description provided for @chwTipsLine2.
  ///
  /// In en, this message translates to:
  /// **'Feed more dry hay'**
  String get chwTipsLine2;

  /// No description provided for @chwShortcut.
  ///
  /// In en, this message translates to:
  /// **'Shortcut'**
  String get chwShortcut;

  /// No description provided for @chwShortcutLine1.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get chwShortcutLine1;

  /// No description provided for @chwShortcutLine2.
  ///
  /// In en, this message translates to:
  /// **'Quick entry'**
  String get chwShortcutLine2;

  /// No description provided for @chwNavHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get chwNavHome;

  /// No description provided for @chwNavFarm.
  ///
  /// In en, this message translates to:
  /// **'Farm'**
  String get chwNavFarm;

  /// No description provided for @chwNavAi.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get chwNavAi;

  /// No description provided for @chwNavBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get chwNavBank;

  /// No description provided for @chwNavAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get chwNavAlerts;

  /// No description provided for @chwNavSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get chwNavSettings;

  /// No description provided for @chwTestMode.
  ///
  /// In en, this message translates to:
  /// **'Test Mode - Offline Preview'**
  String get chwTestMode;

  /// No description provided for @chwWhatsappEmpty.
  ///
  /// In en, this message translates to:
  /// **'No chats yet'**
  String get chwWhatsappEmpty;

  /// No description provided for @chwNavConnectAi.
  ///
  /// In en, this message translates to:
  /// **'Connect AI'**
  String get chwNavConnectAi;

  /// No description provided for @navScanner.
  ///
  /// In en, this message translates to:
  /// **'Scanner'**
  String get navScanner;

  /// No description provided for @scSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scan papers, receipts and photos and save them in the right folder.'**
  String get scSubtitle;

  /// No description provided for @scScanDocument.
  ///
  /// In en, this message translates to:
  /// **'Scan document'**
  String get scScanDocument;

  /// No description provided for @scFromGallery.
  ///
  /// In en, this message translates to:
  /// **'From gallery'**
  String get scFromGallery;

  /// No description provided for @scReadQr.
  ///
  /// In en, this message translates to:
  /// **'Read QR / barcode'**
  String get scReadQr;

  /// No description provided for @scPages.
  ///
  /// In en, this message translates to:
  /// **'Pages: {count}'**
  String scPages(int count);

  /// No description provided for @scFolder.
  ///
  /// In en, this message translates to:
  /// **'Save to folder'**
  String get scFolder;

  /// No description provided for @scFolderGeneral.
  ///
  /// In en, this message translates to:
  /// **'General documents'**
  String get scFolderGeneral;

  /// No description provided for @scFolderAnimal.
  ///
  /// In en, this message translates to:
  /// **'Goat'**
  String get scFolderAnimal;

  /// No description provided for @scFolderLand.
  ///
  /// In en, this message translates to:
  /// **'Land'**
  String get scFolderLand;

  /// No description provided for @scPickAnimal.
  ///
  /// In en, this message translates to:
  /// **'Choose goat'**
  String get scPickAnimal;

  /// No description provided for @scPickLand.
  ///
  /// In en, this message translates to:
  /// **'Choose land'**
  String get scPickLand;

  /// No description provided for @scNoAnimals.
  ///
  /// In en, this message translates to:
  /// **'No goats yet. Add one in Goat Farm first.'**
  String get scNoAnimals;

  /// No description provided for @scNoLand.
  ///
  /// In en, this message translates to:
  /// **'No land yet. Add a parcel in Land first.'**
  String get scNoLand;

  /// No description provided for @scChooseRecord.
  ///
  /// In en, this message translates to:
  /// **'Choose which record to save under.'**
  String get scChooseRecord;

  /// No description provided for @scTextFound.
  ///
  /// In en, this message translates to:
  /// **'Text found (editable)'**
  String get scTextFound;

  /// No description provided for @scReadingText.
  ///
  /// In en, this message translates to:
  /// **'Reading text…'**
  String get scReadingText;

  /// No description provided for @scSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get scSave;

  /// No description provided for @scSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving page {current} of {total}…'**
  String scSaving(int current, int total);

  /// No description provided for @scSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved {count} page(s) to {folder}.'**
  String scSaved(int count, String folder);

  /// No description provided for @scOpenFolder.
  ///
  /// In en, this message translates to:
  /// **'Open folder'**
  String get scOpenFolder;

  /// No description provided for @scDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get scDiscard;

  /// No description provided for @scPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera access was denied. Allow camera for Chawli Smart Farms in the phone\'s Settings, then try again.'**
  String get scPermissionDenied;

  /// No description provided for @scUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Scanning is not available on this device.'**
  String get scUnavailable;

  /// No description provided for @scFailed.
  ///
  /// In en, this message translates to:
  /// **'Scanning failed: {reason}'**
  String scFailed(String reason);

  /// No description provided for @scNoCodes.
  ///
  /// In en, this message translates to:
  /// **'No QR code or barcode found in this photo.'**
  String get scNoCodes;

  /// No description provided for @scCodesFound.
  ///
  /// In en, this message translates to:
  /// **'Codes found'**
  String get scCodesFound;

  /// No description provided for @scOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Open link'**
  String get scOpenLink;

  /// No description provided for @scCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get scCopy;

  /// No description provided for @scCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get scCopied;

  /// No description provided for @scEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Nothing scanned yet. Tap Scan document to start.'**
  String get scEmptyHint;

  /// No description provided for @waConnection.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get waConnection;

  /// No description provided for @waTestConnection.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get waTestConnection;

  /// No description provided for @waChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get waChecking;

  /// No description provided for @waStatusConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get waStatusConnected;

  /// No description provided for @waStatusDegraded.
  ///
  /// In en, this message translates to:
  /// **'Partly working'**
  String get waStatusDegraded;

  /// No description provided for @waStatusDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get waStatusDisconnected;

  /// No description provided for @waCheckedAt.
  ///
  /// In en, this message translates to:
  /// **'Checked at {time}'**
  String waCheckedAt(String time);

  /// No description provided for @waCheckConfig.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp Business details'**
  String get waCheckConfig;

  /// No description provided for @waCheckEnabled.
  ///
  /// In en, this message translates to:
  /// **'Turned on'**
  String get waCheckEnabled;

  /// No description provided for @waCheckGraph.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp server and access token'**
  String get waCheckGraph;

  /// No description provided for @waCheckWebhook.
  ///
  /// In en, this message translates to:
  /// **'Incoming messages (webhook)'**
  String get waCheckWebhook;

  /// No description provided for @waCheckReplies.
  ///
  /// In en, this message translates to:
  /// **'Replies sent'**
  String get waCheckReplies;

  /// No description provided for @waCheckAi.
  ///
  /// In en, this message translates to:
  /// **'AI for drafts'**
  String get waCheckAi;

  /// No description provided for @waCheckMyLink.
  ///
  /// In en, this message translates to:
  /// **'Your phone linked'**
  String get waCheckMyLink;

  /// No description provided for @waCheckVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice notes'**
  String get waCheckVoice;

  /// No description provided for @waDetailConfigMissing.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp Business details have not been entered'**
  String get waDetailConfigMissing;

  /// No description provided for @waDetailDisabled.
  ///
  /// In en, this message translates to:
  /// **'Turned off in Settings'**
  String get waDetailDisabled;

  /// No description provided for @waDetailNoWebhook.
  ///
  /// In en, this message translates to:
  /// **'No message has reached the webhook yet'**
  String get waDetailNoWebhook;

  /// No description provided for @waDetailNoReplies.
  ///
  /// In en, this message translates to:
  /// **'No replies sent yet'**
  String get waDetailNoReplies;

  /// No description provided for @waDetailReplyFailed.
  ///
  /// In en, this message translates to:
  /// **'Last reply failed'**
  String get waDetailReplyFailed;

  /// No description provided for @waDetailNoAi.
  ///
  /// In en, this message translates to:
  /// **'No AI provider: messages that record something cannot become drafts'**
  String get waDetailNoAi;

  /// No description provided for @waDetailNotLinked.
  ///
  /// In en, this message translates to:
  /// **'Your phone is not linked yet'**
  String get waDetailNotLinked;

  /// No description provided for @waDetailVoiceOff.
  ///
  /// In en, this message translates to:
  /// **'Voice notes are off (no speech-to-text key on the server)'**
  String get waDetailVoiceOff;

  /// No description provided for @waOwnerOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the owner or an admin can check the connection.'**
  String get waOwnerOnly;

  /// No description provided for @waOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open WhatsApp settings'**
  String get waOpenSettings;

  /// No description provided for @waControlTitle.
  ///
  /// In en, this message translates to:
  /// **'Control by voice or text'**
  String get waControlTitle;

  /// No description provided for @waControlHint.
  ///
  /// In en, this message translates to:
  /// **'Ask a question or say what happened, exactly as you would on WhatsApp. Screens open by voice too, e.g. \"goat farm kholo\" or \"scan karo\".'**
  String get waControlHint;

  /// No description provided for @waCommandField.
  ///
  /// In en, this message translates to:
  /// **'Type or speak a command'**
  String get waCommandField;

  /// No description provided for @waSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get waSend;

  /// No description provided for @waYouSaid.
  ///
  /// In en, this message translates to:
  /// **'You said'**
  String get waYouSaid;

  /// No description provided for @waUnderstoodAs.
  ///
  /// In en, this message translates to:
  /// **'Understood as'**
  String get waUnderstoodAs;

  /// No description provided for @waIntentQuery.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get waIntentQuery;

  /// No description provided for @waIntentRecord.
  ///
  /// In en, this message translates to:
  /// **'New record (draft)'**
  String get waIntentRecord;

  /// No description provided for @waIntentBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked for safety'**
  String get waIntentBlocked;

  /// No description provided for @waIntentHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get waIntentHelp;

  /// No description provided for @waIntentLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get waIntentLink;

  /// No description provided for @waIntentOpen.
  ///
  /// In en, this message translates to:
  /// **'Open screen'**
  String get waIntentOpen;

  /// No description provided for @waResultAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get waResultAnswered;

  /// No description provided for @waResultDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft waiting for approval'**
  String get waResultDraft;

  /// No description provided for @waResultBlocked.
  ///
  /// In en, this message translates to:
  /// **'Not done'**
  String get waResultBlocked;

  /// No description provided for @waResultFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get waResultFailed;

  /// No description provided for @waResultOpened.
  ///
  /// In en, this message translates to:
  /// **'Opened'**
  String get waResultOpened;

  /// No description provided for @waReviewDrafts.
  ///
  /// In en, this message translates to:
  /// **'Review drafts'**
  String get waReviewDrafts;

  /// No description provided for @waTry.
  ///
  /// In en, this message translates to:
  /// **'Try:'**
  String get waTry;

  /// No description provided for @tierSuperAdmin.
  ///
  /// In en, this message translates to:
  /// **'Super Admin'**
  String get tierSuperAdmin;

  /// No description provided for @tierAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get tierAdmin;

  /// No description provided for @tierManagerialStaff.
  ///
  /// In en, this message translates to:
  /// **'Managerial Staff'**
  String get tierManagerialStaff;

  /// No description provided for @tierClient.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get tierClient;

  /// No description provided for @tierSuperAdminDesc.
  ///
  /// In en, this message translates to:
  /// **'Full access to the whole system: every workspace, all users and roles, feature switches and the Super Admin Panel.'**
  String get tierSuperAdminDesc;

  /// No description provided for @tierAdminDesc.
  ///
  /// In en, this message translates to:
  /// **'Runs the workspace: people and their roles, settings, backups and the Admin Panel.'**
  String get tierAdminDesc;

  /// No description provided for @tierManagerialStaffDesc.
  ///
  /// In en, this message translates to:
  /// **'Manages the farm work they are allowed: records, animals, crops, accounts and tasks.'**
  String get tierManagerialStaffDesc;

  /// No description provided for @tierClientDesc.
  ///
  /// In en, this message translates to:
  /// **'A view-only account: sees the workspace\'s information but cannot manage people or settings.'**
  String get tierClientDesc;

  /// No description provided for @tierSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {tier}'**
  String tierSignedInAs(String tier);

  /// No description provided for @navAdminPanel.
  ///
  /// In en, this message translates to:
  /// **'Admin Panel'**
  String get navAdminPanel;

  /// No description provided for @navSuperAdminPanel.
  ///
  /// In en, this message translates to:
  /// **'Super Admin Panel'**
  String get navSuperAdminPanel;

  /// No description provided for @amSecWorkspaces.
  ///
  /// In en, this message translates to:
  /// **'Every workspace: turn on or off, feature switches'**
  String get amSecWorkspaces;

  /// No description provided for @amSecWorkspacesRead.
  ///
  /// In en, this message translates to:
  /// **'Every workspace and its size'**
  String get amSecWorkspacesRead;

  /// No description provided for @amSecUsers.
  ///
  /// In en, this message translates to:
  /// **'All accounts: platform role, on or off, reset codes'**
  String get amSecUsers;

  /// No description provided for @amSecUsersRead.
  ///
  /// In en, this message translates to:
  /// **'All accounts and their workspaces'**
  String get amSecUsersRead;

  /// No description provided for @amSecLogs.
  ///
  /// In en, this message translates to:
  /// **'Important actions, newest first'**
  String get amSecLogs;

  /// No description provided for @amPlatformOverview.
  ///
  /// In en, this message translates to:
  /// **'Platform overview'**
  String get amPlatformOverview;

  /// No description provided for @amReadOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'View only: changes here are made by the Super Admin.'**
  String get amReadOnlyNote;

  /// No description provided for @amStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get amStatusActive;

  /// No description provided for @amStatusInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get amStatusInactive;

  /// No description provided for @amChangePlatformRole.
  ///
  /// In en, this message translates to:
  /// **'Change platform role'**
  String get amChangePlatformRole;

  /// No description provided for @apSubtitle.
  ///
  /// In en, this message translates to:
  /// **'People and account tiers of {workspace}'**
  String apSubtitle(String workspace);

  /// No description provided for @apYourAccess.
  ///
  /// In en, this message translates to:
  /// **'Your access'**
  String get apYourAccess;

  /// No description provided for @apTier.
  ///
  /// In en, this message translates to:
  /// **'Account tier'**
  String get apTier;

  /// No description provided for @apWorkspaceRole.
  ///
  /// In en, this message translates to:
  /// **'Workspace role'**
  String get apWorkspaceRole;

  /// No description provided for @apTiers.
  ///
  /// In en, this message translates to:
  /// **'The four account tiers'**
  String get apTiers;

  /// No description provided for @apTiersHelp.
  ///
  /// In en, this message translates to:
  /// **'What each tier may do. The number is how many people of this workspace are in it.'**
  String get apTiersHelp;

  /// No description provided for @apPeople.
  ///
  /// In en, this message translates to:
  /// **'People by tier'**
  String get apPeople;

  /// No description provided for @apPeopleHelpManage.
  ///
  /// In en, this message translates to:
  /// **'Change a person\'s role to move them to another tier. Owners and your own role cannot be changed here.'**
  String get apPeopleHelpManage;

  /// No description provided for @apPeopleHelpView.
  ///
  /// In en, this message translates to:
  /// **'Only the workspace\'s owner or admins can change roles.'**
  String get apPeopleHelpView;

  /// No description provided for @apNoMembers.
  ///
  /// In en, this message translates to:
  /// **'No people in this workspace yet.'**
  String get apNoMembers;

  /// No description provided for @apPlatform.
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get apPlatform;

  /// No description provided for @apPlatformSuperHelp.
  ///
  /// In en, this message translates to:
  /// **'Workspaces, users, platform roles and feature switches of the whole system.'**
  String get apPlatformSuperHelp;

  /// No description provided for @apPlatformAdminHelp.
  ///
  /// In en, this message translates to:
  /// **'See every workspace and account. Changes are made by the Super Admin.'**
  String get apPlatformAdminHelp;

  /// No description provided for @sxGroupYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get sxGroupYou;

  /// No description provided for @sxGroupLook.
  ///
  /// In en, this message translates to:
  /// **'Look'**
  String get sxGroupLook;

  /// No description provided for @sxGroupLayout.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get sxGroupLayout;

  /// No description provided for @sxGroupWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Workspace and security'**
  String get sxGroupWorkspace;

  /// No description provided for @sxGroupAdmin.
  ///
  /// In en, this message translates to:
  /// **'Administration'**
  String get sxGroupAdmin;

  /// No description provided for @sxLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get sxLanguages;

  /// No description provided for @sxStartup.
  ///
  /// In en, this message translates to:
  /// **'Startup and home'**
  String get sxStartup;

  /// No description provided for @sxThemes.
  ///
  /// In en, this message translates to:
  /// **'Themes'**
  String get sxThemes;

  /// No description provided for @sxDayNight.
  ///
  /// In en, this message translates to:
  /// **'Day / Night'**
  String get sxDayNight;

  /// No description provided for @sxDesigns.
  ///
  /// In en, this message translates to:
  /// **'Designs'**
  String get sxDesigns;

  /// No description provided for @sxDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard customization'**
  String get sxDashboard;

  /// No description provided for @sxTouchMove.
  ///
  /// In en, this message translates to:
  /// **'Touch to move tabs'**
  String get sxTouchMove;

  /// No description provided for @sxAccountSub.
  ///
  /// In en, this message translates to:
  /// **'Name, e-mail, password and your account tier'**
  String get sxAccountSub;

  /// No description provided for @sxLanguagesSub.
  ///
  /// In en, this message translates to:
  /// **'English or Urdu; English is the base language'**
  String get sxLanguagesSub;

  /// No description provided for @sxStartupSub.
  ///
  /// In en, this message translates to:
  /// **'Opens on Home in English, no tab preselected'**
  String get sxStartupSub;

  /// No description provided for @sxThemesSub.
  ///
  /// In en, this message translates to:
  /// **'Leather colour of the whole app'**
  String get sxThemesSub;

  /// No description provided for @sxDayNightSub.
  ///
  /// In en, this message translates to:
  /// **'Dark leather or light parchment'**
  String get sxDayNightSub;

  /// No description provided for @sxDesignsSub.
  ///
  /// In en, this message translates to:
  /// **'3D depth, leather texture, reset'**
  String get sxDesignsSub;

  /// No description provided for @sxFontsSub.
  ///
  /// In en, this message translates to:
  /// **'Typeface and text size'**
  String get sxFontsSub;

  /// No description provided for @sxDashboardSub.
  ///
  /// In en, this message translates to:
  /// **'Tile size, order, font and colour'**
  String get sxDashboardSub;

  /// No description provided for @sxTouchMoveSub.
  ///
  /// In en, this message translates to:
  /// **'Rearrange tabs with a long press'**
  String get sxTouchMoveSub;

  /// No description provided for @sxMenuSub.
  ///
  /// In en, this message translates to:
  /// **'Order of the side menu, hide pages'**
  String get sxMenuSub;

  /// No description provided for @sxBrandingSub.
  ///
  /// In en, this message translates to:
  /// **'Logo and pictures'**
  String get sxBrandingSub;

  /// No description provided for @sxNotificationsSub.
  ///
  /// In en, this message translates to:
  /// **'Alerts, reminders, WhatsApp'**
  String get sxNotificationsSub;

  /// No description provided for @sxWorkspaceSub.
  ///
  /// In en, this message translates to:
  /// **'Backup, AI and farming tips'**
  String get sxWorkspaceSub;

  /// No description provided for @sxSecuritySub.
  ///
  /// In en, this message translates to:
  /// **'Two-step sign-in and active sessions'**
  String get sxSecuritySub;

  /// No description provided for @sxAdminPanelSub.
  ///
  /// In en, this message translates to:
  /// **'People and account tiers of this workspace'**
  String get sxAdminPanelSub;

  /// No description provided for @sxSuperAdminPanelSub.
  ///
  /// In en, this message translates to:
  /// **'Workspaces, users, roles and feature switches'**
  String get sxSuperAdminPanelSub;

  /// No description provided for @sxLanguagesHelp.
  ///
  /// In en, this message translates to:
  /// **'The app changes language at once.'**
  String get sxLanguagesHelp;

  /// No description provided for @sxBaseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Base language'**
  String get sxBaseLanguage;

  /// No description provided for @sxEnglishName.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get sxEnglishName;

  /// No description provided for @sxStartInEnglish.
  ///
  /// In en, this message translates to:
  /// **'Start in English'**
  String get sxStartInEnglish;

  /// No description provided for @sxStartInEnglishHelp.
  ///
  /// In en, this message translates to:
  /// **'Always open the app in English, the base language. Turn off to keep the language you used last.'**
  String get sxStartInEnglishHelp;

  /// No description provided for @sxStartupHelp.
  ///
  /// In en, this message translates to:
  /// **'How the app opens.'**
  String get sxStartupHelp;

  /// No description provided for @sxOpensOn.
  ///
  /// In en, this message translates to:
  /// **'Opens on'**
  String get sxOpensOn;

  /// No description provided for @sxStartLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language at start'**
  String get sxStartLanguage;

  /// No description provided for @sxLastUsedLanguage.
  ///
  /// In en, this message translates to:
  /// **'The language used last'**
  String get sxLastUsedLanguage;

  /// No description provided for @sxPreselectedTab.
  ///
  /// In en, this message translates to:
  /// **'Selected tab at start'**
  String get sxPreselectedTab;

  /// No description provided for @sxNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get sxNone;

  /// No description provided for @sxSwitchToEnglish.
  ///
  /// In en, this message translates to:
  /// **'Switch to English now'**
  String get sxSwitchToEnglish;

  /// No description provided for @sxThemesHelp.
  ///
  /// In en, this message translates to:
  /// **'Every theme keeps the 3D leather and metallic gold design; only the leather tone changes.'**
  String get sxThemesHelp;

  /// No description provided for @sxThemeEmerald.
  ///
  /// In en, this message translates to:
  /// **'Emerald leather'**
  String get sxThemeEmerald;

  /// No description provided for @sxThemeOnyx.
  ///
  /// In en, this message translates to:
  /// **'Onyx leather'**
  String get sxThemeOnyx;

  /// No description provided for @sxThemeWalnut.
  ///
  /// In en, this message translates to:
  /// **'Walnut leather'**
  String get sxThemeWalnut;

  /// No description provided for @sxThemeEmeraldHelp.
  ///
  /// In en, this message translates to:
  /// **'Dark green-black leather, the approved design'**
  String get sxThemeEmeraldHelp;

  /// No description provided for @sxThemeOnyxHelp.
  ///
  /// In en, this message translates to:
  /// **'Deep black leather'**
  String get sxThemeOnyxHelp;

  /// No description provided for @sxThemeWalnutHelp.
  ///
  /// In en, this message translates to:
  /// **'Warm brown leather'**
  String get sxThemeWalnutHelp;

  /// No description provided for @sxDayNightHelp.
  ///
  /// In en, this message translates to:
  /// **'Applies to every screen at once.'**
  String get sxDayNightHelp;

  /// No description provided for @sxNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get sxNight;

  /// No description provided for @sxNightHelp.
  ///
  /// In en, this message translates to:
  /// **'Dark leather, the approved design'**
  String get sxNightHelp;

  /// No description provided for @sxDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get sxDay;

  /// No description provided for @sxDayHelp.
  ///
  /// In en, this message translates to:
  /// **'Light parchment leather with darker gold'**
  String get sxDayHelp;

  /// No description provided for @sxDepth.
  ///
  /// In en, this message translates to:
  /// **'3D depth'**
  String get sxDepth;

  /// No description provided for @sxDepthHelp.
  ///
  /// In en, this message translates to:
  /// **'How raised the cards, buttons and icons look.'**
  String get sxDepthHelp;

  /// No description provided for @sxDepthRelief.
  ///
  /// In en, this message translates to:
  /// **'Full relief'**
  String get sxDepthRelief;

  /// No description provided for @sxDepthReliefHelp.
  ///
  /// In en, this message translates to:
  /// **'Raised edges, gloss and shadows (the approved design)'**
  String get sxDepthReliefHelp;

  /// No description provided for @sxDepthSoft.
  ///
  /// In en, this message translates to:
  /// **'Soft'**
  String get sxDepthSoft;

  /// No description provided for @sxDepthSoftHelp.
  ///
  /// In en, this message translates to:
  /// **'Lighter relief and softer shadows'**
  String get sxDepthSoftHelp;

  /// No description provided for @sxDepthFlat.
  ///
  /// In en, this message translates to:
  /// **'Flat'**
  String get sxDepthFlat;

  /// No description provided for @sxDepthFlatHelp.
  ///
  /// In en, this message translates to:
  /// **'No relief, gloss or shadows'**
  String get sxDepthFlatHelp;

  /// No description provided for @sxTexture.
  ///
  /// In en, this message translates to:
  /// **'Leather texture'**
  String get sxTexture;

  /// No description provided for @sxTextureHelp.
  ///
  /// In en, this message translates to:
  /// **'The leather grain behind every screen'**
  String get sxTextureHelp;

  /// No description provided for @sxResetLook.
  ///
  /// In en, this message translates to:
  /// **'Reset to the approved design'**
  String get sxResetLook;

  /// No description provided for @sxResetLookHelp.
  ///
  /// In en, this message translates to:
  /// **'Emerald leather, Night, full relief, leather texture and the Poppins font.'**
  String get sxResetLookHelp;

  /// No description provided for @sxTypeface.
  ///
  /// In en, this message translates to:
  /// **'Typeface'**
  String get sxTypeface;

  /// No description provided for @sxTypefaceHelp.
  ///
  /// In en, this message translates to:
  /// **'The letters of the whole app. Urdu always uses the phone\'s Urdu font, so it never breaks.'**
  String get sxTypefaceHelp;

  /// No description provided for @sxFontPoppins.
  ///
  /// In en, this message translates to:
  /// **'Poppins (default)'**
  String get sxFontPoppins;

  /// No description provided for @sxFontPlayfair.
  ///
  /// In en, this message translates to:
  /// **'Playfair Display (serif)'**
  String get sxFontPlayfair;

  /// No description provided for @sxFontSystem.
  ///
  /// In en, this message translates to:
  /// **'System (Roboto)'**
  String get sxFontSystem;

  /// No description provided for @sxTouchMoveHelp.
  ///
  /// In en, this message translates to:
  /// **'When on, long-press a tab in the bottom bar or a Home tile, then drop it on another to swap places.'**
  String get sxTouchMoveHelp;

  /// No description provided for @sxTouchMoveOn.
  ///
  /// In en, this message translates to:
  /// **'On: long-press a tab to move it'**
  String get sxTouchMoveOn;

  /// No description provided for @sxTouchMoveOff.
  ///
  /// In en, this message translates to:
  /// **'Off: tabs stay where they are'**
  String get sxTouchMoveOff;

  /// No description provided for @sxBottomTabs.
  ///
  /// In en, this message translates to:
  /// **'Bottom bar tabs'**
  String get sxBottomTabs;

  /// No description provided for @sxBottomTabsHelp.
  ///
  /// In en, this message translates to:
  /// **'Drag a tab by its handle to change the order.'**
  String get sxBottomTabsHelp;

  /// No description provided for @sxBottomTabsLocked.
  ///
  /// In en, this message translates to:
  /// **'Turn on Touch to move tabs to change the order.'**
  String get sxBottomTabsLocked;

  /// No description provided for @sxDragToMove.
  ///
  /// In en, this message translates to:
  /// **'Drag to move'**
  String get sxDragToMove;

  /// No description provided for @sxResetTabOrder.
  ///
  /// In en, this message translates to:
  /// **'Reset tab order'**
  String get sxResetTabOrder;

  /// No description provided for @sxHomeTiles.
  ///
  /// In en, this message translates to:
  /// **'Home tiles'**
  String get sxHomeTiles;

  /// No description provided for @sxHomeTilesHelp.
  ///
  /// In en, this message translates to:
  /// **'Drag a tile by its handle to change the order. Choose each tile\'s size and colour.'**
  String get sxHomeTilesHelp;

  /// No description provided for @sxSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get sxSizeSmall;

  /// No description provided for @sxSizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get sxSizeMedium;

  /// No description provided for @sxSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get sxSizeLarge;

  /// No description provided for @sxAccentGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get sxAccentGold;

  /// No description provided for @sxAccentSilver.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get sxAccentSilver;

  /// No description provided for @sxAccentCopper.
  ///
  /// In en, this message translates to:
  /// **'Copper'**
  String get sxAccentCopper;

  /// No description provided for @sxAccentEmerald.
  ///
  /// In en, this message translates to:
  /// **'Emerald'**
  String get sxAccentEmerald;

  /// No description provided for @sxTileLettering.
  ///
  /// In en, this message translates to:
  /// **'Tile lettering'**
  String get sxTileLettering;

  /// No description provided for @sxTileLetteringHelp.
  ///
  /// In en, this message translates to:
  /// **'Font and size of the tile names on Home.'**
  String get sxTileLetteringHelp;

  /// No description provided for @sxTileFontReference.
  ///
  /// In en, this message translates to:
  /// **'Reference (condensed)'**
  String get sxTileFontReference;

  /// No description provided for @sxOpenHome.
  ///
  /// In en, this message translates to:
  /// **'Open Home'**
  String get sxOpenHome;

  /// No description provided for @sxResetDashboard.
  ///
  /// In en, this message translates to:
  /// **'Reset dashboard'**
  String get sxResetDashboard;

  /// No description provided for @sxLeatherColour.
  ///
  /// In en, this message translates to:
  /// **'Leather colour'**
  String get sxLeatherColour;

  /// No description provided for @sxLightOrDark.
  ///
  /// In en, this message translates to:
  /// **'Light or dark'**
  String get sxLightOrDark;

  /// No description provided for @sxAppLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get sxAppLanguage;

  /// No description provided for @sxWhenAppOpens.
  ///
  /// In en, this message translates to:
  /// **'When the app opens'**
  String get sxWhenAppOpens;

  /// No description provided for @sxRearrangeByTouch.
  ///
  /// In en, this message translates to:
  /// **'Rearrange by touch'**
  String get sxRearrangeByTouch;

  /// No description provided for @navHistoryBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get navHistoryBack;

  /// No description provided for @navHistoryForward.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get navHistoryForward;

  /// No description provided for @flTitle.
  ///
  /// In en, this message translates to:
  /// **'Feed log'**
  String get flTitle;

  /// No description provided for @flSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What each goat or group ate, and how much'**
  String get flSubtitle;

  /// No description provided for @flAdd.
  ///
  /// In en, this message translates to:
  /// **'Add feeding'**
  String get flAdd;

  /// No description provided for @flEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit feeding'**
  String get flEditTitle;

  /// No description provided for @flRangeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get flRangeToday;

  /// No description provided for @flRange7.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get flRange7;

  /// No description provided for @flRange30.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get flRange30;

  /// No description provided for @flRangeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get flRangeAll;

  /// No description provided for @flAllGoats.
  ///
  /// In en, this message translates to:
  /// **'All goats and groups'**
  String get flAllGoats;

  /// No description provided for @flByDay.
  ///
  /// In en, this message translates to:
  /// **'Per day'**
  String get flByDay;

  /// No description provided for @flByWeek.
  ///
  /// In en, this message translates to:
  /// **'Per week'**
  String get flByWeek;

  /// No description provided for @flTotalInRange.
  ///
  /// In en, this message translates to:
  /// **'Total in this period'**
  String get flTotalInRange;

  /// No description provided for @flKg.
  ///
  /// In en, this message translates to:
  /// **'{qty} kg'**
  String flKg(String qty);

  /// No description provided for @flEntries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry} other{{count} entries}}'**
  String flEntries(int count);

  /// No description provided for @flWeekOf.
  ///
  /// In en, this message translates to:
  /// **'Week of {date}'**
  String flWeekOf(String date);

  /// No description provided for @flEmpty.
  ///
  /// In en, this message translates to:
  /// **'No feedings recorded for this filter yet.'**
  String get flEmpty;

  /// No description provided for @flLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the feed log.'**
  String get flLoadFailed;

  /// No description provided for @flTargetGoat.
  ///
  /// In en, this message translates to:
  /// **'One goat'**
  String get flTargetGoat;

  /// No description provided for @flTargetGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get flTargetGroup;

  /// No description provided for @flGoatField.
  ///
  /// In en, this message translates to:
  /// **'Goat'**
  String get flGoatField;

  /// No description provided for @flGroupField.
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get flGroupField;

  /// No description provided for @flGroupHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Kids pen'**
  String get flGroupHint;

  /// No description provided for @flFeedType.
  ///
  /// In en, this message translates to:
  /// **'Feed type'**
  String get flFeedType;

  /// No description provided for @flFeedTypeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Wanda'**
  String get flFeedTypeHint;

  /// No description provided for @flQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity (kg)'**
  String get flQuantity;

  /// No description provided for @flGivenBy.
  ///
  /// In en, this message translates to:
  /// **'Given by'**
  String get flGivenBy;

  /// No description provided for @flNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get flNotes;

  /// No description provided for @flNeedGoat.
  ///
  /// In en, this message translates to:
  /// **'Choose a goat.'**
  String get flNeedGoat;

  /// No description provided for @flNeedGroup.
  ///
  /// In en, this message translates to:
  /// **'Write the group name.'**
  String get flNeedGroup;

  /// No description provided for @flNeedFeed.
  ///
  /// In en, this message translates to:
  /// **'Write the feed type.'**
  String get flNeedFeed;

  /// No description provided for @flNeedQty.
  ///
  /// In en, this message translates to:
  /// **'Write a quantity like 2.5 (kg, up to 2 decimals).'**
  String get flNeedQty;

  /// No description provided for @flNeedGivenBy.
  ///
  /// In en, this message translates to:
  /// **'Write who gave the feed.'**
  String get flNeedGivenBy;

  /// No description provided for @flDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this feeding?'**
  String get flDeleteTitle;

  /// No description provided for @flDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'{qty} kg of {feed} on {date} will be removed.'**
  String flDeleteBody(String qty, String feed, String date);

  /// No description provided for @flDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the feeding.'**
  String get flDeleteFailed;

  /// No description provided for @flSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the feeding.'**
  String get flSaveFailed;

  /// No description provided for @flRowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{target} · {date} · given by {name}'**
  String flRowSubtitle(String target, String date, String name);

  /// No description provided for @ldTemplates.
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get ldTemplates;

  /// No description provided for @ldChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Land templates'**
  String get ldChooseTitle;

  /// No description provided for @ldBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy land'**
  String get ldBuy;

  /// No description provided for @ldBuySub.
  ///
  /// In en, this message translates to:
  /// **'New parcel, price, seller and payment'**
  String get ldBuySub;

  /// No description provided for @ldSell.
  ///
  /// In en, this message translates to:
  /// **'Sell land'**
  String get ldSell;

  /// No description provided for @ldSellSub.
  ///
  /// In en, this message translates to:
  /// **'Sell one of your parcels; the gain or loss is booked'**
  String get ldSellSub;

  /// No description provided for @ldLease.
  ///
  /// In en, this message translates to:
  /// **'Lease land'**
  String get ldLease;

  /// No description provided for @ldLeaseSub.
  ///
  /// In en, this message translates to:
  /// **'Give your land on lease, or take land on lease'**
  String get ldLeaseSub;

  /// No description provided for @ldPrice.
  ///
  /// In en, this message translates to:
  /// **'Price (Rs.)'**
  String get ldPrice;

  /// No description provided for @ldRent.
  ///
  /// In en, this message translates to:
  /// **'Rent for the period (Rs.)'**
  String get ldRent;

  /// No description provided for @ldSeller.
  ///
  /// In en, this message translates to:
  /// **'Seller name'**
  String get ldSeller;

  /// No description provided for @ldBuyer.
  ///
  /// In en, this message translates to:
  /// **'Buyer name'**
  String get ldBuyer;

  /// No description provided for @ldLessee.
  ///
  /// In en, this message translates to:
  /// **'Lessee name (who takes the land)'**
  String get ldLessee;

  /// No description provided for @ldLessor.
  ///
  /// In en, this message translates to:
  /// **'Owner name (who gives the land)'**
  String get ldLessor;

  /// No description provided for @ldPaymentAccount.
  ///
  /// In en, this message translates to:
  /// **'Paid through (cash or bank)'**
  String get ldPaymentAccount;

  /// No description provided for @ldReceivedAccount.
  ///
  /// In en, this message translates to:
  /// **'Received in (cash or bank)'**
  String get ldReceivedAccount;

  /// No description provided for @ldPaidNow.
  ///
  /// In en, this message translates to:
  /// **'Paid now (Rs., optional)'**
  String get ldPaidNow;

  /// No description provided for @ldReceivedNow.
  ///
  /// In en, this message translates to:
  /// **'Received now (Rs., optional)'**
  String get ldReceivedNow;

  /// No description provided for @ldPaidNowHint.
  ///
  /// In en, this message translates to:
  /// **'Empty = the full amount'**
  String get ldPaidNowHint;

  /// No description provided for @ldDocNumber.
  ///
  /// In en, this message translates to:
  /// **'Registry / agreement no. (optional)'**
  String get ldDocNumber;

  /// No description provided for @ldParcel.
  ///
  /// In en, this message translates to:
  /// **'Parcel'**
  String get ldParcel;

  /// No description provided for @ldNewLand.
  ///
  /// In en, this message translates to:
  /// **'New land (not in the list)'**
  String get ldNewLand;

  /// No description provided for @ldLeaseOut.
  ///
  /// In en, this message translates to:
  /// **'Give on lease'**
  String get ldLeaseOut;

  /// No description provided for @ldLeaseIn.
  ///
  /// In en, this message translates to:
  /// **'Take on lease'**
  String get ldLeaseIn;

  /// No description provided for @ldStart.
  ///
  /// In en, this message translates to:
  /// **'Lease starts'**
  String get ldStart;

  /// No description provided for @ldEnd.
  ///
  /// In en, this message translates to:
  /// **'Lease ends'**
  String get ldEnd;

  /// No description provided for @ldTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms (optional)'**
  String get ldTerms;

  /// No description provided for @ldDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get ldDocuments;

  /// No description provided for @ldAddDocument.
  ///
  /// In en, this message translates to:
  /// **'Add document'**
  String get ldAddDocument;

  /// No description provided for @ldNoDocuments.
  ///
  /// In en, this message translates to:
  /// **'No documents yet: add a photo or PDF of the fard, registry or agreement.'**
  String get ldNoDocuments;

  /// No description provided for @ldNeedName.
  ///
  /// In en, this message translates to:
  /// **'Write the land name.'**
  String get ldNeedName;

  /// No description provided for @ldNeedKhasra.
  ///
  /// In en, this message translates to:
  /// **'Write the khasra number.'**
  String get ldNeedKhasra;

  /// No description provided for @ldNeedArea.
  ///
  /// In en, this message translates to:
  /// **'Write the area, e.g. 8.'**
  String get ldNeedArea;

  /// No description provided for @ldNeedPrice.
  ///
  /// In en, this message translates to:
  /// **'Write the amount, e.g. 250000.'**
  String get ldNeedPrice;

  /// No description provided for @ldNeedParty.
  ///
  /// In en, this message translates to:
  /// **'Write the other party\'s name.'**
  String get ldNeedParty;

  /// No description provided for @ldNeedAccount.
  ///
  /// In en, this message translates to:
  /// **'Choose a cash or bank account.'**
  String get ldNeedAccount;

  /// No description provided for @ldNeedParcel.
  ///
  /// In en, this message translates to:
  /// **'Choose the parcel.'**
  String get ldNeedParcel;

  /// No description provided for @ldPaidTooMuch.
  ///
  /// In en, this message translates to:
  /// **'The amount paid now cannot be more than the total.'**
  String get ldPaidTooMuch;

  /// No description provided for @ldEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The lease cannot end before it starts.'**
  String get ldEndBeforeStart;

  /// No description provided for @ldSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved, and the ledger entry is posted.'**
  String get ldSaved;

  /// No description provided for @ldSavedPending.
  ///
  /// In en, this message translates to:
  /// **'Saved; the ledger entry waits for approval.'**
  String get ldSavedPending;

  /// No description provided for @ldSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the land deal.'**
  String get ldSaveFailed;

  /// No description provided for @ldDocUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Saved, but {count} document(s) could not be uploaded. Add them on the parcel page.'**
  String ldDocUploadFailed(String count);

  /// No description provided for @ldNoOwnedParcels.
  ///
  /// In en, this message translates to:
  /// **'You have no active land of your own to sell or lease out.'**
  String get ldNoOwnedParcels;

  /// No description provided for @ldKhasra.
  ///
  /// In en, this message translates to:
  /// **'Khasra no.'**
  String get ldKhasra;

  /// No description provided for @ldLandName.
  ///
  /// In en, this message translates to:
  /// **'Land name'**
  String get ldLandName;

  /// No description provided for @rcAutoNote.
  ///
  /// In en, this message translates to:
  /// **'Each one posts by itself on its due date. Run now posts the next one at once.'**
  String get rcAutoNote;

  /// No description provided for @rcRecentRuns.
  ///
  /// In en, this message translates to:
  /// **'Recent runs'**
  String get rcRecentRuns;

  /// No description provided for @rcAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get rcAuto;

  /// No description provided for @rcManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get rcManual;

  /// No description provided for @rcRunRow.
  ///
  /// In en, this message translates to:
  /// **'{name} · due {date}'**
  String rcRunRow(String name, String date);

  /// No description provided for @rcNoRuns.
  ///
  /// In en, this message translates to:
  /// **'No runs yet. The first one appears here on its due date.'**
  String get rcNoRuns;

  /// No description provided for @raNoChart.
  ///
  /// In en, this message translates to:
  /// **'Nothing to draw for this period.'**
  String get raNoChart;

  /// No description provided for @raSaveTemplate.
  ///
  /// In en, this message translates to:
  /// **'Save as export template'**
  String get raSaveTemplate;

  /// No description provided for @raTemplates.
  ///
  /// In en, this message translates to:
  /// **'Export templates (one tap)'**
  String get raTemplates;

  /// No description provided for @raTemplateName.
  ///
  /// In en, this message translates to:
  /// **'Template name'**
  String get raTemplateName;

  /// No description provided for @raColumns.
  ///
  /// In en, this message translates to:
  /// **'Columns'**
  String get raColumns;

  /// No description provided for @raAllColumnsHint.
  ///
  /// In en, this message translates to:
  /// **'Tick the columns to keep. None ticked = every column.'**
  String get raAllColumnsHint;

  /// No description provided for @raRange.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get raRange;

  /// No description provided for @raRangeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get raRangeToday;

  /// No description provided for @raRange7.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get raRange7;

  /// No description provided for @raRange30.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get raRange30;

  /// No description provided for @raRangeThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get raRangeThisMonth;

  /// No description provided for @raRangeLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get raRangeLastMonth;

  /// No description provided for @raRangeThisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get raRangeThisYear;

  /// No description provided for @raRangeCustom.
  ///
  /// In en, this message translates to:
  /// **'The dates on screen'**
  String get raRangeCustom;

  /// No description provided for @raFormat.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get raFormat;

  /// No description provided for @raTemplateSaved.
  ///
  /// In en, this message translates to:
  /// **'Export template saved.'**
  String get raTemplateSaved;

  /// No description provided for @raTemplateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the export template.'**
  String get raTemplateFailed;

  /// No description provided for @raNeedName.
  ///
  /// In en, this message translates to:
  /// **'Write a name.'**
  String get raNeedName;

  /// No description provided for @raSchedules.
  ///
  /// In en, this message translates to:
  /// **'Scheduled reports'**
  String get raSchedules;

  /// No description provided for @raSchedulesHelp.
  ///
  /// In en, this message translates to:
  /// **'A schedule makes the report file by itself: daily (yesterday), weekly on Mondays (the last 7 days) or monthly on the 1st (last month).'**
  String get raSchedulesHelp;

  /// No description provided for @raAddSchedule.
  ///
  /// In en, this message translates to:
  /// **'Add schedule'**
  String get raAddSchedule;

  /// No description provided for @raFrequency.
  ///
  /// In en, this message translates to:
  /// **'How often'**
  String get raFrequency;

  /// No description provided for @raDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get raDaily;

  /// No description provided for @raWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get raWeekly;

  /// No description provided for @raMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get raMonthly;

  /// No description provided for @raTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get raTime;

  /// No description provided for @raScheduleRow.
  ///
  /// In en, this message translates to:
  /// **'{frequency} at {time} · {format}'**
  String raScheduleRow(String frequency, String time, String format);

  /// No description provided for @raNextRun.
  ///
  /// In en, this message translates to:
  /// **'Next file: {date}'**
  String raNextRun(String date);

  /// No description provided for @raLastFailed.
  ///
  /// In en, this message translates to:
  /// **'The last try failed; it will try again at the next time.'**
  String get raLastFailed;

  /// No description provided for @raMakeNow.
  ///
  /// In en, this message translates to:
  /// **'Make it now'**
  String get raMakeNow;

  /// No description provided for @raMadeNow.
  ///
  /// In en, this message translates to:
  /// **'Report made; it is in the files below.'**
  String get raMadeNow;

  /// No description provided for @raNoSchedules.
  ///
  /// In en, this message translates to:
  /// **'No schedules yet.'**
  String get raNoSchedules;

  /// No description provided for @raFiles.
  ///
  /// In en, this message translates to:
  /// **'Files made by schedules'**
  String get raFiles;

  /// No description provided for @raNoFiles.
  ///
  /// In en, this message translates to:
  /// **'No files yet. The first one appears after its time.'**
  String get raNoFiles;

  /// No description provided for @raScheduleFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the schedule.'**
  String get raScheduleFailed;

  /// No description provided for @raLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load this list.'**
  String get raLoadFailed;

  /// No description provided for @raActionFailed.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Please try again.'**
  String get raActionFailed;

  /// No description provided for @raPeriod.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String raPeriod(String from, String to);

  /// No description provided for @raSavedReportsLink.
  ///
  /// In en, this message translates to:
  /// **'Saved & scheduled'**
  String get raSavedReportsLink;

  /// No description provided for @pmTitle.
  ///
  /// In en, this message translates to:
  /// **'No permission'**
  String get pmTitle;

  /// No description provided for @pmBody.
  ///
  /// In en, this message translates to:
  /// **'{feature} is turned off for you. Ask the workspace owner or an admin to turn it on.'**
  String pmBody(String feature);

  /// No description provided for @pmGoHome.
  ///
  /// In en, this message translates to:
  /// **'Go to Home'**
  String get pmGoHome;

  /// No description provided for @pmPermissions.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get pmPermissions;

  /// No description provided for @pmDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'What {name} can open'**
  String pmDialogTitle(String name);

  /// No description provided for @pmDialogHelp.
  ///
  /// In en, this message translates to:
  /// **'Switch a feature off to block it for this member. Owners and admins always have everything.'**
  String get pmDialogHelp;

  /// No description provided for @pmSaved.
  ///
  /// In en, this message translates to:
  /// **'Permissions saved.'**
  String get pmSaved;

  /// No description provided for @pmSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the permissions.'**
  String get pmSaveFailed;

  /// No description provided for @pmGoatFarm.
  ///
  /// In en, this message translates to:
  /// **'Goat Farm'**
  String get pmGoatFarm;

  /// No description provided for @pmAgriculture.
  ///
  /// In en, this message translates to:
  /// **'Agriculture'**
  String get pmAgriculture;

  /// No description provided for @pmInventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get pmInventory;

  /// No description provided for @pmLand.
  ///
  /// In en, this message translates to:
  /// **'Land'**
  String get pmLand;

  /// No description provided for @pmAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get pmAccounts;

  /// No description provided for @pmReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get pmReports;

  /// No description provided for @pmBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get pmBackup;

  /// No description provided for @pmSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get pmSettings;

  /// No description provided for @pmNoPermissionError.
  ///
  /// In en, this message translates to:
  /// **'No permission: this feature is turned off for you.'**
  String get pmNoPermissionError;

  /// No description provided for @orBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline - showing last saved data'**
  String get orBanner;

  /// No description provided for @sm000.
  ///
  /// In en, this message translates to:
  /// **'A fixed range needs a start and an end on or after it'**
  String get sm000;

  /// No description provided for @sm001.
  ///
  /// In en, this message translates to:
  /// **'A journal entry needs at least two lines'**
  String get sm001;

  /// No description provided for @sm002.
  ///
  /// In en, this message translates to:
  /// **'A non-empty file is required'**
  String get sm002;

  /// No description provided for @sm003.
  ///
  /// In en, this message translates to:
  /// **'A non-empty picture is required'**
  String get sm003;

  /// No description provided for @sm004.
  ///
  /// In en, this message translates to:
  /// **'A request with this Idempotency-Key is still being processed'**
  String get sm004;

  /// No description provided for @sm005.
  ///
  /// In en, this message translates to:
  /// **'A task can only be assigned to an active member of this workspace'**
  String get sm005;

  /// No description provided for @sm006.
  ///
  /// In en, this message translates to:
  /// **'AI is not set up for this workspace. An owner or admin can add an API key in Settings. Manual entry works as usual.'**
  String get sm006;

  /// No description provided for @sm007.
  ///
  /// In en, this message translates to:
  /// **'AI provider not found'**
  String get sm007;

  /// No description provided for @sm008.
  ///
  /// In en, this message translates to:
  /// **'Account is inactive or no longer exists'**
  String get sm008;

  /// No description provided for @sm009.
  ///
  /// In en, this message translates to:
  /// **'Account not found'**
  String get sm009;

  /// No description provided for @sm010.
  ///
  /// In en, this message translates to:
  /// **'An account with this code already exists'**
  String get sm010;

  /// No description provided for @sm011.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists'**
  String get sm011;

  /// No description provided for @sm012.
  ///
  /// In en, this message translates to:
  /// **'An animal cannot be its own parent'**
  String get sm012;

  /// No description provided for @sm013.
  ///
  /// In en, this message translates to:
  /// **'An animal with this tag number already exists'**
  String get sm013;

  /// No description provided for @sm014.
  ///
  /// In en, this message translates to:
  /// **'An invoice with this number already exists'**
  String get sm014;

  /// No description provided for @sm015.
  ///
  /// In en, this message translates to:
  /// **'Animal not found'**
  String get sm015;

  /// No description provided for @sm016.
  ///
  /// In en, this message translates to:
  /// **'Backup not found'**
  String get sm016;

  /// No description provided for @sm017.
  ///
  /// In en, this message translates to:
  /// **'Breeding record not found'**
  String get sm017;

  /// No description provided for @sm018.
  ///
  /// In en, this message translates to:
  /// **'Budget not found'**
  String get sm018;

  /// No description provided for @sm019.
  ///
  /// In en, this message translates to:
  /// **'CORS_ORIGIN is required outside development (comma-separated allowed origins) — refusing to start wide open'**
  String get sm019;

  /// No description provided for @sm020.
  ///
  /// In en, this message translates to:
  /// **'Call MFA setup first'**
  String get sm020;

  /// No description provided for @sm021.
  ///
  /// In en, this message translates to:
  /// **'Choose a backup file'**
  String get sm021;

  /// No description provided for @sm022.
  ///
  /// In en, this message translates to:
  /// **'Choose an active cash or bank account'**
  String get sm022;

  /// No description provided for @sm023.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one role or member'**
  String get sm023;

  /// No description provided for @sm024.
  ///
  /// In en, this message translates to:
  /// **'Choose one goat or one group'**
  String get sm024;

  /// No description provided for @sm025.
  ///
  /// In en, this message translates to:
  /// **'Choose which of your parcels is leased out'**
  String get sm025;

  /// No description provided for @sm026.
  ///
  /// In en, this message translates to:
  /// **'Contact not found'**
  String get sm026;

  /// No description provided for @sm027.
  ///
  /// In en, this message translates to:
  /// **'Could not create a unique workspace identifier'**
  String get sm027;

  /// No description provided for @sm028.
  ///
  /// In en, this message translates to:
  /// **'Could not fetch the weather forecast right now.'**
  String get sm028;

  /// No description provided for @sm029.
  ///
  /// In en, this message translates to:
  /// **'Could not generate a unique workspace identifier — try a different name'**
  String get sm029;

  /// No description provided for @sm030.
  ///
  /// In en, this message translates to:
  /// **'Could not look up that location right now. Try again shortly.'**
  String get sm030;

  /// No description provided for @sm031.
  ///
  /// In en, this message translates to:
  /// **'Crop not found'**
  String get sm031;

  /// No description provided for @sm032.
  ///
  /// In en, this message translates to:
  /// **'Current password is incorrect'**
  String get sm032;

  /// No description provided for @sm033.
  ///
  /// In en, this message translates to:
  /// **'Delivery not found'**
  String get sm033;

  /// No description provided for @sm034.
  ///
  /// In en, this message translates to:
  /// **'Document not found'**
  String get sm034;

  /// No description provided for @sm035.
  ///
  /// In en, this message translates to:
  /// **'Draft not found'**
  String get sm035;

  /// No description provided for @sm036.
  ///
  /// In en, this message translates to:
  /// **'ENCRYPTION_KEY must be a 64-character hex string (32 bytes)'**
  String get sm036;

  /// No description provided for @sm037.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number, e.g. +92 300 1234567'**
  String get sm037;

  /// No description provided for @sm038.
  ///
  /// In en, this message translates to:
  /// **'Every recipient must be an active member of this workspace'**
  String get sm038;

  /// No description provided for @sm039.
  ///
  /// In en, this message translates to:
  /// **'Export template not found'**
  String get sm039;

  /// No description provided for @sm040.
  ///
  /// In en, this message translates to:
  /// **'Feed log not found'**
  String get sm040;

  /// No description provided for @sm041.
  ///
  /// In en, this message translates to:
  /// **'Files may be at most 10 MB'**
  String get sm041;

  /// No description provided for @sm042.
  ///
  /// In en, this message translates to:
  /// **'GENERAL documents do not belong to a record'**
  String get sm042;

  /// No description provided for @sm043.
  ///
  /// In en, this message translates to:
  /// **'Give either sireId or externalSire, not both'**
  String get sm043;

  /// No description provided for @sm044.
  ///
  /// In en, this message translates to:
  /// **'Health record not found'**
  String get sm044;

  /// No description provided for @sm045.
  ///
  /// In en, this message translates to:
  /// **'Idempotency-Key must be 8-100 letters, digits, \"-\" or \"_\"'**
  String get sm045;

  /// No description provided for @sm046.
  ///
  /// In en, this message translates to:
  /// **'Invalid MFA challenge token'**
  String get sm046;

  /// No description provided for @sm047.
  ///
  /// In en, this message translates to:
  /// **'Invalid animal'**
  String get sm047;

  /// No description provided for @sm048.
  ///
  /// In en, this message translates to:
  /// **'Invalid contact'**
  String get sm048;

  /// No description provided for @sm049.
  ///
  /// In en, this message translates to:
  /// **'Invalid dam'**
  String get sm049;

  /// No description provided for @sm050.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password'**
  String get sm050;

  /// No description provided for @sm051.
  ///
  /// In en, this message translates to:
  /// **'Invalid from/to date'**
  String get sm051;

  /// No description provided for @sm052.
  ///
  /// In en, this message translates to:
  /// **'Invalid land parcel'**
  String get sm052;

  /// No description provided for @sm053.
  ///
  /// In en, this message translates to:
  /// **'Invalid or expired code'**
  String get sm053;

  /// No description provided for @sm054.
  ///
  /// In en, this message translates to:
  /// **'Invalid record for this document'**
  String get sm054;

  /// No description provided for @sm055.
  ///
  /// In en, this message translates to:
  /// **'Invalid signature'**
  String get sm055;

  /// No description provided for @sm056.
  ///
  /// In en, this message translates to:
  /// **'Invalid storage key'**
  String get sm056;

  /// No description provided for @sm057.
  ///
  /// In en, this message translates to:
  /// **'Invalid verification code'**
  String get sm057;

  /// No description provided for @sm058.
  ///
  /// In en, this message translates to:
  /// **'Inventory item not found'**
  String get sm058;

  /// No description provided for @sm059.
  ///
  /// In en, this message translates to:
  /// **'Invoice not found'**
  String get sm059;

  /// No description provided for @sm060.
  ///
  /// In en, this message translates to:
  /// **'Journal entry not found'**
  String get sm060;

  /// No description provided for @sm061.
  ///
  /// In en, this message translates to:
  /// **'Journal line not found on this account'**
  String get sm061;

  /// No description provided for @sm062.
  ///
  /// In en, this message translates to:
  /// **'Kid tag numbers must be unique'**
  String get sm062;

  /// No description provided for @sm063.
  ///
  /// In en, this message translates to:
  /// **'Land parcel not found'**
  String get sm063;

  /// No description provided for @sm064.
  ///
  /// In en, this message translates to:
  /// **'Land you lease in cannot be leased out here'**
  String get sm064;

  /// No description provided for @sm065.
  ///
  /// In en, this message translates to:
  /// **'Link not found'**
  String get sm065;

  /// No description provided for @sm066.
  ///
  /// In en, this message translates to:
  /// **'MFA challenge has expired — please log in again'**
  String get sm066;

  /// No description provided for @sm067.
  ///
  /// In en, this message translates to:
  /// **'MFA is already enabled on this account'**
  String get sm067;

  /// No description provided for @sm068.
  ///
  /// In en, this message translates to:
  /// **'MFA is not enabled on this account'**
  String get sm068;

  /// No description provided for @sm069.
  ///
  /// In en, this message translates to:
  /// **'Member not found'**
  String get sm069;

  /// No description provided for @sm070.
  ///
  /// In en, this message translates to:
  /// **'Milk record not found'**
  String get sm070;

  /// No description provided for @sm071.
  ///
  /// In en, this message translates to:
  /// **'More kids registered than were born'**
  String get sm071;

  /// No description provided for @sm072.
  ///
  /// In en, this message translates to:
  /// **'Name, khasra and area of the leased land are needed'**
  String get sm072;

  /// No description provided for @sm073.
  ///
  /// In en, this message translates to:
  /// **'No Accounts Receivable account found for this workspace'**
  String get sm073;

  /// No description provided for @sm074.
  ///
  /// In en, this message translates to:
  /// **'No account exists for that email yet — they must register first'**
  String get sm074;

  /// No description provided for @sm075.
  ///
  /// In en, this message translates to:
  /// **'No custom picture for this slot'**
  String get sm075;

  /// No description provided for @sm076.
  ///
  /// In en, this message translates to:
  /// **'No location set for this workspace yet'**
  String get sm076;

  /// No description provided for @sm077.
  ///
  /// In en, this message translates to:
  /// **'No verified receipt found for this code'**
  String get sm077;

  /// No description provided for @sm078.
  ///
  /// In en, this message translates to:
  /// **'No workspace specified for this request'**
  String get sm078;

  /// No description provided for @sm079.
  ///
  /// In en, this message translates to:
  /// **'Notification not found'**
  String get sm079;

  /// No description provided for @sm080.
  ///
  /// In en, this message translates to:
  /// **'One or more accounts are invalid or inactive'**
  String get sm080;

  /// No description provided for @sm081.
  ///
  /// In en, this message translates to:
  /// **'One or more users do not exist or are inactive'**
  String get sm081;

  /// No description provided for @sm082.
  ///
  /// In en, this message translates to:
  /// **'Only JPEG, PNG or WEBP pictures are allowed'**
  String get sm082;

  /// No description provided for @sm083.
  ///
  /// In en, this message translates to:
  /// **'Only JPEG, PNG, WEBP images and PDF documents are allowed'**
  String get sm083;

  /// No description provided for @sm084.
  ///
  /// In en, this message translates to:
  /// **'Only a draft invoice can be deleted — an issued one must stay for the audit trail'**
  String get sm084;

  /// No description provided for @sm085.
  ///
  /// In en, this message translates to:
  /// **'Only a draft invoice can be issued'**
  String get sm085;

  /// No description provided for @sm086.
  ///
  /// In en, this message translates to:
  /// **'Only a posted entry can be reversed'**
  String get sm086;

  /// No description provided for @sm087.
  ///
  /// In en, this message translates to:
  /// **'Only active land you own can be sold'**
  String get sm087;

  /// No description provided for @sm088.
  ///
  /// In en, this message translates to:
  /// **'Only an issued invoice can be marked paid'**
  String get sm088;

  /// No description provided for @sm089.
  ///
  /// In en, this message translates to:
  /// **'Only the owner of the workspace this backup came from can restore it'**
  String get sm089;

  /// No description provided for @sm090.
  ///
  /// In en, this message translates to:
  /// **'Owners and admins always have every feature'**
  String get sm090;

  /// No description provided for @sm091.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 12 characters long'**
  String get sm091;

  /// No description provided for @sm092.
  ///
  /// In en, this message translates to:
  /// **'Photo must be an uploaded attachment belonging to this animal'**
  String get sm092;

  /// No description provided for @sm093.
  ///
  /// In en, this message translates to:
  /// **'Pictures may be at most 1 MB'**
  String get sm093;

  /// No description provided for @sm094.
  ///
  /// In en, this message translates to:
  /// **'Recurring template not found'**
  String get sm094;

  /// No description provided for @sm095.
  ///
  /// In en, this message translates to:
  /// **'Refresh token is invalid or expired'**
  String get sm095;

  /// No description provided for @sm096.
  ///
  /// In en, this message translates to:
  /// **'Report file not found'**
  String get sm096;

  /// No description provided for @sm097.
  ///
  /// In en, this message translates to:
  /// **'Saved report not found'**
  String get sm097;

  /// No description provided for @sm098.
  ///
  /// In en, this message translates to:
  /// **'Schedule not found'**
  String get sm098;

  /// No description provided for @sm099.
  ///
  /// In en, this message translates to:
  /// **'Send areaValue and areaUnit together'**
  String get sm099;

  /// No description provided for @sm100.
  ///
  /// In en, this message translates to:
  /// **'Session not found'**
  String get sm100;

  /// No description provided for @sm101.
  ///
  /// In en, this message translates to:
  /// **'Set both quiet-hours times, or clear both'**
  String get sm101;

  /// No description provided for @sm102.
  ///
  /// In en, this message translates to:
  /// **'Sold land cannot be leased'**
  String get sm102;

  /// No description provided for @sm103.
  ///
  /// In en, this message translates to:
  /// **'System accounts cannot be deactivated'**
  String get sm103;

  /// No description provided for @sm104.
  ///
  /// In en, this message translates to:
  /// **'Task not found'**
  String get sm104;

  /// No description provided for @sm105.
  ///
  /// In en, this message translates to:
  /// **'That account is not a Household account'**
  String get sm105;

  /// No description provided for @sm106.
  ///
  /// In en, this message translates to:
  /// **'That email is already in use'**
  String get sm106;

  /// No description provided for @sm107.
  ///
  /// In en, this message translates to:
  /// **'The Super Admin Owner account cannot be deactivated'**
  String get sm107;

  /// No description provided for @sm108.
  ///
  /// In en, this message translates to:
  /// **'The Super Admin Owner role cannot be reassigned here'**
  String get sm108;

  /// No description provided for @sm109.
  ///
  /// In en, this message translates to:
  /// **'The backup could not be completed. See the backup list for details.'**
  String get sm109;

  /// No description provided for @sm110.
  ///
  /// In en, this message translates to:
  /// **'The dam is no longer active on the farm'**
  String get sm110;

  /// No description provided for @sm111.
  ///
  /// In en, this message translates to:
  /// **'The person who set up this schedule can no longer open this report'**
  String get sm111;

  /// No description provided for @sm112.
  ///
  /// In en, this message translates to:
  /// **'The restore failed and nothing was changed'**
  String get sm112;

  /// No description provided for @sm113.
  ///
  /// In en, this message translates to:
  /// **'The workspace owner cannot be removed'**
  String get sm113;

  /// No description provided for @sm114.
  ///
  /// In en, this message translates to:
  /// **'The workspace owner\'s role cannot be changed here — ownership transfer is a separate operation'**
  String get sm114;

  /// No description provided for @sm115.
  ///
  /// In en, this message translates to:
  /// **'This Idempotency-Key was already used for a different request'**
  String get sm115;

  /// No description provided for @sm116.
  ///
  /// In en, this message translates to:
  /// **'This WhatsApp number is already connected to another workspace'**
  String get sm116;

  /// No description provided for @sm117.
  ///
  /// In en, this message translates to:
  /// **'This action requires multi-factor authentication to be enabled on your account'**
  String get sm117;

  /// No description provided for @sm118.
  ///
  /// In en, this message translates to:
  /// **'This animal has transactions, breeding records, offspring or documents, so it cannot be deleted. Mark it sold or deceased instead.'**
  String get sm118;

  /// No description provided for @sm119.
  ///
  /// In en, this message translates to:
  /// **'This animal was changed by someone else since you opened it. Reload it and apply your change again.'**
  String get sm119;

  /// No description provided for @sm120.
  ///
  /// In en, this message translates to:
  /// **'This backup did not complete'**
  String get sm120;

  /// No description provided for @sm121.
  ///
  /// In en, this message translates to:
  /// **'This backup is still running'**
  String get sm121;

  /// No description provided for @sm122.
  ///
  /// In en, this message translates to:
  /// **'This contact has transactions or invoices, so it cannot be deleted. Mark it inactive instead.'**
  String get sm122;

  /// No description provided for @sm123.
  ///
  /// In en, this message translates to:
  /// **'This dam already has an open breeding record'**
  String get sm123;

  /// No description provided for @sm124.
  ///
  /// In en, this message translates to:
  /// **'This document could not be read'**
  String get sm124;

  /// No description provided for @sm125.
  ///
  /// In en, this message translates to:
  /// **'This document failed its integrity check'**
  String get sm125;

  /// No description provided for @sm126.
  ///
  /// In en, this message translates to:
  /// **'This draft was already reviewed'**
  String get sm126;

  /// No description provided for @sm127.
  ///
  /// In en, this message translates to:
  /// **'This draft was just reviewed by someone else'**
  String get sm127;

  /// No description provided for @sm128.
  ///
  /// In en, this message translates to:
  /// **'This due date was just posted; try again'**
  String get sm128;

  /// No description provided for @sm129.
  ///
  /// In en, this message translates to:
  /// **'This entry has already been reversed'**
  String get sm129;

  /// No description provided for @sm130.
  ///
  /// In en, this message translates to:
  /// **'This entry is not awaiting approval'**
  String get sm130;

  /// No description provided for @sm131.
  ///
  /// In en, this message translates to:
  /// **'This land record was changed by someone else since you opened it. Reload it and apply your change again.'**
  String get sm131;

  /// No description provided for @sm132.
  ///
  /// In en, this message translates to:
  /// **'This phone number is linked to another member'**
  String get sm132;

  /// No description provided for @sm133.
  ///
  /// In en, this message translates to:
  /// **'This recurring template is inactive'**
  String get sm133;

  /// No description provided for @sm134.
  ///
  /// In en, this message translates to:
  /// **'This role is view-only and cannot update task status'**
  String get sm134;

  /// No description provided for @sm135.
  ///
  /// In en, this message translates to:
  /// **'This token cannot be used as a bearer token'**
  String get sm135;

  /// No description provided for @sm136.
  ///
  /// In en, this message translates to:
  /// **'This user is already a member of the workspace'**
  String get sm136;

  /// No description provided for @sm137.
  ///
  /// In en, this message translates to:
  /// **'Tip not found'**
  String get sm137;

  /// No description provided for @sm138.
  ///
  /// In en, this message translates to:
  /// **'Unknown time zone'**
  String get sm138;

  /// No description provided for @sm139.
  ///
  /// In en, this message translates to:
  /// **'User not found'**
  String get sm139;

  /// No description provided for @sm140.
  ///
  /// In en, this message translates to:
  /// **'Verification failed'**
  String get sm140;

  /// No description provided for @sm141.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp is not connected for this workspace yet'**
  String get sm141;

  /// No description provided for @sm142.
  ///
  /// In en, this message translates to:
  /// **'Workspace not found'**
  String get sm142;

  /// No description provided for @sm143.
  ///
  /// In en, this message translates to:
  /// **'You cannot change your own permissions'**
  String get sm143;

  /// No description provided for @sm144.
  ///
  /// In en, this message translates to:
  /// **'You cannot change your own platform role'**
  String get sm144;

  /// No description provided for @sm145.
  ///
  /// In en, this message translates to:
  /// **'You cannot change your own role'**
  String get sm145;

  /// No description provided for @sm146.
  ///
  /// In en, this message translates to:
  /// **'You cannot deactivate your own account'**
  String get sm146;

  /// No description provided for @sm147.
  ///
  /// In en, this message translates to:
  /// **'You cannot remove yourself from the workspace'**
  String get sm147;

  /// No description provided for @sm148.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to this workspace'**
  String get sm148;

  /// No description provided for @sm149.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to perform this action'**
  String get sm149;

  /// No description provided for @sm150.
  ///
  /// In en, this message translates to:
  /// **'You may only update the status of your own tasks'**
  String get sm150;

  /// No description provided for @sm151.
  ///
  /// In en, this message translates to:
  /// **'You may only view your own tasks'**
  String get sm151;

  /// No description provided for @sm152.
  ///
  /// In en, this message translates to:
  /// **'Your role cannot open this report'**
  String get sm152;

  /// No description provided for @sm153.
  ///
  /// In en, this message translates to:
  /// **'Your role does not permit this action'**
  String get sm153;

  /// No description provided for @sm154.
  ///
  /// In en, this message translates to:
  /// **'amount must be a decimal string, e.g. \"100.00\" or \"-100.00\"'**
  String get sm154;

  /// No description provided for @sm155.
  ///
  /// In en, this message translates to:
  /// **'amount must be a positive decimal string'**
  String get sm155;

  /// No description provided for @sm156.
  ///
  /// In en, this message translates to:
  /// **'amount must be a positive decimal string, e.g. \"1250.00\"'**
  String get sm156;

  /// No description provided for @sm157.
  ///
  /// In en, this message translates to:
  /// **'areaValue must be a decimal with up to 4 places'**
  String get sm157;

  /// No description provided for @sm158.
  ///
  /// In en, this message translates to:
  /// **'areaValue must be a positive decimal string, e.g. \"12.5\"'**
  String get sm158;

  /// No description provided for @sm159.
  ///
  /// In en, this message translates to:
  /// **'areaValue must be greater than zero'**
  String get sm159;

  /// No description provided for @sm160.
  ///
  /// In en, this message translates to:
  /// **'asOf must be a date (YYYY-MM-DD)'**
  String get sm160;

  /// No description provided for @sm161.
  ///
  /// In en, this message translates to:
  /// **'code must be alphanumeric (hyphens allowed)'**
  String get sm161;

  /// No description provided for @sm162.
  ///
  /// In en, this message translates to:
  /// **'code must be the 6-digit reset code'**
  String get sm162;

  /// No description provided for @sm163.
  ///
  /// In en, this message translates to:
  /// **'expectedKiddingDate must be after matingDate'**
  String get sm163;

  /// No description provided for @sm164.
  ///
  /// In en, this message translates to:
  /// **'format must be csv, xlsx or pdf'**
  String get sm164;

  /// No description provided for @sm165.
  ///
  /// In en, this message translates to:
  /// **'from/to must be ISO dates'**
  String get sm165;

  /// No description provided for @sm166.
  ///
  /// In en, this message translates to:
  /// **'from/to must be dates (YYYY-MM-DD) with from on or before to'**
  String get sm166;

  /// No description provided for @sm167.
  ///
  /// In en, this message translates to:
  /// **'incomeAccountId is required to issue an invoice'**
  String get sm167;

  /// No description provided for @sm168.
  ///
  /// In en, this message translates to:
  /// **'kiddingDate cannot be before matingDate'**
  String get sm168;

  /// No description provided for @sm169.
  ///
  /// In en, this message translates to:
  /// **'leaseEndDate cannot be before leaseStartDate'**
  String get sm169;

  /// No description provided for @sm170.
  ///
  /// In en, this message translates to:
  /// **'lowStockThreshold must be a decimal with up to 3 places'**
  String get sm170;

  /// No description provided for @sm171.
  ///
  /// In en, this message translates to:
  /// **'model must be a Claude model id, e.g. claude-opus-5-5'**
  String get sm171;

  /// No description provided for @sm172.
  ///
  /// In en, this message translates to:
  /// **'nextDueDate cannot be before recordDate'**
  String get sm172;

  /// No description provided for @sm173.
  ///
  /// In en, this message translates to:
  /// **'paidNow must be between 0 and the price'**
  String get sm173;

  /// No description provided for @sm174.
  ///
  /// In en, this message translates to:
  /// **'price must be greater than zero'**
  String get sm174;

  /// No description provided for @sm175.
  ///
  /// In en, this message translates to:
  /// **'quantity must be a decimal with up to 3 places'**
  String get sm175;

  /// No description provided for @sm176.
  ///
  /// In en, this message translates to:
  /// **'quantity must be a positive decimal string'**
  String get sm176;

  /// No description provided for @sm177.
  ///
  /// In en, this message translates to:
  /// **'quantityKg must be a decimal with up to 2 places'**
  String get sm177;

  /// No description provided for @sm178.
  ///
  /// In en, this message translates to:
  /// **'quantityL must be a decimal with up to 2 places'**
  String get sm178;

  /// No description provided for @sm179.
  ///
  /// In en, this message translates to:
  /// **'slug must be lowercase letters, numbers, and single hyphens only'**
  String get sm179;

  /// No description provided for @sm180.
  ///
  /// In en, this message translates to:
  /// **'tagNumber must be 1-40 letters/digits (dash, slash, dot allowed)'**
  String get sm180;

  /// No description provided for @sm181.
  ///
  /// In en, this message translates to:
  /// **'timeOfDay must be HH:mm'**
  String get sm181;

  /// No description provided for @sm182.
  ///
  /// In en, this message translates to:
  /// **'unitPrice must be a positive decimal string'**
  String get sm182;

  /// No description provided for @sm183.
  ///
  /// In en, this message translates to:
  /// **'weightKg must be a positive decimal string with up to 3 decimals, e.g. \"32.500\"'**
  String get sm183;

  /// No description provided for @sm184.
  ///
  /// In en, this message translates to:
  /// **'weightKg must be greater than zero'**
  String get sm184;

  /// No description provided for @sm185.
  ///
  /// In en, this message translates to:
  /// **'yieldQuantity must be a decimal with up to 4 places'**
  String get sm185;

  /// No description provided for @smp00.
  ///
  /// In en, this message translates to:
  /// **'{a} is not an automatic rule'**
  String smp00(String a);

  /// No description provided for @smp01.
  ///
  /// In en, this message translates to:
  /// **'A task in {a} status cannot move to {b}'**
  String smp01(String a, String b);

  /// No description provided for @smp02.
  ///
  /// In en, this message translates to:
  /// **'Account code {a} is already used for another kind of account'**
  String smp02(String a);

  /// No description provided for @smp03.
  ///
  /// In en, this message translates to:
  /// **'Cannot change status from {a} to {b}'**
  String smp03(String a, String b);

  /// No description provided for @smp04.
  ///
  /// In en, this message translates to:
  /// **'Cannot record kidding for a {a} breeding record'**
  String smp04(String a);

  /// No description provided for @smp05.
  ///
  /// In en, this message translates to:
  /// **'Could not turn this into a record: {a}'**
  String smp05(String a);

  /// No description provided for @smp06.
  ///
  /// In en, this message translates to:
  /// **'Journal entry is not balanced: lines sum to {a}, expected 0'**
  String smp06(String a);

  /// No description provided for @smp07.
  ///
  /// In en, this message translates to:
  /// **'No Accounts Payable account'**
  String get smp07;

  /// No description provided for @smp08.
  ///
  /// In en, this message translates to:
  /// **'No Accounts Receivable account'**
  String get smp08;

  /// No description provided for @smp09.
  ///
  /// In en, this message translates to:
  /// **'No AI provider could handle the request ({a}). Manual entry still works.'**
  String smp09(String a);

  /// No description provided for @smp10.
  ///
  /// In en, this message translates to:
  /// **'No location found matching \"{a}\"'**
  String smp10(String a);

  /// No description provided for @smp11.
  ///
  /// In en, this message translates to:
  /// **'Tag number {a} is already in use'**
  String smp11(String a);

  /// No description provided for @smp12.
  ///
  /// In en, this message translates to:
  /// **'The {a} must be male'**
  String smp12(String a);

  /// No description provided for @smp13.
  ///
  /// In en, this message translates to:
  /// **'The {a} must be female'**
  String smp13(String a);

  /// No description provided for @smp14.
  ///
  /// In en, this message translates to:
  /// **'This animal is already marked {a}'**
  String smp14(String a);

  /// No description provided for @smp15.
  ///
  /// In en, this message translates to:
  /// **'This draft was already {a}'**
  String smp15(String a);

  /// No description provided for @smp16.
  ///
  /// In en, this message translates to:
  /// **'Unknown feature flag: {a}'**
  String smp16(String a);

  /// No description provided for @smp17.
  ///
  /// In en, this message translates to:
  /// **'Unknown picture slot \"{a}\"'**
  String smp17(String a);

  /// No description provided for @smp18.
  ///
  /// In en, this message translates to:
  /// **'Unknown report \"{a}\"'**
  String smp18(String a);

  /// No description provided for @smp19.
  ///
  /// In en, this message translates to:
  /// **'recordId is required for {a} documents'**
  String smp19(String a);

  /// No description provided for @smp20.
  ///
  /// In en, this message translates to:
  /// **'status must be one of {a}'**
  String smp20(String a);

  /// No description provided for @smp21.
  ///
  /// In en, this message translates to:
  /// **'value must be a positive decimal and unit one of {a}'**
  String smp21(String a);

  /// No description provided for @smp22.
  ///
  /// In en, this message translates to:
  /// **'Invalid {a}'**
  String smp22(String a);

  /// No description provided for @sm186.
  ///
  /// In en, this message translates to:
  /// **'This workspace is blocked. Contact your provider.'**
  String get sm186;

  /// No description provided for @sm187.
  ///
  /// In en, this message translates to:
  /// **'This workspace licence has expired. Contact your provider.'**
  String get sm187;

  /// No description provided for @sm188.
  ///
  /// In en, this message translates to:
  /// **'Unknown setting'**
  String get sm188;

  /// No description provided for @sm189.
  ///
  /// In en, this message translates to:
  /// **'Invalid value for this setting'**
  String get sm189;

  /// No description provided for @sm190.
  ///
  /// In en, this message translates to:
  /// **'A licence for this workspace already exists'**
  String get sm190;

  /// No description provided for @sm191.
  ///
  /// In en, this message translates to:
  /// **'Licence not found'**
  String get sm191;

  /// No description provided for @sm192.
  ///
  /// In en, this message translates to:
  /// **'Write the client name'**
  String get sm192;

  /// No description provided for @sm193.
  ///
  /// In en, this message translates to:
  /// **'Choose the expiry date'**
  String get sm193;

  /// No description provided for @sm194.
  ///
  /// In en, this message translates to:
  /// **'No permission: this feature is turned off for you'**
  String get sm194;

  /// No description provided for @saLicenses.
  ///
  /// In en, this message translates to:
  /// **'Client licences'**
  String get saLicenses;

  /// No description provided for @saLicensesSub.
  ///
  /// In en, this message translates to:
  /// **'Create a client, set its expiry, block or reopen it'**
  String get saLicensesSub;

  /// No description provided for @saProviders.
  ///
  /// In en, this message translates to:
  /// **'API and provider settings'**
  String get saProviders;

  /// No description provided for @saProvidersSub.
  ///
  /// In en, this message translates to:
  /// **'The default AI key and model, and the WhatsApp version'**
  String get saProvidersSub;

  /// No description provided for @saTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme management'**
  String get saTheme;

  /// No description provided for @saThemeSub.
  ///
  /// In en, this message translates to:
  /// **'Set the leather colour for all clients'**
  String get saThemeSub;

  /// No description provided for @saAddClient.
  ///
  /// In en, this message translates to:
  /// **'Add client'**
  String get saAddClient;

  /// No description provided for @saNoLicenses.
  ///
  /// In en, this message translates to:
  /// **'No clients yet. Add the first client licence.'**
  String get saNoLicenses;

  /// No description provided for @saClientName.
  ///
  /// In en, this message translates to:
  /// **'Client name'**
  String get saClientName;

  /// No description provided for @saClientEmail.
  ///
  /// In en, this message translates to:
  /// **'Contact e-mail (optional)'**
  String get saClientEmail;

  /// No description provided for @saClientWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Workspace (optional)'**
  String get saClientWorkspace;

  /// No description provided for @saNoWorkspace.
  ///
  /// In en, this message translates to:
  /// **'No workspace yet'**
  String get saNoWorkspace;

  /// No description provided for @saExpiry.
  ///
  /// In en, this message translates to:
  /// **'Licence ends on'**
  String get saExpiry;

  /// No description provided for @saNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get saNotes;

  /// No description provided for @saNeedName.
  ///
  /// In en, this message translates to:
  /// **'Write the client name.'**
  String get saNeedName;

  /// No description provided for @saNeedExpiry.
  ///
  /// In en, this message translates to:
  /// **'Choose the date the licence ends.'**
  String get saNeedExpiry;

  /// No description provided for @saStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get saStatusActive;

  /// No description provided for @saStatusBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get saStatusBlocked;

  /// No description provided for @saStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get saStatusExpired;

  /// No description provided for @saEndsOn.
  ///
  /// In en, this message translates to:
  /// **'Ends {date}'**
  String saEndsOn(String date);

  /// No description provided for @saBlock.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get saBlock;

  /// No description provided for @saReopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get saReopen;

  /// No description provided for @saExtend.
  ///
  /// In en, this message translates to:
  /// **'Change end date'**
  String get saExtend;

  /// No description provided for @saLicenseSaved.
  ///
  /// In en, this message translates to:
  /// **'Licence saved.'**
  String get saLicenseSaved;

  /// No description provided for @saLicenseFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the licence.'**
  String get saLicenseFailed;

  /// No description provided for @saLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load this page.'**
  String get saLoadFailed;

  /// No description provided for @saSettingAiKey.
  ///
  /// In en, this message translates to:
  /// **'Default AI key'**
  String get saSettingAiKey;

  /// No description provided for @saSettingAiKeyHelp.
  ///
  /// In en, this message translates to:
  /// **'Used by workspaces that have no AI key of their own.'**
  String get saSettingAiKeyHelp;

  /// No description provided for @saSettingAiModel.
  ///
  /// In en, this message translates to:
  /// **'Default AI model'**
  String get saSettingAiModel;

  /// No description provided for @saSettingAiModelHelp.
  ///
  /// In en, this message translates to:
  /// **'The model the default key uses.'**
  String get saSettingAiModelHelp;

  /// No description provided for @saSettingWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp Graph API version'**
  String get saSettingWhatsapp;

  /// No description provided for @saSettingWhatsappHelp.
  ///
  /// In en, this message translates to:
  /// **'For every workspace\'s WhatsApp, e.g. v21.0.'**
  String get saSettingWhatsappHelp;

  /// No description provided for @saNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get saNotSet;

  /// No description provided for @saSet.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get saSet;

  /// No description provided for @saChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get saChange;

  /// No description provided for @saClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get saClear;

  /// No description provided for @saValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get saValue;

  /// No description provided for @saSettingSaved.
  ///
  /// In en, this message translates to:
  /// **'Setting saved.'**
  String get saSettingSaved;

  /// No description provided for @saSettingFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the setting.'**
  String get saSettingFailed;

  /// No description provided for @saThemeHelp.
  ///
  /// In en, this message translates to:
  /// **'The leather colour every client sees. Without \"force\", a client who chose their own colour keeps it.'**
  String get saThemeHelp;

  /// No description provided for @saThemeNone.
  ///
  /// In en, this message translates to:
  /// **'No platform theme'**
  String get saThemeNone;

  /// No description provided for @saThemeForce.
  ///
  /// In en, this message translates to:
  /// **'Force it on every client'**
  String get saThemeForce;

  /// No description provided for @saThemeForced.
  ///
  /// In en, this message translates to:
  /// **'Your provider set the leather colour for everyone.'**
  String get saThemeForced;

  /// No description provided for @navOldDashboard.
  ///
  /// In en, this message translates to:
  /// **'Old Dashboard'**
  String get navOldDashboard;

  /// No description provided for @odSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every widget of the full dashboard. Long-press a widget to move, resize or hide it.'**
  String get odSubtitle;

  /// No description provided for @odTipTitle.
  ///
  /// In en, this message translates to:
  /// **'Farming tip'**
  String get odTipTitle;

  /// No description provided for @odTipEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tip saved yet. Add one in Settings, Workspace.'**
  String get odTipEmpty;

  /// No description provided for @odNoWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Pick a workspace to see the dashboard.'**
  String get odNoWorkspace;

  /// No description provided for @homeNoNotifications.
  ///
  /// In en, this message translates to:
  /// **'No new notifications'**
  String get homeNoNotifications;

  /// No description provided for @homeNotifLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading notifications...'**
  String get homeNotifLoading;

  /// No description provided for @homeNotifError.
  ///
  /// In en, this message translates to:
  /// **'Could not load notifications. Tap to retry.'**
  String get homeNotifError;

  /// No description provided for @homeBankNone.
  ///
  /// In en, this message translates to:
  /// **'No bank accounts yet'**
  String get homeBankNone;

  /// No description provided for @homeBankLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading balances...'**
  String get homeBankLoading;

  /// No description provided for @homeBankError.
  ///
  /// In en, this message translates to:
  /// **'Could not load balances. Tap to retry.'**
  String get homeBankError;

  /// No description provided for @homeBankNoAccess.
  ///
  /// In en, this message translates to:
  /// **'Accounts are turned off for you'**
  String get homeBankNoAccess;

  /// No description provided for @homeBankTotalCount.
  ///
  /// In en, this message translates to:
  /// **'Total ({count} accounts)'**
  String homeBankTotalCount(int count);

  /// No description provided for @homeWeatherNoLocation.
  ///
  /// In en, this message translates to:
  /// **'No location set'**
  String get homeWeatherNoLocation;

  /// No description provided for @homeWeatherSetIn.
  ///
  /// In en, this message translates to:
  /// **'Set it in Settings'**
  String get homeWeatherSetIn;

  /// No description provided for @homeWeatherAskOwner.
  ///
  /// In en, this message translates to:
  /// **'Ask the owner'**
  String get homeWeatherAskOwner;

  /// No description provided for @homeWeatherLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get homeWeatherLoading;

  /// No description provided for @homeWeatherUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Weather unavailable'**
  String get homeWeatherUnavailable;

  /// No description provided for @homeWeatherRetry.
  ///
  /// In en, this message translates to:
  /// **'Tap to retry'**
  String get homeWeatherRetry;

  /// No description provided for @homeWeatherLine.
  ///
  /// In en, this message translates to:
  /// **'{temp} • {condition}'**
  String homeWeatherLine(String temp, String condition);

  /// No description provided for @homeWeatherHumidity.
  ///
  /// In en, this message translates to:
  /// **'Humidity {percent}%'**
  String homeWeatherHumidity(int percent);

  /// No description provided for @homeWeatherDetails.
  ///
  /// In en, this message translates to:
  /// **'Weather details'**
  String get homeWeatherDetails;

  /// No description provided for @homeTipsAll.
  ///
  /// In en, this message translates to:
  /// **'Farming tips'**
  String get homeTipsAll;

  /// No description provided for @homeTipsDefaultNote.
  ///
  /// In en, this message translates to:
  /// **'This is the built-in tip. Add your own in Settings, Workspace.'**
  String get homeTipsDefaultNote;

  /// No description provided for @homeClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get homeClose;

  /// No description provided for @wsWeatherTitle.
  ///
  /// In en, this message translates to:
  /// **'Weather on Home'**
  String get wsWeatherTitle;

  /// No description provided for @wsWeatherSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show the Weather card on Home and choose the farm location it uses.'**
  String get wsWeatherSubtitle;

  /// No description provided for @wsWeatherSwitch.
  ///
  /// In en, this message translates to:
  /// **'Show Weather on Home'**
  String get wsWeatherSwitch;

  /// No description provided for @wsWeatherLocation.
  ///
  /// In en, this message translates to:
  /// **'Farm location'**
  String get wsWeatherLocation;

  /// No description provided for @wsWeatherNoLocation.
  ///
  /// In en, this message translates to:
  /// **'No location set yet'**
  String get wsWeatherNoLocation;

  /// No description provided for @wsWeatherSave.
  ///
  /// In en, this message translates to:
  /// **'Save location'**
  String get wsWeatherSave;

  /// No description provided for @wsWeatherSaved.
  ///
  /// In en, this message translates to:
  /// **'Location saved: {location}'**
  String wsWeatherSaved(String location);

  /// No description provided for @wsWeatherClear.
  ///
  /// In en, this message translates to:
  /// **'Remove location'**
  String get wsWeatherClear;

  /// No description provided for @wsWeatherCleared.
  ///
  /// In en, this message translates to:
  /// **'Location removed'**
  String get wsWeatherCleared;

  /// No description provided for @wsWeatherOwnerOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the owner or an admin can change the location.'**
  String get wsWeatherOwnerOnly;

  /// No description provided for @wsWeatherNow.
  ///
  /// In en, this message translates to:
  /// **'Now: {temp}, {condition}'**
  String wsWeatherNow(String temp, String condition);

  /// No description provided for @wsWeatherEnterLocation.
  ///
  /// In en, this message translates to:
  /// **'Enter a city first'**
  String get wsWeatherEnterLocation;

  /// No description provided for @waNumberTitle.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp Business number'**
  String get waNumberTitle;

  /// No description provided for @waNumberField.
  ///
  /// In en, this message translates to:
  /// **'Enter WhatsApp Business Number'**
  String get waNumberField;

  /// No description provided for @waNumberHint.
  ///
  /// In en, this message translates to:
  /// **'+92 300 1234567'**
  String get waNumberHint;

  /// No description provided for @waNumberSave.
  ///
  /// In en, this message translates to:
  /// **'Save number'**
  String get waNumberSave;

  /// No description provided for @waNumberSaved.
  ///
  /// In en, this message translates to:
  /// **'Number saved'**
  String get waNumberSaved;

  /// No description provided for @waNumberRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove number'**
  String get waNumberRemove;

  /// No description provided for @waNumberRemoved.
  ///
  /// In en, this message translates to:
  /// **'Number removed'**
  String get waNumberRemoved;

  /// No description provided for @waNumberMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter your WhatsApp Business number to connect'**
  String get waNumberMissing;

  /// No description provided for @waNumberNeedsMeta.
  ///
  /// In en, this message translates to:
  /// **'Number saved. To finish connecting, add the Meta details in Settings, Notifications.'**
  String get waNumberNeedsMeta;

  /// No description provided for @waNumberConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected on {number}'**
  String waNumberConnected(String number);

  /// No description provided for @waNumberNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Saved {number}, but not connected yet'**
  String waNumberNotConnected(String number);

  /// No description provided for @waNumberAddMeta.
  ///
  /// In en, this message translates to:
  /// **'Add Meta details'**
  String get waNumberAddMeta;

  /// No description provided for @waNumberEnterFirst.
  ///
  /// In en, this message translates to:
  /// **'Enter a number first'**
  String get waNumberEnterFirst;

  /// No description provided for @acKindField.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get acKindField;

  /// No description provided for @acKindGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get acKindGeneral;

  /// No description provided for @acKindCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get acKindCash;

  /// No description provided for @acKindBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get acKindBank;

  /// No description provided for @acLastFourField.
  ///
  /// In en, this message translates to:
  /// **'Last 4 digits'**
  String get acLastFourField;

  /// No description provided for @acLastFourTitle.
  ///
  /// In en, this message translates to:
  /// **'Last 4 digits'**
  String get acLastFourTitle;

  /// No description provided for @acLastFourHint.
  ///
  /// In en, this message translates to:
  /// **'1234'**
  String get acLastFourHint;

  /// No description provided for @acLastFourInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter exactly 4 digits'**
  String get acLastFourInvalid;

  /// No description provided for @acLastFourNone.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get acLastFourNone;

  /// No description provided for @acLastFourSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get acLastFourSaved;

  /// No description provided for @acLastFourClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get acLastFourClear;

  /// No description provided for @waNumberLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the saved number. Check your connection.'**
  String get waNumberLoadError;

  /// No description provided for @homeNotifSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Alerts and low stock from your farm'**
  String get homeNotifSubtitle;

  /// No description provided for @mkEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit milk record'**
  String get mkEditTitle;

  /// No description provided for @sm195.
  ///
  /// In en, this message translates to:
  /// **'The last 4 digits can only be saved on a bank account'**
  String get sm195;

  /// No description provided for @sm196.
  ///
  /// In en, this message translates to:
  /// **'The weather service could not be reached. Check the internet connection and try again.'**
  String get sm196;

  /// No description provided for @sm197.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid WhatsApp Business number, e.g. +92 300 1234567'**
  String get sm197;

  /// No description provided for @bdTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup destinations'**
  String get bdTitle;

  /// No description provided for @bdHelp.
  ///
  /// In en, this message translates to:
  /// **'Every backup stays on the server. Add extra copies on a cloud drive, your own NAS or server, or this device. Copies are encrypted before they leave the server.'**
  String get bdHelp;

  /// No description provided for @bdAutoNote.
  ///
  /// In en, this message translates to:
  /// **'Automatic daily backups (02:00) are copied to every active destination too.'**
  String get bdAutoNote;

  /// No description provided for @bdNone.
  ///
  /// In en, this message translates to:
  /// **'No extra destination yet.'**
  String get bdNone;

  /// No description provided for @bdAdd.
  ///
  /// In en, this message translates to:
  /// **'Add destination'**
  String get bdAdd;

  /// No description provided for @bdAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose where to copy backups'**
  String get bdAddTitle;

  /// No description provided for @bdLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load destinations.'**
  String get bdLoadFailed;

  /// No description provided for @bdThisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get bdThisDevice;

  /// No description provided for @bdDeviceHelp.
  ///
  /// In en, this message translates to:
  /// **'A folder on this phone or computer. Copies are made when you press “Backup now” or “Copy latest backup here”.'**
  String get bdDeviceHelp;

  /// No description provided for @bdDeviceWeb.
  ///
  /// In en, this message translates to:
  /// **'Folders on this device are not available in the web app. Use Download instead.'**
  String get bdDeviceWeb;

  /// No description provided for @bdFolderNone.
  ///
  /// In en, this message translates to:
  /// **'No folder chosen.'**
  String get bdFolderNone;

  /// No description provided for @bdChooseFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose folder'**
  String get bdChooseFolder;

  /// No description provided for @bdClearFolder.
  ///
  /// In en, this message translates to:
  /// **'Stop using this folder'**
  String get bdClearFolder;

  /// No description provided for @bdCopyLatestHere.
  ///
  /// In en, this message translates to:
  /// **'Copy latest backup here'**
  String get bdCopyLatestHere;

  /// No description provided for @bdRestoreHere.
  ///
  /// In en, this message translates to:
  /// **'Restore from this folder'**
  String get bdRestoreHere;

  /// No description provided for @bdSaveToCard.
  ///
  /// In en, this message translates to:
  /// **'Save copy to SD card / USB…'**
  String get bdSaveToCard;

  /// No description provided for @bdNoBackupYet.
  ///
  /// In en, this message translates to:
  /// **'Make a backup first.'**
  String get bdNoBackupYet;

  /// No description provided for @bdFolderOk.
  ///
  /// In en, this message translates to:
  /// **'The folder works. Backups will be copied there.'**
  String get bdFolderOk;

  /// No description provided for @bdFolderBad.
  ///
  /// In en, this message translates to:
  /// **'This folder cannot be used'**
  String get bdFolderBad;

  /// No description provided for @bdFolderBadBody.
  ///
  /// In en, this message translates to:
  /// **'The app could not write to this folder. On Android, SD cards and USB drives usually need “Save copy to SD card / USB…” instead.'**
  String get bdFolderBadBody;

  /// No description provided for @bdFolderBadDetail.
  ///
  /// In en, this message translates to:
  /// **'Details: {error}'**
  String bdFolderBadDetail(String error);

  /// No description provided for @bdCopiedDevice.
  ///
  /// In en, this message translates to:
  /// **'Copied to {path}.'**
  String bdCopiedDevice(String path);

  /// No description provided for @bdSavedCard.
  ///
  /// In en, this message translates to:
  /// **'Copy saved.'**
  String get bdSavedCard;

  /// No description provided for @bdStatusConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get bdStatusConnected;

  /// No description provided for @bdStatusNeedsSignIn.
  ///
  /// In en, this message translates to:
  /// **'Needs sign-in'**
  String get bdStatusNeedsSignIn;

  /// No description provided for @bdStatusNotTested.
  ///
  /// In en, this message translates to:
  /// **'Not tested yet'**
  String get bdStatusNotTested;

  /// No description provided for @bdStatusProblem.
  ///
  /// In en, this message translates to:
  /// **'Problem'**
  String get bdStatusProblem;

  /// No description provided for @bdPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get bdPaused;

  /// No description provided for @bdTest.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get bdTest;

  /// No description provided for @bdTestOk.
  ///
  /// In en, this message translates to:
  /// **'The connection works.'**
  String get bdTestOk;

  /// No description provided for @bdTestFailed.
  ///
  /// In en, this message translates to:
  /// **'The connection failed.'**
  String get bdTestFailed;

  /// No description provided for @bdTestFailedDetail.
  ///
  /// In en, this message translates to:
  /// **'The connection failed: {error}'**
  String bdTestFailedDetail(String error);

  /// No description provided for @bdEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit settings'**
  String get bdEdit;

  /// No description provided for @bdSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get bdSignIn;

  /// No description provided for @bdSignInAgain.
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get bdSignInAgain;

  /// No description provided for @bdBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse and restore'**
  String get bdBrowse;

  /// No description provided for @bdSendLatest.
  ///
  /// In en, this message translates to:
  /// **'Send latest backup here'**
  String get bdSendLatest;

  /// No description provided for @bdSent.
  ///
  /// In en, this message translates to:
  /// **'Backup sent.'**
  String get bdSent;

  /// No description provided for @bdPause.
  ///
  /// In en, this message translates to:
  /// **'Pause copies'**
  String get bdPause;

  /// No description provided for @bdResume.
  ///
  /// In en, this message translates to:
  /// **'Resume copies'**
  String get bdResume;

  /// No description provided for @bdDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get bdDisconnect;

  /// No description provided for @bdDisconnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect this destination?'**
  String get bdDisconnectTitle;

  /// No description provided for @bdDisconnectBody.
  ///
  /// In en, this message translates to:
  /// **'New backups will no longer be copied here. Files already there are not deleted.'**
  String get bdDisconnectBody;

  /// No description provided for @bdDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Destination disconnected.'**
  String get bdDisconnected;

  /// No description provided for @bdSaved.
  ///
  /// In en, this message translates to:
  /// **'Destination saved.'**
  String get bdSaved;

  /// No description provided for @bdSavedAndWorks.
  ///
  /// In en, this message translates to:
  /// **'Saved. The connection works.'**
  String get bdSavedAndWorks;

  /// No description provided for @bdSavedButFailed.
  ///
  /// In en, this message translates to:
  /// **'Saved, but the connection failed. Check the settings.'**
  String get bdSavedButFailed;

  /// No description provided for @bdSaveAndTest.
  ///
  /// In en, this message translates to:
  /// **'Save and test'**
  String get bdSaveAndTest;

  /// No description provided for @bdKeepSecret.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to keep the saved value'**
  String get bdKeepSecret;

  /// No description provided for @bdFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This is required'**
  String get bdFieldRequired;

  /// No description provided for @bdFieldInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check this value'**
  String get bdFieldInvalid;

  /// No description provided for @bdUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not set up on this server'**
  String get bdUnavailable;

  /// No description provided for @bdOauthTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish signing in'**
  String get bdOauthTitle;

  /// No description provided for @bdOauthBody.
  ///
  /// In en, this message translates to:
  /// **'A browser window was opened. Sign in there, allow access, then come back here and press Done.'**
  String get bdOauthBody;

  /// No description provided for @bdOauthDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get bdOauthDone;

  /// No description provided for @bdOauthOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the browser.'**
  String get bdOauthOpenFailed;

  /// No description provided for @bdRemoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Backups at this destination'**
  String get bdRemoteTitle;

  /// No description provided for @bdRemoteEmpty.
  ///
  /// In en, this message translates to:
  /// **'No backups found here.'**
  String get bdRemoteEmpty;

  /// No description provided for @bdRemoteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read this destination.'**
  String get bdRemoteFailed;

  /// No description provided for @bdRestoreHint.
  ///
  /// In en, this message translates to:
  /// **'Restoring always creates a NEW workspace. Your current one is not changed.'**
  String get bdRestoreHint;

  /// No description provided for @bdCopiedTo.
  ///
  /// In en, this message translates to:
  /// **'Copied to {n} destination(s)'**
  String bdCopiedTo(int n);

  /// No description provided for @bdCopyFailedCount.
  ///
  /// In en, this message translates to:
  /// **'{n} copy failed'**
  String bdCopyFailedCount(int n);

  /// No description provided for @bdBackupDoneCopies.
  ///
  /// In en, this message translates to:
  /// **'Backup completed. Copied to {ok} of {total} destinations.'**
  String bdBackupDoneCopies(int ok, int total);

  /// No description provided for @bdBackupDoneSomeFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup completed, but {failed} copy failed. See Backup destinations.'**
  String bdBackupDoneSomeFailed(int failed);

  /// No description provided for @bdPGoogleDrive.
  ///
  /// In en, this message translates to:
  /// **'Google Drive'**
  String get bdPGoogleDrive;

  /// No description provided for @bdPDropbox.
  ///
  /// In en, this message translates to:
  /// **'Dropbox'**
  String get bdPDropbox;

  /// No description provided for @bdPOneDrive.
  ///
  /// In en, this message translates to:
  /// **'Microsoft OneDrive'**
  String get bdPOneDrive;

  /// No description provided for @bdPS3.
  ///
  /// In en, this message translates to:
  /// **'Amazon S3 / Cloudflare R2'**
  String get bdPS3;

  /// No description provided for @bdPWebdav.
  ///
  /// In en, this message translates to:
  /// **'LAN / NAS (WebDAV)'**
  String get bdPWebdav;

  /// No description provided for @bdPFtp.
  ///
  /// In en, this message translates to:
  /// **'FTP / FTPS server'**
  String get bdPFtp;

  /// No description provided for @bdPSftp.
  ///
  /// In en, this message translates to:
  /// **'SFTP server'**
  String get bdPSftp;

  /// No description provided for @bdPSmb.
  ///
  /// In en, this message translates to:
  /// **'LAN / NAS (SMB share)'**
  String get bdPSmb;

  /// No description provided for @bdPFolder.
  ///
  /// In en, this message translates to:
  /// **'Server folder / external drive'**
  String get bdPFolder;

  /// No description provided for @bdFEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Endpoint address'**
  String get bdFEndpoint;

  /// No description provided for @bdFRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get bdFRegion;

  /// No description provided for @bdFBucket.
  ///
  /// In en, this message translates to:
  /// **'Bucket name'**
  String get bdFBucket;

  /// No description provided for @bdFAccessKey.
  ///
  /// In en, this message translates to:
  /// **'Access key ID'**
  String get bdFAccessKey;

  /// No description provided for @bdFSecretKey.
  ///
  /// In en, this message translates to:
  /// **'Secret access key'**
  String get bdFSecretKey;

  /// No description provided for @bdFPrefix.
  ///
  /// In en, this message translates to:
  /// **'Folder prefix'**
  String get bdFPrefix;

  /// No description provided for @bdFPathStyle.
  ///
  /// In en, this message translates to:
  /// **'Path-style addressing'**
  String get bdFPathStyle;

  /// No description provided for @bdFUrl.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get bdFUrl;

  /// No description provided for @bdFUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get bdFUsername;

  /// No description provided for @bdFPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get bdFPassword;

  /// No description provided for @bdFFolder.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get bdFFolder;

  /// No description provided for @bdFHost.
  ///
  /// In en, this message translates to:
  /// **'Server name or address'**
  String get bdFHost;

  /// No description provided for @bdFPort.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get bdFPort;

  /// No description provided for @bdFSecure.
  ///
  /// In en, this message translates to:
  /// **'Secure connection (FTPS)'**
  String get bdFSecure;

  /// No description provided for @bdFSelfSigned.
  ///
  /// In en, this message translates to:
  /// **'Accept a self-signed certificate'**
  String get bdFSelfSigned;

  /// No description provided for @bdFPath.
  ///
  /// In en, this message translates to:
  /// **'Folder path'**
  String get bdFPath;

  /// No description provided for @bdFShare.
  ///
  /// In en, this message translates to:
  /// **'Share name'**
  String get bdFShare;

  /// No description provided for @sm198.
  ///
  /// In en, this message translates to:
  /// **'Backup destination not found'**
  String get sm198;

  /// No description provided for @sm199.
  ///
  /// In en, this message translates to:
  /// **'This kind of backup destination is not supported'**
  String get sm199;

  /// No description provided for @sm200.
  ///
  /// In en, this message translates to:
  /// **'Some settings need attention'**
  String get sm200;

  /// No description provided for @sm201.
  ///
  /// In en, this message translates to:
  /// **'This destination does not use a browser sign-in'**
  String get sm201;

  /// No description provided for @sm202.
  ///
  /// In en, this message translates to:
  /// **'This sign-in is not set up on the server yet. Ask the server administrator.'**
  String get sm202;

  /// No description provided for @sm203.
  ///
  /// In en, this message translates to:
  /// **'Connect this destination first'**
  String get sm203;

  /// No description provided for @sm204.
  ///
  /// In en, this message translates to:
  /// **'The backup destination could not be reached'**
  String get sm204;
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
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

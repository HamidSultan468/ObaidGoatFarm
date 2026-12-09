import 'package:intl/intl.dart';
import '../accounting/money_format.dart';
import '../l10n/date_l10n.dart';
import '../l10n/domain_labels.dart';
import '../l10n/generated/app_localizations.dart';

/// The reports are built by the backend with English titles, column headings
/// and metric names (and the same text goes into the CSV/Excel/PDF exports).
/// On screen they are shown in the user's language by looking each phrase up
/// here; anything not recognised (a member's name, an account the user made)
/// is shown exactly as it came.
///
/// GENERATED from the backend's report strings — keep in step with
/// `backend/src/modules/analytics/analytics.service.ts`.
String reportText(AppLocalizations l, String s) {
  final known = _known(l, s);
  if (known != null) return known;
  final audit = RegExp(r'^Actions matching "(.*)"( \(latest 2000\))?$').firstMatch(s);
  if (audit != null) {
    final base = l.rpAuditTitle(audit.group(1)!);
    return audit.group(2) != null ? l.rpAuditLatest(base) : base;
  }
  final plain = RegExp(r'^Actions( \(latest 2000\))?$').firstMatch(s);
  if (plain != null) return plain.group(1) != null ? l.rpAuditLatest(l.rpActions) : l.rpActions;
  return s;
}

String? _known(AppLocalizations l, String s) => switch (s) {
  'Summary' => l.rpSummary,
  'Monthly trend' => l.rpMonthlyTrend,
  'Income by category' => l.rpIncomeByCategory,
  'Expenses by category' => l.rpExpensesByCategory,
  'Assets' => l.rpAssets,
  'Liabilities' => l.rpLiabilities,
  'Equity' => l.rpEquity,
  'Check' => l.rpCheck,
  'Trial balance' => l.rpTrialBalance,
  'Herd movement' => l.rpHerdMovement,
  'Kidding' => l.rpKidding,
  'Health events' => l.rpHealthEvents,
  'Profit by animal' => l.rpProfitByAnimal,
  'Weight gain (first and last weighing in the period)' => l.rpWeightGainFirstAndLastWeighingInThePerio,
  'By parcel' => l.rpByParcel,
  'By category' => l.rpByCategory,
  'Activity' => l.rpActivity,
  'Recorded actions by member' => l.rpRecordedActionsByMember,
  'Report' => l.rpReport,
  'Metric' => l.rpMetric,
  'Amount' => l.rpAmount,
  'Month' => l.rpMonth,
  'Income' => l.rpIncome,
  'Expenses' => l.rpExpenses,
  'Net' => l.rpNet,
  'Code' => l.rpCode,
  'Account' => l.rpAccount,
  'Balance' => l.rpBalance,
  'Line' => l.rpLine,
  'Type' => l.rpType,
  'Debit' => l.rpDebit,
  'Credit' => l.rpCredit,
  'Value' => l.rpValue,
  'Records' => l.rpRecords,
  'Tag' => l.rpTag,
  'Name' => l.rpName,
  'Status' => l.rpStatus,
  'Breed' => l.rpBreed,
  'Sex' => l.rpSex,
  'First' => l.rpFirst,
  'kg' => l.rpKg,
  'Last' => l.rpLast,
  'Gain kg' => l.rpGainKg,
  'Days' => l.rpDays,
  'g/day' => l.rpGDay,
  'Land' => l.rpLand,
  'Tenure' => l.rpTenure,
  'Kanal' => l.rpKanal,
  'Category' => l.rpCategory,
  'When (UTC)' => l.rpWhenUTC,
  'User' => l.rpUser,
  'Action' => l.rpAction,
  'Area' => l.rpArea,
  'Record' => l.rpRecord,
  'IP' => l.rpIP,
  'Count' => l.rpCount,
  'Member' => l.rpMember,
  'Actions' => l.rpActions,
  'Total income' => l.rpTotalIncome,
  'Total expenses' => l.rpTotalExpenses,
  'Net profit' => l.rpNetProfit,
  'Cash and bank: money in' => l.rpCashAndBankMoneyIn,
  'Cash and bank: money out' => l.rpCashAndBankMoneyOut,
  'Cash and bank: net change' => l.rpCashAndBankNetChange,
  'Total assets' => l.rpTotalAssets,
  'Total liabilities' => l.rpTotalLiabilities,
  'Total equity' => l.rpTotalEquity,
  'Current earnings (income - expenses, not yet closed)' => l.rpCurrentEarningsIncomeExpensesNotYetClose,
  'Difference (must be 0.00)' => l.rpDifferenceMustBe000,
  'Animals on the farm now' => l.rpAnimalsOnTheFarmNow,
  'Born on the farm (period)' => l.rpBornOnTheFarmPeriod,
  'Purchased (period)' => l.rpPurchasedPeriod,
  'Sold (period)' => l.rpSoldPeriod,
  'Died (period)' => l.rpDiedPeriod,
  'Mortality % (deaths / herd now + animals that left in the period)' => l.rpMortalityDeathsHerdNowAnimalsThatLeftInT,
  'Kiddings recorded' => l.rpKiddingsRecorded,
  'Kids born (incl. stillborn)' => l.rpKidsBornInclStillborn,
  'Kids alive at birth' => l.rpKidsAliveAtBirth,
  'Kid survival' => l.rpKidSurvival,
  'Average litter size' => l.rpAverageLitterSize,
  'Total' => l.rpTotal,
  'Ledger' => l.rpLedger,
  'Drafts' => l.rpDrafts,
  'Backups' => l.rpBackups,
  'Notifications' => l.rpNotifications,
  'Documents' => l.rpDocuments,
  'AI' => l.rpAI,
  'WhatsApp' => l.rpWhatsApp,
  'Entries posted' => l.rpEntriesPosted,
  'Reversals' => l.rpReversals,
  'Rejected entries' => l.rpRejectedEntries,
  'Awaiting approval now' => l.rpAwaitingApprovalNow,
  'Created and still pending' => l.rpCreatedAndStillPending,
  'Approved' => l.rpApproved,
  'Rejected' => l.rpRejected,
  'Completed' => l.rpCompleted,
  'Failed' => l.rpFailed,
  'Created' => l.rpCreated,
  'Emails sent' => l.rpEmailsSent,
  'Emails failed' => l.rpEmailsFailed,
  'Uploaded' => l.rpUploaded,
  'Requests succeeded' => l.rpRequestsSucceeded,
  'Requests failed' => l.rpRequestsFailed,
  'Messages processed' => l.rpMessagesProcessed,
  'Messages ignored / failed' => l.rpMessagesIgnoredFailed,
  _ => null,
};

/// Menu name of a report id ("financial-summary").
String reportNameLabel(AppLocalizations l, String id) => switch (id) {
  'financial-summary' => l.rnFinancialSummary,
  'balance-sheet' => l.rnBalanceSheet,
  'trial-balance' => l.rnTrialBalance,
  'land' => l.rnLandIncomeExpenses,
  'farm-performance' => l.rnFarmPerformance,
  'animal-growth' => l.rnAnimalGrowth,
  'audit-log' => l.rnAuditLog,
  'operations' => l.rnOperations,
  _ => id,
};

/// "01 Oct 2026 – 31 Oct 2026" / "As of 01 Oct 2026" written by the backend,
/// shown with the month names of the picked language.
String reportPeriodLabel(AppLocalizations l, String period) {
  DateTime? parse(String text) {
    try {
      return DateFormat('dd MMM yyyy', 'en').parseStrict(text.trim());
    } catch (_) {
      return null;
    }
  }

  String show(DateTime d) => formatDateL10n(l.localeName, DateTime.utc(d.year, d.month, d.day));

  if (period.startsWith('As of ')) {
    final d = parse(period.substring(6));
    return d == null ? period : l.rpPeriodAsOf(show(d));
  }
  final parts = period.split(' – ');
  if (parts.length == 2) {
    final a = parse(parts[0]);
    final b = parse(parts[1]);
    if (a != null && b != null) return '${show(a)} – ${show(b)}';
  }
  return period;
}

const _enumColumns = {'type', 'status', 'tenure', 'sex'};

/// A table cell in the user's language: money with "Rs.", text labels
/// translated, enum codes (ASSET, ACTIVE…) in words.
String reportCellText(AppLocalizations l, String columnKey, String type, dynamic value, String formatted) {
  if (value == null || value == '') return '';
  if (type == 'money') return formatCurrency(value.toString());
  if (type != 'text') return formatted;
  final text = value.toString();
  if (columnKey == 'metric' || columnKey == 'area') return reportText(l, text);
  if (columnKey == 'name') return reportText(l, accountNameLabel(l, text));
  if (_enumColumns.contains(columnKey)) {
    final upper = text.toUpperCase().replaceAll(' ', '_');
    final label = enumLabel(l, upper);
    // enumLabel falls back to English words for unknown values — keep the original then.
    return label == humanizeFallback(upper) ? text : label;
  }
  if (columnKey == 'code' || columnKey == 'tagNumber') return text;
  return reportText(l, text);
}

String humanizeFallback(String v) => v
    .toLowerCase()
    .split('_')
    .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
    .join(' ');

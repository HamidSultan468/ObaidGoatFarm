import '../farm/farm_format.dart' show daysUntil, humanizeEnum;
import 'generated/app_localizations.dart';
import 'role_label.dart';

/// Server enum values ("VACCINATION", "UNDER_TREATMENT") turned into text in
/// the language the user picked. An unrecognised value falls back to the
/// readable English form rather than disappearing.

String healthTypeLabel(AppLocalizations l, String type) => switch (type) {
  'CHECKUP' => l.hrCheckup,
  'ILLNESS' => l.hrIllness,
  'TREATMENT' => l.hrTreatment,
  'VACCINATION' => l.hrVaccination,
  'DEWORMING' => l.hrDeworming,
  'MEDICATION' => l.hrMedication,
  'INJURY' => l.hrInjury,
  'OTHER' => l.hrOther,
  _ => humanizeEnum(type),
};

String sexLabel(AppLocalizations l, String sex) => switch (sex) {
  'MALE' => l.sexMale,
  'FEMALE' => l.sexFemale,
  _ => humanizeEnum(sex),
};

String healthStatusLabel(AppLocalizations l, String status) => switch (status) {
  'HEALTHY' => l.hsHealthy,
  'SICK' => l.hsSick,
  'UNDER_TREATMENT' => l.hsUnderTreatment,
  'QUARANTINED' => l.hsQuarantined,
  _ => humanizeEnum(status),
};

String animalStatusLabel(AppLocalizations l, String status) => switch (status) {
  'ACTIVE' => l.asActive,
  'SOLD' => l.asSold,
  'DECEASED' => l.asDeceased,
  _ => humanizeEnum(status),
};

String breedingStatusLabel(AppLocalizations l, String status) => switch (status) {
  'MATED' => l.bsMated,
  'PREGNANT' => l.bsPregnant,
  'NOT_PREGNANT' => l.bsNotPregnant,
  'KIDDED' => l.bsKidded,
  'ABORTED' => l.bsAborted,
  _ => humanizeEnum(status),
};

String taskStatusLabel(AppLocalizations l, String status) => switch (status) {
  'PENDING' => l.taskStatusPending,
  'IN_PROGRESS' => l.taskStatusInProgress,
  'DONE' => l.taskStatusDone,
  _ => humanizeEnum(status),
};

String taskPriorityLabel(AppLocalizations l, String priority) => switch (priority) {
  'LOW' => l.taskPriorityLow,
  'MEDIUM' => l.taskPriorityMedium,
  'HIGH' => l.taskPriorityHigh,
  _ => humanizeEnum(priority),
};

String areaUnitLabel(AppLocalizations l, String unit) => switch (unit) {
  'SQUARE_FOOT' => l.unitSquareFoot,
  'SQUARE_METER' => l.unitSquareMeter,
  'MARLA' => l.unitMarla,
  'KANAL' => l.unitKanal,
  'ACRE' => l.unitAcre,
  'HECTARE' => l.unitHectare,
  _ => humanizeEnum(unit),
};

String entryTypeLabel(AppLocalizations l, String type) => switch (type) {
  'MANUAL' => l.etManual,
  'INCOME' => l.etIncome,
  'EXPENSE' => l.etExpense,
  'TRANSFER' => l.etTransfer,
  'INVOICE' => l.etInvoice,
  'PAYMENT_RECEIVED' => l.etPaymentReceived,
  'PAYMENT_MADE' => l.etPaymentMade,
  'OPENING_BALANCE' => l.etOpeningBalance,
  'RECURRING' => l.etRecurring,
  _ => humanizeEnum(type),
};

/// The backend's English forecast condition ("Light rain") in the picked language.
String weatherConditionLabel(AppLocalizations l, String condition) => switch (condition) {
  'Clear' => l.wxClear,
  'Mostly clear' => l.wxMostlyClear,
  'Partly cloudy' => l.wxPartlyCloudy,
  'Overcast' => l.wxOvercast,
  'Fog' => l.wxFog,
  'Light drizzle' => l.wxLightDrizzle,
  'Drizzle' => l.wxDrizzle,
  'Dense drizzle' => l.wxDenseDrizzle,
  'Light rain' => l.wxLightRain,
  'Rain' => l.wxRain,
  'Heavy rain' => l.wxHeavyRain,
  'Light snow' => l.wxLightSnow,
  'Snow' => l.wxSnow,
  'Heavy snow' => l.wxHeavySnow,
  'Rain showers' => l.wxRainShowers,
  'Violent showers' => l.wxViolentShowers,
  'Thunderstorm' => l.wxThunderstorm,
  'Thunderstorm with hail' => l.wxThunderstormHail,
  'Unknown' => l.wxUnknown,
  _ => condition,
};

/// The seven accounts every workspace is created with, in the picked
/// language. Accounts the user adds keep exactly the name they typed.
String accountNameLabel(AppLocalizations l, String name) => switch (name) {
  'Cash' => l.acctCash,
  'Bank Account' => l.acctBank,
  'Accounts Receivable' => l.acctReceivable,
  'Accounts Payable' => l.acctPayable,
  "Owner's Equity" => l.acctOwnersEquity,
  'Household Cash' => l.acctHhCash,
  'Household Bank Account' => l.acctHhBank,
  'Salary' => l.acctSalary,
  'Other Household Income' => l.acctHhOtherIncome,
  'Groceries' => l.acctGroceries,
  'Utilities' => l.acctUtilities,
  'Medical' => l.acctMedical,
  'Education' => l.acctEducation,
  'Transport' => l.acctTransport,
  'Other Household Expense' => l.acctHhOtherExpense,
  'Sales Income' => l.acctSalesIncome,
  'General Expense' => l.acctGeneralExpense,
  _ => name,
};

/// Any server enum value ("PENDING_APPROVAL", "LEASED_IN") in the picked
/// language — one table for every module, so the same word is translated the
/// same way everywhere. Unknown values fall back to the readable English form.
String enumLabel(AppLocalizations l, String v) => switch (v) {
  'SUPER_ADMIN_OWNER' || 'OWNER' || 'ADMIN' || 'MANAGER' || 'ACCOUNTANT' || 'STAFF' || 'VIEWER' => roleLabel(l, v),
  'USER' => l.evUser,
  // Accounts
  'ASSET' => l.evAsset,
  'LIABILITY' => l.evLiability,
  'EQUITY' => l.evEquity,
  'INCOME' || 'EXPENSE' || 'TRANSFER' || 'INVOICE' || 'PAYMENT_RECEIVED' || 'PAYMENT_MADE' || 'OPENING_BALANCE' || 'RECURRING' => entryTypeLabel(l, v),
  'MANUAL' => l.etManual,
  'CASH' => l.evCash,
  'BANK' => l.evBank,
  'RECEIVABLE' => l.evReceivable,
  'PAYABLE' => l.evPayable,
  'GENERAL' => l.evGeneral,
  'POSTED' => l.evPosted,
  'PENDING_APPROVAL' => l.evPendingApproval,
  'REJECTED' => l.evRejected,
  'DRAFT' => l.evDraft,
  'ISSUED' => l.evIssued,
  'PAID' => l.evPaid,
  'DAILY' => l.evDaily,
  'WEEKLY' => l.evWeekly,
  'MONTHLY' => l.evMonthly,
  'YEARLY' => l.evYearly,
  // Contacts
  'CUSTOMER' => l.evCustomer,
  'SUPPLIER' => l.evSupplier,
  'BOTH' => l.evBoth,
  'DELIVERED' => l.evDelivered,
  // Animals
  'MALE' || 'FEMALE' => sexLabel(l, v),
  'ACTIVE' || 'SOLD' || 'DECEASED' => animalStatusLabel(l, v),
  'HEALTHY' || 'SICK' || 'UNDER_TREATMENT' || 'QUARANTINED' => healthStatusLabel(l, v),
  'BORN_ON_FARM' => l.evBornOnFarm,
  'PURCHASED' => l.evPurchased,
  'GIFTED' => l.evGifted,
  'CHECKUP' || 'ILLNESS' || 'TREATMENT' || 'VACCINATION' || 'DEWORMING' || 'MEDICATION' || 'INJURY' => healthTypeLabel(l, v),
  'OTHER' => l.hrOther,
  'NATURAL' => l.evNatural,
  'ARTIFICIAL_INSEMINATION' => l.evArtificialInsemination,
  'MATED' || 'PREGNANT' || 'NOT_PREGNANT' || 'KIDDED' || 'ABORTED' => breedingStatusLabel(l, v),
  'GOAT' => l.evSpeciesGoat,
  // Land and crops
  'SQUARE_FOOT' || 'SQUARE_METER' || 'MARLA' || 'KANAL' || 'ACRE' || 'HECTARE' => areaUnitLabel(l, v),
  'OWNED' => l.evOwned,
  'LEASED_IN' => l.evLeasedIn,
  'LEASED_OUT' => l.evLeasedOut,
  'RENTED_OUT' => l.evRentedOut,
  'LEASE_ENDED' => l.evLeaseEnded,
  'PLANTED' => l.evPlanted,
  'GROWING' => l.kpiGrowing,
  'HARVESTED' => l.evHarvested,
  'FAILED' => l.evFailed,
  // Documents, tasks, tips
  'ANIMAL' => l.evAnimal,
  'LAND' => l.evLand,
  'TRANSACTION' => l.evTransaction,
  'CONTACT' => l.evContact,
  'LOW' || 'MEDIUM' || 'HIGH' => taskPriorityLabel(l, v),
  'PENDING' || 'IN_PROGRESS' || 'DONE' => taskStatusLabel(l, v),
  'GOAT_FARM' => l.navGoatFarm,
  'DAIRY_FARM' => l.catDairyFarm,
  'AGRICULTURE' => l.navCrops,
  'HOUSEHOLD' => l.evHousehold,
  // Delivery, backups, AI, WhatsApp
  'SENT' => l.evSent,
  'SKIPPED' => l.evSkipped,
  'SCHEDULED' => l.evScheduled,
  'RUNNING' => l.evRunning,
  'COMPLETED' => l.evCompleted,
  'AI_TEXT' => l.evAiText,
  'AI_RECEIPT' => l.evAiReceipt,
  'WHATSAPP' => l.evWhatsapp,
  'ANIMAL_HEALTH' => l.evAnimalHealth,
  'ANIMAL_WEIGHT' => l.evAnimalWeight,
  'APPROVED' => l.evApproved,
  'INBOUND' => l.evInbound,
  'OUTBOUND' => l.evOutbound,
  'RECEIVED' => l.evReceived,
  'PROCESSED' => l.evProcessed,
  'IGNORED' => l.evIgnored,
  _ => humanizeEnum(v),
};

/// A notification category's heading ("FARM_HEALTH") in the picked language.
String notificationCategoryLabel(AppLocalizations l, String category) => switch (category) {
  'FARM_HEALTH' => l.ncFarmHealth,
  'FARM_BREEDING' => l.ncFarmBreeding,
  'LAND_LEASE' => l.ncLandLease,
  'APPROVALS' => l.ncApprovals,
  'DRAFTS' => l.ncDrafts,
  'BACKUP' => l.ncBackup,
  'ANNOUNCEMENT' => l.ncAnnouncement,
  'STAFF_TASK' => l.ncStaffTask,
  'CONTACT_ACTIVITY' => l.ncContactActivity,
  _ => humanizeEnum(category),
};

/// `today`, `tomorrow`, `in 5 days`, `3 days overdue` in the picked language.
String dueLabelL10n(AppLocalizations l, DateTime date, DateTime now) {
  final days = daysUntil(date, now);
  if (days == 0) return l.dueToday;
  if (days == 1) return l.dueTomorrow;
  if (days > 1) return l.dueInDays(days);
  return days == -1 ? l.dueOverdue1 : l.dueOverdueDays(-days);
}

/// Age as `2y 3m` / `5m` / `12d` (or the Urdu equivalent); null without a birth date.
String? ageLabelL10n(AppLocalizations l, DateTime? dateOfBirth, DateTime now) {
  if (dateOfBirth == null) return null;
  final birth = DateTime.utc(dateOfBirth.year, dateOfBirth.month, dateOfBirth.day);
  final today = DateTime.utc(now.year, now.month, now.day);
  if (today.isBefore(birth)) return null;

  var months = (today.year - birth.year) * 12 + today.month - birth.month;
  if (today.day < birth.day) months -= 1;
  if (months <= 0) return l.ageDays(today.difference(birth).inDays);
  final years = months ~/ 12;
  final rest = months % 12;
  if (years == 0) return l.ageMonths(rest);
  return rest == 0 ? l.ageYears(years) : l.ageYearsMonths(years, rest);
}

/// A ledger memo in the picked language. The ledger writes "Reversal" /
/// "Reversal of: …" itself when an entry is reversed; every other memo is
/// the user's own words and is shown exactly as typed.
String memoLabel(AppLocalizations l, String memo) {
  if (memo == 'Reversal') return l.memoReversal;
  if (memo.startsWith('Reversal of: ')) return l.memoReversalOf(memo.substring('Reversal of: '.length));
  return memo;
}

/// The device name this app registered for a session ("Web browser") in the
/// picked language; a name set by anyone else is shown as it is.
String deviceNameLabel(AppLocalizations l, String name) => switch (name) {
  'Android device' => l.deviceAndroid,
  'iPhone/iPad' => l.deviceIos,
  'Windows PC' => l.deviceWindows,
  'Mac' => l.deviceMac,
  'Linux PC' => l.deviceLinux,
  'Web browser' => l.deviceWeb,
  'Device' => l.deviceOther,
  _ => name,
};

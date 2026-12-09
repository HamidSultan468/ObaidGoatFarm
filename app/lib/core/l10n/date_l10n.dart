import 'package:intl/intl.dart';
import 'generated/app_localizations.dart';

/// `04 Nov 2026` / `۰۴ نومبر ۲۰۲۶` — the calendar date as sent by the API
/// (UTC midnight, so it never shifts a day), with the month name in the
/// language the user picked. [localeName] is `AppLocalizations.localeName`.
String formatDateL10n(String localeName, DateTime date) {
  final utc = date.isUtc ? date : DateTime.utc(date.year, date.month, date.day);
  return DateFormat('dd MMM yyyy', localeName).format(utc);
}

/// Short weekday name (`Mon` / `پیر`) for [date] in the picked language.
String weekdayShortL10n(String localeName, DateTime date) => DateFormat('E', localeName).format(date);

/// `7:05 AM` / `7:05 صبح` — a 12-hour clock whose AM/PM words follow the picked
/// language, with English digits in both.
String timeLabelL10n(AppLocalizations l, int hour, int minute) {
  final h12 = hour % 12 == 0 ? 12 : hour % 12;
  return '$h12:${minute.toString().padLeft(2, '0')} ${hour < 12 ? l.timeAm : l.timePm}';
}

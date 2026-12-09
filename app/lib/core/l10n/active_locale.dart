import 'package:flutter/widgets.dart';
import 'generated/app_localizations.dart';

/// The language the app is showing right now ("en" or "ur"), kept in step by
/// `ChawliSmartFarmsApp`. Code that has no `BuildContext` (error
/// messages, the offline queue) reads it so it still speaks the user's
/// language.
String activeLanguageCode = 'en';

/// Strings for [activeLanguageCode], for code that has no `BuildContext`.
AppLocalizations currentL10n() => lookupAppLocalizations(Locale(activeLanguageCode));

/// Strings for an explicit choice, or for the device language when none was
/// made — the same resolution `ChawliSmartFarmsApp` applies.
AppLocalizations l10nForLocale(Locale? chosen) {
  final device = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  return lookupAppLocalizations(Locale((chosen?.languageCode ?? device) == 'ur' ? 'ur' : 'en'));
}

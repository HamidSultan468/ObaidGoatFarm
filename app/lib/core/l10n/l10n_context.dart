import 'package:flutter/widgets.dart';
import 'generated/app_localizations.dart';

extension L10nContext on BuildContext {
  /// The strings for the language the user picked — every visible label goes
  /// through this so a language is always shown on its own, never mixed.
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

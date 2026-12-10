import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../layout/tab_layout.dart' show readSavedSetting, saveSetting;

const _storageKey = 'locale';
const startInEnglishStorageKey = 'start_in_english';

/// English is the base / home language of the app.
const baseLocale = Locale('en');

/// The interface language. The app always opens in English (the base
/// language) unless the user turned off "Start in English" in Settings ->
/// Language, in which case the language chosen last time is restored. The
/// device language is never used on its own, so a phone set to another
/// language still opens in English.
final localeProvider = NotifierProvider<LocaleController, Locale>(LocaleController.new);

class LocaleController extends Notifier<Locale> {
  @override
  Locale build() {
    _loadSaved();
    return baseLocale;
  }

  Future<void> _loadSaved() async {
    if (await readSavedSetting(ref, startInEnglishStorageKey) != '0') return;
    final saved = await readSavedSetting(ref, _storageKey);
    if ((saved == 'en' || saved == 'ur') && ref.mounted) state = Locale(saved!);
  }

  void setLocale(Locale locale) {
    state = locale;
    saveSetting(ref, _storageKey, locale.languageCode);
  }
}

/// Settings -> Language -> "Start in English" (on by default).
final startInEnglishProvider = NotifierProvider<StartInEnglishController, bool>(StartInEnglishController.new);

class StartInEnglishController extends Notifier<bool> {
  @override
  bool build() {
    _load();
    return true;
  }

  Future<void> _load() async {
    final saved = await readSavedSetting(ref, startInEnglishStorageKey);
    if (ref.mounted) state = saved != '0';
  }

  void set(bool value) {
    state = value;
    saveSetting(ref, startInEnglishStorageKey, value ? '1' : '0');
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/secure_storage_provider.dart';

const _storageKey = 'locale';

/// Null means "follow the system locale" (resolved against supportedLocales
/// by Flutter itself). A non-null value is an explicit user choice made in
/// Settings, which overrides the system default for this app only.
/// Persisted (see [_storageKey]) so it survives a reload in the same
/// browser profile — a fresh incognito window or a different profile still
/// starts from the system default, since that storage is never shared
/// across browser profiles by design.
final localeProvider = NotifierProvider<LocaleController, Locale?>(LocaleController.new);

class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() {
    _loadSaved();
    return null;
  }

  Future<void> _loadSaved() async {
    final saved = await ref.read(secureStorageProvider).read(_storageKey);
    if (saved != null && saved.isNotEmpty) state = Locale(saved);
  }

  void setLocale(Locale? locale) {
    state = locale;
    final storage = ref.read(secureStorageProvider);
    if (locale == null) {
      storage.delete(_storageKey);
    } else {
      storage.write(_storageKey, locale.languageCode);
    }
  }
}

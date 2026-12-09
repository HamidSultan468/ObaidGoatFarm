import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/secure_storage_provider.dart';
import 'app_theme.dart';

const _storageKey = 'theme_variant';
const _modeStorageKey = 'theme_mode';

/// The user's chosen visual theme ("Modern Blue" is the default). Persisted
/// (see [_storageKey]) so it survives a reload in the same browser profile —
/// a fresh incognito window or a different profile still starts from the
/// default, since that storage is never shared across browser profiles by
/// design.
final themeVariantProvider = NotifierProvider<ThemeVariantController, AppThemeVariant>(ThemeVariantController.new);

class ThemeVariantController extends Notifier<AppThemeVariant> {
  @override
  AppThemeVariant build() {
    _loadSaved();
    return AppThemeVariant.modernBlue;
  }

  Future<void> _loadSaved() async {
    final saved = await ref.read(secureStorageProvider).read(_storageKey);
    if (saved == null) return;
    for (final variant in AppThemeVariant.values) {
      if (variant.name == saved) {
        state = variant;
        return;
      }
    }
  }

  void setVariant(AppThemeVariant variant) {
    state = variant;
    ref.read(secureStorageProvider).write(_storageKey, variant.name);
  }
}

/// A manual Day/Night override, independent of theme variant — "System"
/// (the default) follows the OS's own light/dark setting, same as before
/// this existed; "Day"/"Night" pin the app to light or dark regardless of
/// the OS setting, for anyone whose device doesn't have one configured.
final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(ThemeModeController.new);

class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    _loadSaved();
    return ThemeMode.system;
  }

  Future<void> _loadSaved() async {
    final saved = await ref.read(secureStorageProvider).read(_modeStorageKey);
    state = switch (saved) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  void setMode(ThemeMode mode) {
    state = mode;
    ref.read(secureStorageProvider).write(_modeStorageKey, mode.name);
  }
}

const _accentStorageKey = 'accent_color';

/// Ready-made accent colours offered in Settings -> Appearance. Index 0 of the
/// UI is "Default" (null): the chosen theme keeps its own primary colour.
const accentChoices = <Color>[
  Color(0xFF2F6FED), // blue
  Color(0xFF0E9F6E), // emerald
  Color(0xFF14B8A6), // teal
  Color(0xFF7C3AED), // violet
  Color(0xFFDB2777), // pink
  Color(0xFFDC2626), // red
  Color(0xFFEA580C), // orange
  Color(0xFFB7791F), // gold
  Color(0xFF475569), // slate
];

/// The user's own accent colour for buttons, highlights and the active menu
/// item, or null to keep the theme's colour. Saved on this device.
final accentColorProvider = NotifierProvider<AccentColorController, Color?>(AccentColorController.new);

class AccentColorController extends Notifier<Color?> {
  @override
  Color? build() {
    _loadSaved();
    return null;
  }

  Future<void> _loadSaved() async {
    final saved = int.tryParse(await ref.read(secureStorageProvider).read(_accentStorageKey) ?? '');
    if (saved != null) state = Color(saved);
  }

  void setAccent(Color? color) {
    state = color;
    ref.read(secureStorageProvider).write(_accentStorageKey, color == null ? '' : '${color.toARGB32()}');
  }
}

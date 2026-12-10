import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/api/token_storage.dart';
import 'core/l10n/active_locale.dart';
import 'core/l10n/generated/app_localizations.dart';
import 'core/l10n/locale_controller.dart';
import 'core/router/app_router.dart';
import 'core/theme/appearance_controller.dart';
import 'core/theme/chawli_theme.dart';
import 'core/theme/font_scale_controller.dart';

/// Transparent status and navigation bars; light icons on the Night leather,
/// dark icons on the Day leather.
SystemUiOverlayStyle edgeToEdgeStyle({required bool day}) => SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: day ? Brightness.dark : Brightness.light,
  statusBarBrightness: day ? Brightness.light : Brightness.dark,
  systemNavigationBarColor: Colors.transparent,
  systemNavigationBarDividerColor: Colors.transparent,
  systemNavigationBarIconBrightness: day ? Brightness.dark : Brightness.light,
  systemNavigationBarContrastEnforced: false,
);

/// The Night style (the default look).
final kEdgeToEdgeStyle = edgeToEdgeStyle(day: false);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Draw edge to edge (as in the approved design): the leather background runs
  // under transparent status and navigation bars; screens pad themselves with
  // SafeArea / Scaffold insets.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  // The saved look (theme, Day/Night, design, font) is read before the first
  // frame, so a Day-mode user never sees the Night leather flash first.
  var appearance = Appearance.defaults;
  try {
    appearance = Appearance.decode(await SecureTokenStorage().read(appearanceStorageKey));
  } catch (_) {
    // Storage unavailable: start with the approved design.
  }
  appearance.apply();
  SystemChrome.setSystemUIOverlayStyle(edgeToEdgeStyle(day: appearance.isDay));
  runApp(ProviderScope(overrides: [initialAppearanceProvider.overrideWithValue(appearance)], child: const ChawliSmartFarmsApp()));
}

class ChawliSmartFarmsApp extends ConsumerWidget {
  const ChawliSmartFarmsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeProvider);
    final fontScale = ref.watch(fontScaleProvider);
    final appearance = ref.watch(appearanceProvider);
    activeLanguageCode = locale.languageCode == 'ur' ? 'ur' : 'en';
    final overlay = edgeToEdgeStyle(day: appearance.isDay);
    final theme = ChawliTheme.build();

    return MaterialApp.router(
      title: 'Chawli Smart Farms',
      debugShowCheckedModeBanner: false,
      // The Chawli 3D leather + gold design in the chosen leather theme and
      // Day/Night mode (Settings).
      theme: theme,
      darkTheme: theme,
      themeMode: appearance.isDay ? ThemeMode.light : ThemeMode.dark,
      routerConfig: router,
      // Re-applied every frame, so no screen can bring back opaque system bars.
      builder: (context, child) => AppearanceScope(
        appearance: appearance,
        child: AnnotatedRegion<SystemUiOverlayStyle>(value: overlay, child: applyFontScale(context, child, fontScale)),
      ),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/l10n/active_locale.dart';
import 'core/l10n/generated/app_localizations.dart';
import 'core/l10n/locale_controller.dart';
import 'core/router/app_router.dart';
import 'core/theme/chawli_theme.dart';
import 'core/theme/font_scale_controller.dart';

/// Transparent status and navigation bars with light icons.
const kEdgeToEdgeStyle = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: Colors.transparent,
  systemNavigationBarDividerColor: Colors.transparent,
  systemNavigationBarIconBrightness: Brightness.light,
  systemNavigationBarContrastEnforced: false,
);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Draw edge to edge (as in the approved design): the leather background runs
  // under transparent status and navigation bars; screens pad themselves with
  // SafeArea / Scaffold insets.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(kEdgeToEdgeStyle);
  runApp(const ProviderScope(child: ChawliSmartFarmsApp()));
}

class ChawliSmartFarmsApp extends ConsumerWidget {
  const ChawliSmartFarmsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeProvider);
    final fontScale = ref.watch(fontScaleProvider);
    // Same resolution Flutter itself applies: an explicit choice, else the device language if supported.
    final device = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    activeLanguageCode = (locale?.languageCode ?? device) == 'ur' ? 'ur' : 'en';

    return MaterialApp.router(
      title: 'Chawli Smart Farms',
      debugShowCheckedModeBanner: false,
      // The Chawli dark green-black + gold design is the only look of the app.
      theme: ChawliTheme.dark(),
      darkTheme: ChawliTheme.dark(),
      themeMode: ThemeMode.dark,
      routerConfig: router,
      // Re-applied every frame, so no screen can bring back opaque system bars.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(value: kEdgeToEdgeStyle, child: applyFontScale(context, child, fontScale)),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
    );
  }
}

import 'package:flutter/material.dart';
import 'app_brand_colors.dart';
import 'app_theme.dart';
import 'chawli_surfaces.dart';

/// Colour tokens of the "Chawli" dark green-black + gold design (dashboard.html).
class ChawliColors {
  ChawliColors._();

  static const Color bg = Color(0xFF0A1A12);
  // Card surface colours measured from the reference image.
  static const Color cardHi = Color(0xFF2B2F2A);
  static const Color cardMid = Color(0xFF1F2522);
  static const Color cardLo = Color(0xFF151B18);
  static const Color gold = Color(0xFFD9B45B);
  static const Color goldHi = Color(0xFFF3D585);
  static const Color goldLo = Color(0xFFB08A2E);
  static const Color goldBorderOnGold = Color(0xFFF7DE96);
  static const Color cream = Color(0xFFEFDDA8);
  static const Color text = Color(0xFFF2E9D0);
  static const Color muted = Color(0xFFC9BC95);
  static const Color onGold = Color(0xFF1A1405);

  // Status colours, tuned to stay readable (>= 4.5:1) on the dark leather
  // surfaces. Use only for status (paid, overdue, failed...), never as an
  // accent.
  static const Color ok = Color(0xFF7FD18B);
  static const Color warn = Color(0xFFF2B84B);
  static const Color fail = Color(0xFFFF8A80);

  /// Field fill: darker than the leather.
  static const Color field = Color(0xFF09120D);
}

/// The one app-wide theme: the existing "Luxury Black & Gold" dark theme
/// (keeps every component style and the [AppBrandColors] extension the rest of
/// the app relies on) re-coloured to the Chawli palette, with Poppins.
class ChawliTheme {
  ChawliTheme._();

  static const String fontFamily = 'Poppins';

  static ThemeData dark() {
    final base = AppThemeVariant.luxuryBlackGold.dark(accent: ChawliColors.gold);
    final scheme = base.colorScheme.copyWith(
      brightness: Brightness.dark,
      primary: ChawliColors.gold,
      onPrimary: ChawliColors.onGold,
      secondary: ChawliColors.goldHi,
      onSecondary: ChawliColors.onGold,
      surface: ChawliColors.cardMid,
      onSurface: ChawliColors.text,
      onSurfaceVariant: ChawliColors.muted,
      outline: ChawliColors.gold,
      outlineVariant: ChawliColors.gold.withValues(alpha: 0.35),
      // Container tones: dark green-black surfaces and a deep gold-brown,
      // so widgets that use the Material 3 container roles (tonal buttons,
      // badges, calculator keys, panels) stay inside the Chawli palette.
      surfaceContainerLowest: const Color(0xFF0B130F),
      surfaceContainerLow: ChawliColors.cardLo,
      surfaceContainer: ChawliColors.cardMid,
      surfaceContainerHigh: const Color(0xFF242A26),
      surfaceContainerHighest: ChawliColors.cardHi,
      primaryContainer: const Color(0xFF4A3A14),
      onPrimaryContainer: ChawliColors.goldHi,
      secondaryContainer: const Color(0xFF2C3127),
      onSecondaryContainer: ChawliColors.cream,
      tertiary: ChawliColors.goldHi,
      onTertiary: ChawliColors.onGold,
      tertiaryContainer: const Color(0xFF3A3220),
      onTertiaryContainer: ChawliColors.goldHi,
      error: const Color(0xFFFF8A80),
      errorContainer: const Color(0xFF4A1C1A),
      onErrorContainer: const Color(0xFFFFDAD6),
    );
    // Income / expense must be told apart in charts and totals: green and
    // coral status tones, gold for profit (the luxury base paints all gold).
    final brand = base.extension<AppBrandColors>()?.copyWith(income: ChawliColors.ok, expense: ChawliColors.fail, profit: ChawliColors.goldHi, balance: ChawliColors.goldHi);
    return base.copyWith(
      extensions: [...base.extensions.values.where((e) => e is! AppBrandColors), ?brand],
      colorScheme: scheme,
      scaffoldBackgroundColor: ChawliColors.bg,
      canvasColor: ChawliColors.cardMid,
      cardColor: ChawliColors.cardMid,
      dividerColor: ChawliColors.gold.withValues(alpha: 0.25),
      // Page titles in gold as on the dashboard. TextTheme.apply gives
      // headlineSmall the body colour, so it is set explicitly.
      textTheme: _withGoldHeadings(base.textTheme.apply(fontFamily: fontFamily, bodyColor: ChawliColors.text, displayColor: ChawliColors.gold)),
      primaryTextTheme: base.primaryTextTheme.apply(fontFamily: fontFamily),
      // Every screen sits on the leather texture drawn by the shell
      // (ChawliBackground), so bars and page backgrounds stay transparent.
      appBarTheme: base.appBarTheme.copyWith(backgroundColor: Colors.transparent, foregroundColor: ChawliColors.text, iconTheme: const IconThemeData(color: ChawliColors.goldHi)),
      iconTheme: const IconThemeData(color: ChawliColors.goldHi),
      dividerTheme: DividerThemeData(color: ChawliColors.gold.withValues(alpha: 0.25), thickness: 1, space: 1),
      // Cards: dark green-black fill, thin metallic gold border, deep raised
      // shadow (the dashboard's Chawli3D surface, as far as ThemeData allows).
      cardTheme: CardThemeData(
        color: ChawliColors.cardMid,
        elevation: 8,
        shadowColor: Colors.black.withValues(alpha: 0.85),
        surfaceTintColor: Colors.transparent,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: const ChawliBevelBorder(borderRadius: BorderRadius.all(Radius.circular(_radius))),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _field,
        labelStyle: const TextStyle(color: ChawliColors.muted),
        floatingLabelStyle: const TextStyle(color: ChawliColors.gold),
        hintStyle: TextStyle(color: ChawliColors.muted.withValues(alpha: 0.8)),
        prefixIconColor: ChawliColors.goldHi,
        suffixIconColor: ChawliColors.muted,
        border: _outline(ChawliColors.gold.withValues(alpha: 0.6), 1.2),
        enabledBorder: _outline(ChawliColors.gold.withValues(alpha: 0.6), 1.2),
        focusedBorder: _outline(ChawliColors.goldHi, 2),
        errorBorder: _outline(scheme.error, 1.2),
        focusedErrorBorder: _outline(scheme.error, 2),
        disabledBorder: _outline(ChawliColors.gold.withValues(alpha: 0.25), 1),
      ),
      filledButtonTheme: FilledButtonThemeData(style: _goldButton()),
      elevatedButtonTheme: ElevatedButtonThemeData(style: _goldButton()),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ChawliColors.goldHi,
          backgroundColor: ChawliColors.cardLo,
          disabledForegroundColor: ChawliColors.muted.withValues(alpha: 0.6),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: const ChawliBevelBorder(borderRadius: BorderRadius.all(Radius.circular(_radius)), width: 1.2),
          side: BorderSide.none,
          textStyle: const TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w600, fontSize: 14),
          elevation: 5,
          shadowColor: Colors.black,
        ).copyWith(backgroundBuilder: ChawliButtonBackgrounds.leather),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: ChawliColors.goldHi, textStyle: const TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w600, fontSize: 14)),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? ChawliColors.gold : ChawliColors.cardLo.withValues(alpha: 0.9)),
          foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? ChawliColors.onGold : ChawliColors.cream),
          iconColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? ChawliColors.onGold : ChawliColors.goldHi),
          side: WidgetStatePropertyAll(BorderSide(color: ChawliColors.gold.withValues(alpha: 0.8), width: 1.2)),
          overlayColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.pressed) ? Colors.black.withValues(alpha: 0.25) : null),
          textStyle: const WidgetStatePropertyAll(TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700)),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: ChawliColors.cardLo,
        selectedColor: ChawliColors.gold,
        checkmarkColor: ChawliColors.onGold,
        labelStyle: const TextStyle(color: ChawliColors.cream, fontWeight: FontWeight.w600, fontSize: 12.5),
        secondaryLabelStyle: const TextStyle(color: ChawliColors.onGold, fontWeight: FontWeight.w700, fontSize: 12.5),
        side: BorderSide(color: ChawliColors.gold.withValues(alpha: 0.7)),
        shape: const ChawliBevelBorder(borderRadius: BorderRadius.all(Radius.circular(10)), width: 1),
        elevation: 2,
        pressElevation: 0,
        shadowColor: Colors.black,
        selectedShadowColor: Colors.black,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: ChawliColors.goldHi,
        unselectedLabelColor: ChawliColors.muted,
        indicatorColor: ChawliColors.gold,
        dividerColor: ChawliColors.gold.withValues(alpha: 0.3),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: ChawliColors.gold,
        foregroundColor: ChawliColors.onGold,
        elevation: 8,
        highlightElevation: 2,
        shape: ChawliBevelBorder(borderRadius: BorderRadius.all(Radius.circular(16)), onGold: true),
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: ChawliColors.goldHi,
        textColor: ChawliColors.text,
        titleTextStyle: TextStyle(fontFamily: fontFamily, color: ChawliColors.text, fontSize: 15, fontWeight: FontWeight.w600),
        subtitleTextStyle: TextStyle(fontFamily: fontFamily, color: ChawliColors.muted, fontSize: 13),
        leadingAndTrailingTextStyle: TextStyle(fontFamily: fontFamily, color: ChawliColors.cream, fontSize: 13, fontWeight: FontWeight.w600),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: ChawliColors.cardMid,
        surfaceTintColor: Colors.transparent,
        elevation: 16,
        shadowColor: Colors.black,
        titleTextStyle: const TextStyle(fontFamily: fontFamily, color: ChawliColors.goldHi, fontSize: 19, fontWeight: FontWeight.w700),
        contentTextStyle: const TextStyle(fontFamily: fontFamily, color: ChawliColors.text, fontSize: 14.5, height: 1.45),
        iconColor: ChawliColors.goldHi,
        shape: const ChawliBevelBorder(borderRadius: BorderRadius.all(Radius.circular(16)), width: 1.4),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: ChawliColors.cardMid,
        surfaceTintColor: Colors.transparent,
        elevation: 16,
        shadowColor: Colors.black,
        dragHandleColor: ChawliColors.gold,
        shape: const ChawliBevelBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16)), width: 1.4),
      ),
      popupMenuTheme: base.popupMenuTheme.copyWith(
        color: ChawliColors.cardMid,
        elevation: 10,
        shadowColor: Colors.black,
        textStyle: const TextStyle(fontFamily: fontFamily, color: ChawliColors.text, fontSize: 14),
        shape: const ChawliBevelBorder(borderRadius: BorderRadius.all(Radius.circular(_radius)), width: 1),
      ),
      menuTheme: const MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(ChawliColors.cardMid),
          surfaceTintColor: WidgetStatePropertyAll(Colors.transparent),
          shadowColor: WidgetStatePropertyAll(Colors.black),
          elevation: WidgetStatePropertyAll(10),
          shape: WidgetStatePropertyAll(ChawliBevelBorder(borderRadius: BorderRadius.all(Radius.circular(_radius)), width: 1)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ChawliColors.cardMid,
        contentTextStyle: const TextStyle(color: ChawliColors.text),
        actionTextColor: ChawliColors.goldHi,
        elevation: 10,
        shape: const ChawliBevelBorder(borderRadius: BorderRadius.all(Radius.circular(_radius)), width: 1),
        behavior: SnackBarBehavior.floating,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: ChawliColors.gold, linearTrackColor: ChawliColors.cardLo, circularTrackColor: Colors.transparent),
      badgeTheme: const BadgeThemeData(backgroundColor: Color(0xFFE5533D), textColor: Colors.white),
      tooltipTheme: TooltipThemeData(
        decoration: ShapeDecoration(color: ChawliColors.cardLo, shape: const ChawliBevelBorder(borderRadius: BorderRadius.all(Radius.circular(8)), width: 1, sheen: false)),
        textStyle: const TextStyle(fontFamily: fontFamily, color: ChawliColors.text, fontSize: 12.5),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? ChawliColors.gold : Colors.transparent),
        checkColor: const WidgetStatePropertyAll(ChawliColors.onGold),
        side: const BorderSide(color: ChawliColors.gold, width: 1.5),
      ),
      radioTheme: RadioThemeData(fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? ChawliColors.gold : ChawliColors.muted)),
      expansionTileTheme: const ExpansionTileThemeData(
        iconColor: ChawliColors.goldHi,
        collapsedIconColor: ChawliColors.gold,
        textColor: ChawliColors.goldHi,
        collapsedTextColor: ChawliColors.text,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? ChawliColors.onGold : ChawliColors.muted),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? ChawliColors.gold : ChawliColors.cardLo),
      ),
    );
  }

  /// Text roles: headings and titles in metallic gold, body in warm white,
  /// secondary text (bodySmall, labels) in the muted cream that still clears
  /// 4.5:1 on the leather surfaces.
  static TextTheme _withGoldHeadings(TextTheme t) => t.copyWith(
    headlineLarge: t.headlineLarge?.copyWith(color: ChawliColors.goldHi),
    headlineSmall: t.headlineSmall?.copyWith(color: ChawliColors.goldHi),
    headlineMedium: t.headlineMedium?.copyWith(color: ChawliColors.goldHi),
    titleLarge: t.titleLarge?.copyWith(color: ChawliColors.goldHi),
    titleMedium: t.titleMedium?.copyWith(color: ChawliColors.cream),
    titleSmall: t.titleSmall?.copyWith(color: ChawliColors.cream),
    bodySmall: t.bodySmall?.copyWith(color: ChawliColors.muted),
    labelSmall: t.labelSmall?.copyWith(color: ChawliColors.muted),
  );

  /// One corner radius for cards, fields and buttons (dashboard cards).
  static const double _radius = 12;

  static const Color _field = ChawliColors.field;

  static OutlineInputBorder _outline(Color color, double width) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(_radius), borderSide: BorderSide(color: color, width: width));

  /// Primary action: solid gold with a light gold rim and a deep shadow,
  /// the closest ThemeData equivalent of the dashboard's raised gold pill.
  static ButtonStyle _goldButton() => FilledButton.styleFrom(
    backgroundColor: ChawliColors.gold,
    foregroundColor: ChawliColors.onGold,
    disabledBackgroundColor: ChawliColors.gold.withValues(alpha: 0.35),
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
    disabledForegroundColor: ChawliColors.onGold.withValues(alpha: 0.55),
    shape: const ChawliBevelBorder(borderRadius: BorderRadius.all(Radius.circular(_radius)), width: 1.2, onGold: true),
    textStyle: const TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700, fontSize: 14),
    elevation: 6,
    shadowColor: Colors.black,
  ).copyWith(
    backgroundBuilder: ChawliButtonBackgrounds.gold,
    elevation: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.disabled) ? 0 : s.contains(WidgetState.pressed) ? 1 : 6),
  );
}

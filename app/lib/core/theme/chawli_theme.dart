import 'package:flutter/material.dart';
import 'app_brand_colors.dart';
import 'app_theme.dart';
import 'chawli_palette.dart';
import 'chawli_surfaces.dart';

export 'chawli_palette.dart';

/// Colour tokens of the Chawli 3D leather + gold design. Every getter reads
/// the active [ChawliPalette] (leather theme x Day/Night, chosen in
/// Settings), so screens never hold colour literals and a palette change
/// recolours the whole app.
class ChawliColors {
  ChawliColors._();

  static ChawliPalette _p = ChawliPalette.of(ChawliThemeVariant.emerald, ChawliDayNight.night);

  /// The palette every token below reads from.
  static ChawliPalette get palette => _p;

  /// Switches the app to [palette]; call through the appearance controller,
  /// which also rebuilds the widget tree.
  static void use(ChawliPalette palette) => _p = palette;

  static Color get bg => _p.bg;
  static Color get cardHi => _p.cardHi;
  static Color get cardMid => _p.cardMid;
  static Color get cardLo => _p.cardLo;
  static Color get gold => _p.gold;
  static Color get goldHi => _p.goldHi;
  static Color get goldLo => _p.goldLo;
  static Color get goldBorderOnGold => _p.goldBorderOnGold;
  static Color get goldFill => _p.goldFill;
  static Color get cream => _p.cream;
  static Color get text => _p.text;
  static Color get muted => _p.muted;
  static Color get onGold => _p.onGold;

  // Status colours, readable (>= 4.5:1) on the leather of the active
  // palette. Use only for status (paid, overdue, failed...), never as an
  // accent.
  static Color get ok => _p.ok;
  static Color get warn => _p.warn;
  static Color get fail => _p.fail;

  /// Field fill: a step away from the card leather.
  static Color get field => _p.field;

  /// A drop shadow at [alpha] (night strength), scaled for Day and the
  /// chosen design depth.
  static Color shadow(double alpha) => _p.shadowAt(alpha * ChawliDesign.shadowFactor);
}

/// Surface design chosen in Settings: how strong the 3D relief is and
/// whether the leather photo texture is shown.
class ChawliDesign {
  ChawliDesign._();

  static ChawliDepth depth = ChawliDepth.relief;
  static bool texture = true;

  /// Multiplier for drop shadows (relief 1, soft 0.5, flat 0).
  static double get shadowFactor => switch (depth) {
    ChawliDepth.relief => 1,
    ChawliDepth.soft => 0.5,
    ChawliDepth.flat => 0,
  };

  /// Multiplier for glossy highlights and the top catch-light.
  static double get glossFactor => switch (depth) {
    ChawliDepth.relief => 1,
    ChawliDepth.soft => 0.45,
    ChawliDepth.flat => 0,
  } * ChawliColors.palette.gloss;

  /// Multiplier for highlights on gold fills (depth only; gold stays bright
  /// in Day).
  static double get depthGloss => switch (depth) {
    ChawliDepth.relief => 1,
    ChawliDepth.soft => 0.45,
    ChawliDepth.flat => 0,
  };

  /// Elevation for themed surfaces at [relief] strength.
  static double elevation(double relief) => switch (depth) {
    ChawliDepth.relief => relief,
    ChawliDepth.soft => (relief / 2).roundToDouble(),
    ChawliDepth.flat => 0,
  };
}

/// The one app-wide theme: the existing "Luxury Black & Gold" dark theme
/// (keeps every component style and the [AppBrandColors] extension the rest of
/// the app relies on) re-coloured to the Chawli palette, with Poppins.
class ChawliTheme {
  ChawliTheme._();

  /// Interface typeface (Settings -> Fonts); set by the appearance controller.
  static String fontFamily = 'Poppins';

  /// Kept for callers that predate Day mode: the theme of the active palette.
  static ThemeData dark() => build();

  /// The theme of the active [ChawliColors.palette] (Day or Night leather)
  /// and [ChawliDesign] depth.
  static ThemeData build() {
    final p = ChawliColors.palette;
    final base = p.isDay ? AppThemeVariant.luxuryBlackGold.light(accent: p.gold) : AppThemeVariant.luxuryBlackGold.dark(accent: p.gold);
    final scheme = base.colorScheme.copyWith(
      brightness: p.brightness,
      primary: ChawliColors.gold,
      onPrimary: p.onPrimary,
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
      surfaceContainerLowest: p.containerLowest,
      surfaceContainerLow: ChawliColors.cardLo,
      surfaceContainer: ChawliColors.cardMid,
      surfaceContainerHigh: p.containerHigh,
      surfaceContainerHighest: ChawliColors.cardHi,
      primaryContainer: p.primaryContainer,
      onPrimaryContainer: ChawliColors.goldHi,
      secondaryContainer: p.secondaryContainer,
      onSecondaryContainer: ChawliColors.cream,
      tertiary: ChawliColors.goldHi,
      onTertiary: ChawliColors.onGold,
      tertiaryContainer: p.tertiaryContainer,
      onTertiaryContainer: ChawliColors.goldHi,
      error: ChawliColors.fail,
      errorContainer: p.errorContainer,
      onErrorContainer: p.onErrorContainer,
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
      appBarTheme: base.appBarTheme.copyWith(backgroundColor: Colors.transparent, foregroundColor: ChawliColors.text, iconTheme: IconThemeData(color: ChawliColors.goldHi)),
      iconTheme: IconThemeData(color: ChawliColors.goldHi),
      dividerTheme: DividerThemeData(color: ChawliColors.gold.withValues(alpha: 0.25), thickness: 1, space: 1),
      // Cards: dark green-black fill, thin metallic gold border, deep raised
      // shadow (the dashboard's Chawli3D surface, as far as ThemeData allows).
      cardTheme: CardThemeData(
        color: ChawliColors.cardMid,
        elevation: ChawliDesign.elevation(8),
        shadowColor: ChawliColors.shadow(0.85),
        surfaceTintColor: Colors.transparent,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: const ChawliBevelBorder(borderRadius: BorderRadius.all(Radius.circular(_radius)), surface: true),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _field,
        labelStyle: TextStyle(color: ChawliColors.muted),
        floatingLabelStyle: TextStyle(color: ChawliColors.gold),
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
          textStyle: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w600, fontSize: 14),
          elevation: ChawliDesign.elevation(5),
          shadowColor: ChawliColors.shadow(1),
        ).copyWith(backgroundBuilder: ChawliButtonBackgrounds.leather),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: ChawliColors.goldHi, textStyle: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w600, fontSize: 14)),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? ChawliColors.goldFill : ChawliColors.cardLo.withValues(alpha: 0.9)),
          backgroundBuilder: ChawliButtonBackgrounds.segment,
          foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? ChawliColors.onGold : ChawliColors.cream),
          iconColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? ChawliColors.onGold : ChawliColors.goldHi),
          side: WidgetStatePropertyAll(BorderSide(color: ChawliColors.gold.withValues(alpha: 0.8), width: 1.2)),
          overlayColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.pressed) ? Colors.black.withValues(alpha: 0.25) : null),
          textStyle: WidgetStatePropertyAll(TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700)),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: ChawliColors.cardLo,
        selectedColor: ChawliColors.goldFill,
        checkmarkColor: ChawliColors.onGold,
        labelStyle: TextStyle(color: ChawliColors.cream, fontWeight: FontWeight.w600, fontSize: 12.5),
        secondaryLabelStyle: TextStyle(color: ChawliColors.onGold, fontWeight: FontWeight.w700, fontSize: 12.5),
        side: BorderSide(color: ChawliColors.gold.withValues(alpha: 0.7)),
        shape: const ChawliBevelBorder(borderRadius: BorderRadius.all(Radius.circular(10)), width: 1),
        elevation: ChawliDesign.elevation(2),
        pressElevation: 0,
        shadowColor: ChawliColors.shadow(1),
        selectedShadowColor: ChawliColors.shadow(1),
      ),
      // Tabs: the selected tab sits on a raised gold pill with dark text;
      // other tabs are cream on the leather.
      tabBarTheme: TabBarThemeData(
        indicator: const ChawliTabIndicator(),
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: ChawliColors.onGold,
        unselectedLabelColor: ChawliColors.cream,
        labelStyle: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700, fontSize: 14),
        unselectedLabelStyle: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w600, fontSize: 14),
        labelPadding: const EdgeInsets.symmetric(horizontal: 12),
        splashBorderRadius: BorderRadius.circular(10),
        dividerColor: ChawliColors.gold.withValues(alpha: 0.3),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: ChawliColors.goldFill,
        foregroundColor: ChawliColors.onGold,
        elevation: ChawliDesign.elevation(8),
        highlightElevation: ChawliDesign.elevation(2),
        shape: ChawliBevelBorder(borderRadius: BorderRadius.all(Radius.circular(16)), onGold: true),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: ChawliColors.goldHi,
        textColor: ChawliColors.text,
        titleTextStyle: TextStyle(fontFamily: fontFamily, color: ChawliColors.text, fontSize: 15, fontWeight: FontWeight.w600),
        subtitleTextStyle: TextStyle(fontFamily: fontFamily, color: ChawliColors.muted, fontSize: 13),
        leadingAndTrailingTextStyle: TextStyle(fontFamily: fontFamily, color: ChawliColors.cream, fontSize: 13, fontWeight: FontWeight.w600),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: ChawliColors.cardMid,
        surfaceTintColor: Colors.transparent,
        elevation: ChawliDesign.elevation(16),
        shadowColor: ChawliColors.shadow(1),
        titleTextStyle: TextStyle(fontFamily: fontFamily, color: ChawliColors.goldHi, fontSize: 19, fontWeight: FontWeight.w700),
        contentTextStyle: TextStyle(fontFamily: fontFamily, color: ChawliColors.text, fontSize: 14.5, height: 1.45),
        iconColor: ChawliColors.goldHi,
        shape: const ChawliBevelBorder(borderRadius: BorderRadius.all(Radius.circular(16)), width: 1.4, surface: true),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: ChawliColors.cardMid,
        surfaceTintColor: Colors.transparent,
        elevation: ChawliDesign.elevation(16),
        shadowColor: ChawliColors.shadow(1),
        dragHandleColor: ChawliColors.gold,
        shape: const ChawliBevelBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16)), width: 1.4, surface: true),
      ),
      popupMenuTheme: base.popupMenuTheme.copyWith(
        color: ChawliColors.cardMid,
        elevation: ChawliDesign.elevation(10),
        shadowColor: ChawliColors.shadow(1),
        textStyle: TextStyle(fontFamily: fontFamily, color: ChawliColors.text, fontSize: 14),
        shape: const ChawliBevelBorder(borderRadius: BorderRadius.all(Radius.circular(_radius)), width: 1, surface: true),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(ChawliColors.cardMid),
          surfaceTintColor: WidgetStatePropertyAll(Colors.transparent),
          shadowColor: WidgetStatePropertyAll(ChawliColors.shadow(1)),
          elevation: WidgetStatePropertyAll(ChawliDesign.elevation(10)),
          shape: WidgetStatePropertyAll(ChawliBevelBorder(borderRadius: BorderRadius.all(Radius.circular(_radius)), width: 1)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ChawliColors.cardMid,
        contentTextStyle: TextStyle(color: ChawliColors.text),
        actionTextColor: ChawliColors.goldHi,
        elevation: ChawliDesign.elevation(10),
        shape: const ChawliBevelBorder(borderRadius: BorderRadius.all(Radius.circular(_radius)), width: 1),
        behavior: SnackBarBehavior.floating,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: ChawliColors.gold, linearTrackColor: ChawliColors.cardLo, circularTrackColor: Colors.transparent),
      badgeTheme: const BadgeThemeData(backgroundColor: Color(0xFFE5533D), textColor: Colors.white),
      tooltipTheme: TooltipThemeData(
        decoration: ShapeDecoration(color: ChawliColors.cardLo, shape: const ChawliBevelBorder(borderRadius: BorderRadius.all(Radius.circular(8)), width: 1, sheen: false)),
        textStyle: TextStyle(fontFamily: fontFamily, color: ChawliColors.text, fontSize: 12.5),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? ChawliColors.goldFill : Colors.transparent),
        checkColor: WidgetStatePropertyAll(ChawliColors.onGold),
        side: BorderSide(color: ChawliColors.gold, width: 1.5),
      ),
      radioTheme: RadioThemeData(fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? ChawliColors.gold : ChawliColors.muted)),
      expansionTileTheme: ExpansionTileThemeData(
        iconColor: ChawliColors.goldHi,
        collapsedIconColor: ChawliColors.gold,
        textColor: ChawliColors.goldHi,
        collapsedTextColor: ChawliColors.text,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? ChawliColors.onGold : ChawliColors.muted),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? ChawliColors.goldFill : ChawliColors.cardLo),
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
    // Small group labels above a set of fields ('Items', 'Send to').
    titleSmall: t.titleSmall?.copyWith(color: ChawliColors.goldHi, fontWeight: FontWeight.w600),
    bodySmall: t.bodySmall?.copyWith(color: ChawliColors.muted),
    labelSmall: t.labelSmall?.copyWith(color: ChawliColors.muted),
  );

  /// One corner radius for cards, fields and buttons (dashboard cards).
  static const double _radius = 12;

  static Color get _field => ChawliColors.field;

  static OutlineInputBorder _outline(Color color, double width) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(_radius), borderSide: BorderSide(color: color, width: width));

  /// Primary action: solid gold with a light gold rim and a deep shadow,
  /// the closest ThemeData equivalent of the dashboard's raised gold pill.
  static ButtonStyle _goldButton() => FilledButton.styleFrom(
    backgroundColor: ChawliColors.goldFill,
    foregroundColor: ChawliColors.onGold,
    disabledBackgroundColor: ChawliColors.goldFill.withValues(alpha: 0.35),
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
    disabledForegroundColor: ChawliColors.onGold.withValues(alpha: 0.55),
    shape: const ChawliBevelBorder(borderRadius: BorderRadius.all(Radius.circular(_radius)), width: 1.2, onGold: true),
    textStyle: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700, fontSize: 14),
    elevation: ChawliDesign.elevation(6),
    shadowColor: ChawliColors.shadow(1),
  ).copyWith(
    backgroundBuilder: ChawliButtonBackgrounds.gold,
    elevation: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.disabled) ? 0 : s.contains(WidgetState.pressed) ? ChawliDesign.elevation(1) : ChawliDesign.elevation(6)),
  );
}

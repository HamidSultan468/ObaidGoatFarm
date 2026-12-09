import 'package:flutter/material.dart';
import 'app_brand_colors.dart';
import 'app_colors.dart';
import 'app_colors_luxury.dart';
import 'app_colors_professional.dart';

/// The selectable visual themes. "Modern Blue" is the original design (navy
/// sidebar, blue accents); "Professional" is a second, more formal
/// enterprise-financial look (charcoal sidebar, emerald/gold accents);
/// "Luxury Black & Gold" is a third, restrained black-and-gold look (serif
/// display headings, outlined gold KPI cards, a confidentiality footer) —
/// Settings lets the user pick any of them, Modern Blue stays the default so
/// nothing changes for anyone who doesn't choose.
enum AppThemeVariant {
  modernBlue('Modern Blue'),
  professional('Professional'),
  luxuryBlackGold('Luxury Black & Gold');

  const AppThemeVariant(this.label);
  final String label;

  ThemeData light({Color? accent}) => switch (this) {
    AppThemeVariant.modernBlue => AppTheme._build(
      accent: accent,
      brightness: Brightness.light,
      seed: AppColors.primaryBlue,
      surface: AppColors.surfaceLight,
      card: AppColors.cardLight,
      border: AppColors.borderLight,
      textPrimary: AppColors.textPrimaryLight,
      textSecondary: AppColors.textSecondaryLight,
      cardRadius: 16,
      inputRadius: 10,
      primaryOverride: AppColors.actionBlue,
      brand: const AppBrandColors(
        sidebar: AppColors.sidebarNavy,
        sidebarEnd: AppColors.sidebarNavyEnd,
        sidebarActive: AppColors.sidebarNavyActive,
        income: AppColors.incomeGreen,
        expense: AppColors.expenseRed,
        profit: AppColors.profitBlue,
        balance: AppColors.balancePurple,
      ),
    ),
    AppThemeVariant.professional => AppTheme._build(
      accent: accent,
      brightness: Brightness.light,
      seed: AppColorsProfessional.primaryEmerald,
      surface: AppColorsProfessional.surfaceLight,
      card: AppColorsProfessional.cardLight,
      border: AppColorsProfessional.borderLight,
      textPrimary: AppColorsProfessional.textPrimaryLight,
      textSecondary: AppColorsProfessional.textSecondaryLight,
      cardRadius: 14,
      inputRadius: 6,
      headlineWeight: FontWeight.w800,
      brand: const AppBrandColors(
        sidebar: AppColorsProfessional.sidebarCharcoal,
        sidebarActive: AppColorsProfessional.sidebarCharcoalActive,
        income: AppColorsProfessional.incomeGreen,
        expense: AppColorsProfessional.expenseRed,
        profit: AppColorsProfessional.profitGold,
        balance: AppColorsProfessional.balanceSlate,
      ),
    ),
    AppThemeVariant.luxuryBlackGold => AppTheme._build(
      accent: accent,
      brightness: Brightness.light,
      seed: AppColorsLuxury.gold,
      surface: AppColorsLuxury.surfaceLight,
      card: AppColorsLuxury.cardLight,
      border: AppColorsLuxury.borderLight,
      textPrimary: AppColorsLuxury.textPrimaryLight,
      textSecondary: AppColorsLuxury.textSecondaryLight,
      cardRadius: 10,
      inputRadius: 8,
      headlineWeight: FontWeight.w700,
      displayFontFamily: 'PlayfairDisplay',
      brand: const AppBrandColors(
        sidebar: AppColorsLuxury.sidebarBlack,
        sidebarActive: AppColorsLuxury.sidebarBlackActive,
        income: AppColorsLuxury.gold,
        expense: AppColorsLuxury.gold,
        profit: AppColorsLuxury.gold,
        balance: AppColorsLuxury.gold,
        kpiSurface: AppColorsLuxury.cardLight,
        kpiBorder: AppColorsLuxury.borderLight,
        confidentialFooter: AppColorsLuxury.gold,
      ),
    ),
  };

  ThemeData dark({Color? accent}) => switch (this) {
    AppThemeVariant.modernBlue => AppTheme._build(
      accent: accent,
      brightness: Brightness.dark,
      seed: AppColors.primaryBlue,
      surface: AppColors.surfaceDark,
      card: AppColors.cardDark,
      border: AppColors.borderDark,
      textPrimary: AppColors.textPrimaryDark,
      textSecondary: AppColors.textSecondaryDark,
      cardRadius: 16,
      inputRadius: 10,
      primaryOverride: AppColors.actionBlueDark,
      brand: const AppBrandColors(
        sidebar: AppColors.sidebarNavy,
        sidebarEnd: AppColors.sidebarNavyEnd,
        sidebarActive: AppColors.sidebarNavyActive,
        income: AppColors.incomeGreen,
        expense: AppColors.expenseRed,
        profit: AppColors.profitBlue,
        balance: AppColors.balancePurple,
      ),
    ),
    AppThemeVariant.professional => AppTheme._build(
      accent: accent,
      brightness: Brightness.dark,
      seed: AppColorsProfessional.primaryEmerald,
      surface: AppColorsProfessional.surfaceDark,
      card: AppColorsProfessional.cardDark,
      border: AppColorsProfessional.borderDark,
      textPrimary: AppColorsProfessional.textPrimaryDark,
      textSecondary: AppColorsProfessional.textSecondaryDark,
      cardRadius: 14,
      inputRadius: 6,
      headlineWeight: FontWeight.w800,
      brand: const AppBrandColors(
        sidebar: AppColorsProfessional.sidebarCharcoal,
        sidebarActive: AppColorsProfessional.sidebarCharcoalActive,
        income: AppColorsProfessional.incomeGreen,
        expense: AppColorsProfessional.expenseRed,
        profit: AppColorsProfessional.profitGold,
        balance: AppColorsProfessional.balanceSlate,
      ),
    ),
    AppThemeVariant.luxuryBlackGold => AppTheme._build(
      accent: accent,
      brightness: Brightness.dark,
      seed: AppColorsLuxury.gold,
      surface: AppColorsLuxury.surfaceDark,
      card: AppColorsLuxury.cardDark,
      border: AppColorsLuxury.borderDark,
      textPrimary: AppColorsLuxury.textPrimaryDark,
      textSecondary: AppColorsLuxury.textSecondaryDark,
      cardRadius: 10,
      inputRadius: 8,
      headlineWeight: FontWeight.w700,
      displayFontFamily: 'PlayfairDisplay',
      brand: const AppBrandColors(
        sidebar: AppColorsLuxury.sidebarBlack,
        sidebarActive: AppColorsLuxury.sidebarBlackActive,
        income: AppColorsLuxury.gold,
        expense: AppColorsLuxury.gold,
        profit: AppColorsLuxury.gold,
        balance: AppColorsLuxury.gold,
        kpiSurface: AppColorsLuxury.cardDark,
        kpiBorder: AppColorsLuxury.borderDark,
        confidentialFooter: AppColorsLuxury.gold,
      ),
    ),
  };
}

class AppTheme {
  AppTheme._();

  /// Kept for any code that hasn't moved to [AppThemeVariant] yet — equivalent
  /// to `AppThemeVariant.modernBlue.light()`.
  static ThemeData light() => AppThemeVariant.modernBlue.light();

  /// Equivalent to `AppThemeVariant.modernBlue.dark()`.
  static ThemeData dark() => AppThemeVariant.modernBlue.dark();

  static ThemeData _build({
    required Brightness brightness,
    required Color seed,
    required Color surface,
    required Color card,
    required Color border,
    required Color textPrimary,
    required Color textSecondary,
    required double cardRadius,
    required double inputRadius,
    required AppBrandColors brand,
    FontWeight headlineWeight = FontWeight.w700,
    String? displayFontFamily,
    Color? primaryOverride,
    Color? accent,
  }) {
    primaryOverride = accent ?? primaryOverride;
    if (accent != null) brand = brand.copyWith(sidebarActive: accent);
    var colorScheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness, surface: surface);
    if (primaryOverride != null) {
      // Material 3 mutes a seed into a slate tone; an exact vivid brand blue
      // is passed through as `primary` (onPrimary recomputed for contrast).
      colorScheme = colorScheme.copyWith(
        primary: primaryOverride,
        onPrimary: ThemeData.estimateBrightnessForColor(primaryOverride) == Brightness.dark ? Colors.white : const Color(0xFF0B1326),
      );
    }
    // A card glow instead of a plain shadow where the theme sets one (currently
    // only Luxury Black & Gold's hairline gold border) — a soft radiance, not
    // a generic drop shadow.
    final cardGlow = brand.kpiBorder;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: surface,
      cardColor: card,
      dividerColor: border,
      textTheme: _textTheme(textPrimary, textSecondary, headlineWeight, displayFontFamily),
      appBarTheme: AppBarTheme(backgroundColor: card, foregroundColor: textPrimary, elevation: 0, surfaceTintColor: Colors.transparent),
      cardTheme: CardThemeData(
        color: card,
        elevation: cardGlow != null ? 10 : 3,
        shadowColor: cardGlow?.withValues(alpha: 0.4) ?? Colors.black.withValues(alpha: brightness == Brightness.dark ? 0.5 : 0.12),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: cardGlow != null ? BorderSide(color: cardGlow) : BorderSide.none,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(inputRadius), borderSide: BorderSide(color: border)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(cardRadius)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          elevation: 2,
          shadowColor: colorScheme.primary.withValues(alpha: 0.35),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(cardRadius)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          elevation: 2,
          shadowColor: colorScheme.primary.withValues(alpha: 0.35),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(cardRadius)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          side: BorderSide(color: colorScheme.primary.withValues(alpha: 0.4)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(cardRadius)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: colorScheme.primary,
        labelStyle: TextStyle(color: textPrimary, fontWeight: FontWeight.w600, fontSize: 12.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
      // Explicit, not left to Material 3's default (which reads the seed's
      // own surfaceContainer tone rather than this theme's custom `card`/
      // `textPrimary` tokens) — without this, dark mode renders dark text on
      // a too-light popup background, nearly unreadable.
      popupMenuTheme: PopupMenuThemeData(
        color: card,
        textStyle: TextStyle(color: textPrimary, fontSize: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: cardGlow != null ? BorderSide(color: cardGlow) : BorderSide.none,
        ),
      ),
      extensions: [brand],
    );
  }

  /// [displayFontFamily] (currently only Playfair Display, for Luxury Black
  /// & Gold) is applied to headings only — one display face over one body
  /// face, per the UI/UX checklist, so dense data/forms stay on the default
  /// sans face for readability.
  static TextTheme _textTheme(Color primary, Color secondary, FontWeight headlineWeight, String? displayFontFamily) {
    return TextTheme(
      headlineSmall: TextStyle(fontWeight: headlineWeight, color: primary, fontFamily: displayFontFamily),
      titleLarge: TextStyle(fontWeight: headlineWeight, color: primary, fontFamily: displayFontFamily),
      titleMedium: TextStyle(fontWeight: FontWeight.w600, color: primary, fontFamily: displayFontFamily),
      bodyLarge: TextStyle(color: primary),
      bodyMedium: TextStyle(color: secondary),
      labelLarge: TextStyle(fontWeight: FontWeight.w600, color: primary),
    );
  }
}

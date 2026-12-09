import 'package:flutter/material.dart';

/// Brand colors that differ between theme variants (sidebar, KPI/chart
/// semantic colors) — looked up via [AppBrandColors.of] so the sidebar,
/// dashboard KPI cards, and trend charts actually change when the user
/// switches theme in Settings, instead of staying hardcoded to one palette.
class AppBrandColors extends ThemeExtension<AppBrandColors> {
  const AppBrandColors({
    required this.sidebar,
    required this.sidebarActive,
    required this.income,
    required this.expense,
    required this.profit,
    required this.balance,
    this.kpiSurface,
    this.kpiBorder,
    this.confidentialFooter,
    this.sidebarEnd,
  });

  /// When set (currently only "Modern Blue"), the sidebar paints a vertical
  /// gradient from [sidebar] to this color and the active menu item glows.
  /// Null keeps the flat sidebar every other theme has always had.
  final Color? sidebarEnd;

  final Color sidebar;
  final Color sidebarActive;
  final Color income;
  final Color expense;
  final Color profit;
  final Color balance;

  /// When both are set (currently only "Luxury Black & Gold"), `KpiCard`
  /// draws a neutral card with a hairline border in this color instead of a
  /// bright per-metric fill — a restrained, single-accent look instead of a
  /// rainbow of tiles. Null (the default) keeps every other theme's existing
  /// filled-tile style exactly as it was.
  final Color? kpiSurface;
  final Color? kpiBorder;

  /// Non-null only for themes that want a persistent confidentiality
  /// footer strip (see `_LuxuryFooter` in app_shell.dart) — null everywhere
  /// else, so no other theme gains a footer it didn't have before.
  final Color? confidentialFooter;

  static AppBrandColors of(BuildContext context) => Theme.of(context).extension<AppBrandColors>()!;

  @override
  AppBrandColors copyWith({
    Color? sidebar,
    Color? sidebarActive,
    Color? income,
    Color? expense,
    Color? profit,
    Color? balance,
    Color? kpiSurface,
    Color? kpiBorder,
    Color? confidentialFooter,
    Color? sidebarEnd,
  }) {
    return AppBrandColors(
      sidebarEnd: sidebarEnd ?? this.sidebarEnd,
      sidebar: sidebar ?? this.sidebar,
      sidebarActive: sidebarActive ?? this.sidebarActive,
      income: income ?? this.income,
      expense: expense ?? this.expense,
      profit: profit ?? this.profit,
      balance: balance ?? this.balance,
      kpiSurface: kpiSurface ?? this.kpiSurface,
      kpiBorder: kpiBorder ?? this.kpiBorder,
      confidentialFooter: confidentialFooter ?? this.confidentialFooter,
    );
  }

  @override
  AppBrandColors lerp(ThemeExtension<AppBrandColors>? other, double t) {
    if (other is! AppBrandColors) return this;
    return AppBrandColors(
      sidebarEnd: Color.lerp(sidebarEnd, other.sidebarEnd, t),
      sidebar: Color.lerp(sidebar, other.sidebar, t)!,
      sidebarActive: Color.lerp(sidebarActive, other.sidebarActive, t)!,
      income: Color.lerp(income, other.income, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
      profit: Color.lerp(profit, other.profit, t)!,
      balance: Color.lerp(balance, other.balance, t)!,
      kpiSurface: Color.lerp(kpiSurface, other.kpiSurface, t),
      kpiBorder: Color.lerp(kpiBorder, other.kpiBorder, t),
      confidentialFooter: Color.lerp(confidentialFooter, other.confidentialFooter, t),
    );
  }
}

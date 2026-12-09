import 'package:flutter/material.dart';

/// Colors for the "Luxury Black & Gold" theme — pure black surfaces, a warm
/// gold accent, hairline gold borders on cards instead of bright per-metric
/// fills (see `KpiCard`'s `kpiSurface`/`kpiBorder` branch in
/// [AppBrandColors]) — a high-end, restrained look modeled on private-bank
/// and law-firm dashboards. Day mode swaps black for a warm cream, keeping
/// the same gold identity.
class AppColorsLuxury {
  AppColorsLuxury._();

  static const Color gold = Color(0xFFC9A227);
  static const Color goldBright = Color(0xFFE8C766);

  static const Color sidebarBlack = Color(0xFF0A0A0A);
  static const Color sidebarBlackActive = Color(0xFF1A1508);

  static const Color incomeGreen = Color(0xFF2E8B57);
  static const Color expenseRed = Color(0xFFB3261E);
  static const Color profitGold = gold;
  static const Color balanceGold = gold;

  // Night (default for this theme)
  static const Color surfaceDark = Color(0xFF0A0A0A);
  static const Color cardDark = Color(0xFF141210);
  static const Color borderDark = Color(0x33C9A227); // gold at ~20% alpha
  static const Color textPrimaryDark = Color(0xFFF5EFE0);
  static const Color textSecondaryDark = Color(0xFFA79A7A);

  // Day: warm cream + gold, not a generic light grey
  static const Color surfaceLight = Color(0xFFFBF6E9);
  static const Color cardLight = Color(0xFFFFFDF5);
  static const Color borderLight = Color(0x4DC9A227); // gold at ~30% alpha
  static const Color textPrimaryLight = Color(0xFF1C1708);
  static const Color textSecondaryLight = Color(0xFF6B5F3E);
}

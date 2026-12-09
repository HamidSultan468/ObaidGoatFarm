import 'package:flutter/material.dart';

/// Colors matching the approved dashboard reference design ("Modern Blue"
/// theme — navy sidebar, blue accents, semantic KPI card colors).
class AppColors {
  AppColors._();

  // Sidebar is a vertical gradient from [sidebarNavy] to [sidebarNavyEnd]; the
  // active item is the bright [sidebarNavyActive] blue with a soft glow.
  static const Color sidebarNavy = Color(0xFF0A1931);
  static const Color sidebarNavyEnd = Color(0xFF0F2A4D);
  static const Color sidebarNavyActive = Color(0xFF0066FF);
  static const Color primaryBlue = Color(0xFF2A78D6);
  // Vivid action blue (buttons, language pill, links) — Material 3 would
  // otherwise mute the seed into a slate blue.
  static const Color actionBlue = Color(0xFF0066FF);
  static const Color actionBlueDark = Color(0xFF5B9BFF);
  static const Color accentBlue = Color(0xFF3987E5);

  // Validated categorical palette (see the dataviz skill's palette.md) —
  // chosen for CVD-safe contrast and a cohesive, non-garish feel, rather
  // than ad-hoc saturated hex values.
  static const Color incomeGreen = Color(0xFF1BAF7A);
  static const Color expenseRed = Color(0xFFE34948);
  static const Color profitBlue = Color(0xFF2A78D6);
  static const Color balancePurple = Color(0xFF6250D6);

  static const Color surfaceLight = Color(0xFFEEF3FF);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color borderLight = Color(0xFFE6E8EE);
  static const Color textPrimaryLight = Color(0xFF14161B);
  static const Color textSecondaryLight = Color(0xFF5B5F6B);

  static const Color surfaceDark = Color(0xFF0B1326);
  static const Color cardDark = Color(0xFF151F38);
  static const Color borderDark = Color(0xFF26304D);
  static const Color textPrimaryDark = Color(0xFFF3F4F6);
  static const Color textSecondaryDark = Color(0xFF9CA3AF);

  static const Color success = incomeGreen;
  static const Color danger = expenseRed;
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = primaryBlue;
}

import 'package:flutter/material.dart';
import '../l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../workspace/workspace_models.dart';
import '../../features/dashboard/presentation/widgets/agriculture_card.dart';
import '../../features/dashboard/presentation/widgets/financial_report_card.dart';
import '../../features/dashboard/presentation/widgets/goat_farm_card.dart';
import '../../features/dashboard/presentation/widgets/kpi_row.dart';
import '../../features/dashboard/presentation/widgets/low_stock_card.dart';
import '../../features/dashboard/presentation/widgets/milk_record_card.dart';
import '../../features/dashboard/presentation/widgets/notifications_panel_card.dart';
import '../../features/dashboard/presentation/widgets/quick_actions_card.dart';
import '../../features/dashboard/presentation/widgets/recent_transactions_card.dart';
import '../../features/dashboard/presentation/widgets/top_businesses_card.dart';
import '../../features/dashboard/presentation/widgets/top_expenses_card.dart';
import '../../features/dashboard/presentation/widgets/weather_card.dart';

/// A dashboard widget's name in the language the user picked.
String dashboardWidgetTitle(AppLocalizations l, String id) => switch (id) {
  'kpi_row' => l.dbKpiTitle,
  'financial_report' => l.financialOverviewTitle,
  'top_expenses' => l.topExpensesTitle,
  'quick_actions' => l.quickActions,
  'weather' => l.wTitle,
  'notifications' => l.navNotifications,
  'recent_transactions' => l.recentTransactionsTitle,
  'goat_farm' => l.navGoatFarm,
  'agriculture' => l.navCrops,
  'milk_record' => l.summaryMilkRecord,
  'inventory' => l.navInventory,
  'top_businesses' => l.topBusinessesShortTitle,
  _ => id,
};

/// One entry per movable dashboard widget — mirrors the backend's
/// `DASHBOARD_WIDGETS` (`dashboard-widgets.config.ts`) id-for-id. [builder]
/// renders the real, fully-functional card; the layout only ever changes
/// *position/size/visibility*, never the widget's own data or behavior.
class DashboardWidgetDef {
  const DashboardWidgetDef({required this.id, required this.title, required this.icon, required this.builder});
  final String id;
  final String title;
  final IconData icon;
  final Widget Function(WidgetRef ref, Workspace workspace) builder;
}

final dashboardWidgetDefs = <DashboardWidgetDef>[
  DashboardWidgetDef(id: 'kpi_row', title: 'Key figures', icon: Icons.speed_rounded, builder: (ref, ws) => KpiRow(canViewFinance: ws.canViewFinance)),
  DashboardWidgetDef(id: 'financial_report', title: 'Financial Report', icon: Icons.show_chart_rounded, builder: (ref, ws) => const FinancialReportCard()),
  DashboardWidgetDef(id: 'top_expenses', title: 'Top Expenses', icon: Icons.pie_chart_rounded, builder: (ref, ws) => const TopExpensesCard()),
  DashboardWidgetDef(id: 'quick_actions', title: 'Quick Actions', icon: Icons.bolt_rounded, builder: (ref, ws) => QuickActionsCard(workspaceId: ws.id)),
  DashboardWidgetDef(id: 'weather', title: 'Weather Forecast', icon: Icons.cloud_rounded, builder: (ref, ws) => WeatherCard(workspace: ws)),
  DashboardWidgetDef(id: 'notifications', title: 'Notifications', icon: Icons.notifications_rounded, builder: (ref, ws) => NotificationsPanelCard(workspace: ws)),
  DashboardWidgetDef(id: 'recent_transactions', title: 'Recent Transactions', icon: Icons.receipt_long_rounded, builder: (ref, ws) => const RecentTransactionsCard()),
  DashboardWidgetDef(id: 'goat_farm', title: 'Goat Farm', icon: Icons.pets_rounded, builder: (ref, ws) => const GoatFarmCard()),
  DashboardWidgetDef(id: 'agriculture', title: 'Agriculture', icon: Icons.agriculture_rounded, builder: (ref, ws) => const AgricultureCard()),
  DashboardWidgetDef(id: 'milk_record', title: 'Milk Record', icon: Icons.water_drop_rounded, builder: (ref, ws) => const MilkRecordCard()),
  DashboardWidgetDef(id: 'inventory', title: 'Inventory', icon: Icons.inventory_2_rounded, builder: (ref, ws) => const LowStockCard()),
  DashboardWidgetDef(id: 'top_businesses', title: 'Top 3 Businesses', icon: Icons.public_rounded, builder: (ref, ws) => const TopBusinessesCard()),
];

final dashboardWidgetById = {for (final w in dashboardWidgetDefs) w.id: w};

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../theme/app_brand_colors.dart';

/// Income/Expense/Net over time, from the financial-summary report's
/// `data.trend` (`{month, income, expense, net}`, exact decimal strings).
/// Shared by the Reports screen and the Dashboard so both render the exact
/// same real data the exact same way. Chart coordinates are plain doubles
/// (a display concern, same as any chart library) — the underlying figures
/// stay exact decimal strings everywhere they are actually totalled or
/// exported (see `formatMoney`/money.ts).
class MonthlyTrendChart extends StatelessWidget {
  const MonthlyTrendChart({super.key, required this.trend, this.height = 220, this.showNet = true});

  final List<Map<String, dynamic>> trend;
  final double height;
  /// False hides the net/profit line — used on the dashboard, which shows
  /// only Income vs Expenses; the Reports screen keeps the default (true).
  final bool showNet;

  double _toDouble(dynamic value) => double.tryParse(value?.toString() ?? '') ?? 0;

  @override
  Widget build(BuildContext context) {
    final brand = AppBrandColors.of(context);
    final incomeSpots = [for (var i = 0; i < trend.length; i++) FlSpot(i.toDouble(), _toDouble(trend[i]['income']))];
    final expenseSpots = [for (var i = 0; i < trend.length; i++) FlSpot(i.toDouble(), _toDouble(trend[i]['expense']))];
    final netSpots = [for (var i = 0; i < trend.length; i++) FlSpot(i.toDouble(), _toDouble(trend[i]['net']))];

    Widget bottomLabel(double value, TitleMeta meta) {
      final index = value.round();
      if (index < 0 || index >= trend.length) return const SizedBox.shrink();
      final month = trend[index]['month']?.toString() ?? '';
      return Padding(padding: const EdgeInsets.only(top: 6), child: Text(month, style: Theme.of(context).textTheme.bodySmall));
    }

    // A single-point trend (e.g. the workspace's first month of activity)
    // has no second point to draw a line to, so dots are always shown —
    // otherwise a one-point trend renders as an empty chart.
    LineChartBarData premiumLine(List<FlSpot> spots, Color color) => LineChartBarData(
      spots: spots,
      color: color,
      barWidth: 3,
      isCurved: true,
      curveSmoothness: 0.25,
      dotData: FlDotData(show: true, getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(radius: 3, color: color, strokeWidth: 0)),
      belowBarData: BarAreaData(
        show: true,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: 0.22), color.withValues(alpha: 0.0)],
        ),
      ),
    );

    return SizedBox(
      height: height,
      child: LineChart(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        LineChartData(
          minX: 0,
          maxX: trend.length > 1 ? (trend.length - 1).toDouble() : 1,
          gridData: const FlGridData(show: true, drawVerticalLine: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: bottomLabel, reservedSize: 28, interval: 1)),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => Theme.of(context).colorScheme.inverseSurface,
              getTooltipItems: (spots) => spots
                  .map(
                    (s) => LineTooltipItem(
                      s.y.toStringAsFixed(0),
                      TextStyle(color: Theme.of(context).colorScheme.onInverseSurface, fontWeight: FontWeight.w600),
                    ),
                  )
                  .toList(),
            ),
          ),
          lineBarsData: [
            premiumLine(incomeSpots, brand.income),
            premiumLine(expenseSpots, brand.expense),
            if (showNet) premiumLine(netSpots, brand.profit),
          ],
        ),
      ),
    );
  }
}

/// A small colored-dot + label, for a chart legend.
class TrendLegend extends StatelessWidget {
  const TrendLegend({super.key, required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../core/farming_tips/farming_tips.dart';
import '../../../../core/l10n/date_l10n.dart';
import '../../../../core/l10n/domain_labels.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/chawli_theme.dart';
import '../../../../core/weather/weather.dart';

/// Home -> Weather: the real forecast for the farm location chosen in
/// Settings (now, humidity, and the next days).
Future<void> showWeatherDialog(BuildContext context, WeatherForecast forecast) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final l10n = dialogContext.l10n;
      final theme = Theme.of(dialogContext);
      return AlertDialog(
        backgroundColor: ChawliColors.cardMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: ChawliColors.gold, width: 1.5)),
        title: Text(l10n.homeWeatherDetails, style: TextStyle(color: ChawliColors.gold, fontWeight: FontWeight.w700)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(forecast.location, style: theme.textTheme.titleMedium?.copyWith(color: ChawliColors.text)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(weatherIcon(forecast.current.condition), size: 40, color: ChawliColors.goldHi),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(temperatureLabel(forecast.current.temperatureC), style: TextStyle(color: ChawliColors.goldHi, fontSize: 28, fontWeight: FontWeight.w800)),
                        ),
                        Text(
                          '${weatherConditionLabel(l10n, forecast.current.condition)} • ${l10n.homeWeatherHumidity(forecast.current.humidityPercent)}',
                          style: TextStyle(color: ChawliColors.cream),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              for (final day in forecast.daily.take(4))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      SizedBox(width: 48, child: Text(weekdayShortL10n(l10n.localeName, day.date), style: TextStyle(color: ChawliColors.cream))),
                      Icon(weatherIcon(day.condition), size: 20, color: ChawliColors.goldHi),
                      const SizedBox(width: 8),
                      Expanded(child: Text(weatherConditionLabel(l10n, day.condition), style: TextStyle(color: ChawliColors.cream), overflow: TextOverflow.ellipsis)),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text('${day.maxTemperatureC}° / ${day.minTemperatureC}°', style: TextStyle(color: ChawliColors.text, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(l10n.homeClose, style: TextStyle(color: ChawliColors.gold)))],
      );
    },
  );
}

/// Home -> Tips: every real tip saved in Settings -> Workspace (the newest
/// active one per category); the built-in tip is explained when none exists.
Future<void> showTipsDialog(BuildContext context, List<FarmingTip> tips) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final l10n = dialogContext.l10n;
      final theme = Theme.of(dialogContext);
      return AlertDialog(
        backgroundColor: ChawliColors.cardMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: ChawliColors.gold, width: 1.5)),
        title: Text(l10n.homeTipsAll, style: TextStyle(color: ChawliColors.gold, fontWeight: FontWeight.w700)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (tips.isEmpty) ...[
                Text(l10n.chwTipsLine1, style: theme.textTheme.titleMedium?.copyWith(color: ChawliColors.text)),
                const SizedBox(height: 4),
                Text(l10n.chwTipsLine2, style: TextStyle(color: ChawliColors.cream)),
                const SizedBox(height: 12),
                Text(l10n.homeTipsDefaultNote, style: TextStyle(color: ChawliColors.muted, fontSize: 12)),
              ],
              for (final tip in tips) ...[
                Text(enumLabel(l10n, tip.category), style: TextStyle(color: ChawliColors.muted, fontSize: 12)),
                const SizedBox(height: 2),
                Text(tip.title, style: theme.textTheme.titleMedium?.copyWith(color: ChawliColors.goldHi, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(tip.body, style: TextStyle(color: ChawliColors.cream, height: 1.4)),
                const SizedBox(height: 14),
              ],
            ],
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(l10n.homeClose, style: TextStyle(color: ChawliColors.gold)))],
      );
    },
  );
}

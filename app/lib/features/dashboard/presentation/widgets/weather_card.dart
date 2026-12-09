import 'package:flutter/material.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/l10n/date_l10n.dart';
import '../../../../core/l10n/domain_labels.dart';
import '../../../../core/l10n/l10n_context.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/accounting/accounting_controller.dart';
import '../../../../core/api/api_error.dart';
import '../../../../core/weather/weather.dart';
import '../../../../core/workspace/workspace_models.dart';

const _conditionIcons = {
  'Clear': Icons.wb_sunny_rounded,
  'Mostly clear': Icons.wb_sunny_rounded,
  'Partly cloudy': Icons.wb_cloudy_rounded,
  'Overcast': Icons.cloud_rounded,
  'Fog': Icons.foggy,
};
/// A short, real tagline derived from the live forecast — no fabricated
/// advice, just a plain read of the same conditions shown above it.
String _farmingTagline(AppLocalizations l, String condition, int maxTemperatureC) {
  final lower = condition.toLowerCase();
  if (lower.contains('storm') || lower.contains('thunder')) return l.wTaglineStorm;
  if (lower.contains('rain') || lower.contains('drizzle') || lower.contains('shower')) return l.wTaglineRain;
  if (maxTemperatureC >= 38) return l.wTaglineHot;
  return l.wTaglineGood;
}

IconData _iconFor(String condition) {
  if (_conditionIcons.containsKey(condition)) return _conditionIcons[condition]!;
  final lower = condition.toLowerCase();
  if (lower.contains('rain') || lower.contains('drizzle') || lower.contains('shower')) return Icons.water_drop_rounded;
  if (lower.contains('snow')) return Icons.ac_unit_rounded;
  if (lower.contains('thunder')) return Icons.thunderstorm_rounded;
  return Icons.cloud_rounded;
}

/// Dashboard widget: real live weather (Open-Meteo, no API key — a genuine
/// forecast, never fabricated) for the workspace's configured location.
/// With no location set, OWNER/ADMIN get a prompt to set one; everyone else
/// just doesn't see the card (handled by the caller).
class WeatherCard extends ConsumerWidget {
  const WeatherCard({super.key, required this.workspace});
  final Workspace workspace;

  Future<void> _setLocation(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final location = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.wSetFarmLocation),
        content: TextField(controller: controller, autofocus: true, decoration: InputDecoration(labelText: dialogContext.l10n.wCityCountry, hintText: dialogContext.l10n.wLocationHint)),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(dialogContext.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(controller.text.trim()), child: Text(dialogContext.l10n.save)),
        ],
      ),
    );
    if (location == null || location.isEmpty || !context.mounted) return;
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    final messenger = ScaffoldMessenger.of(context);
    final couldNotSet = context.l10n.wCouldNotSet;
    try {
      await ref.read(weatherRepositoryProvider).setLocation(workspaceId, location);
      ref.invalidate(weatherForecastProvider);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, couldNotSet))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final forecastAsync = ref.watch(weatherForecastProvider);
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.cloud_rounded, size: 20, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(child: Text(l10n.wTitle, style: Theme.of(context).textTheme.titleMedium)),
                if (workspace.canManage)
                  IconButton(tooltip: l10n.wSetLocation, icon: const Icon(Icons.edit_location_alt_rounded, size: 18), onPressed: () => _setLocation(context, ref)),
              ],
            ),
            const SizedBox(height: 8),
            forecastAsync.when(
              loading: () => const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
              error: (error, _) => Text(apiErrorMessage(error, l10n.wCouldNotLoad), style: TextStyle(color: scheme.error)),
              data: (forecast) {
                if (forecast == null) {
                  if (!workspace.canManage) return Text(l10n.wNoLocation);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.wNoLocation),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(onPressed: () => _setLocation(context, ref), icon: const Icon(Icons.add_location_alt_rounded), label: Text(l10n.wSetLocation)),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(_iconFor(forecast.current.condition), size: 36, color: scheme.primary),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${forecast.current.temperatureC}°C', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                            Text(l10n.wHumidity(weatherConditionLabel(l10n, forecast.current.condition), forecast.current.humidityPercent), style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(forecast.location, style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        for (final day in forecast.daily.skip(1).take(3))
                          Expanded(
                            child: Column(
                              children: [
                                Text(weekdayShortL10n(l10n.localeName, day.date), style: Theme.of(context).textTheme.bodySmall),
                                Icon(_iconFor(day.condition), size: 18, color: scheme.primary),
                                Text('${day.maxTemperatureC}°/${day.minTemperatureC}°', style: Theme.of(context).textTheme.bodySmall),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(color: const Color(0xFF22A559).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                      child: Text(
                        _farmingTagline(l10n, forecast.current.condition, forecast.daily.first.maxTemperatureC),
                        style: const TextStyle(color: Color(0xFF22A559), fontWeight: FontWeight.w600, fontSize: 12),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

}

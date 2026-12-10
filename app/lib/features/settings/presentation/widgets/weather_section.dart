import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/accounting/accounting_controller.dart';
import '../../../../core/api/api_error.dart';
import '../../../../core/l10n/domain_labels.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/weather/weather.dart';
import 'settings_card.dart';

/// Settings -> Workspace -> Weather on Home: the on/off switch of the Home
/// Weather card (saved on this device) and the farm location the card uses
/// (the workspace's own; only an owner or admin can change it). Saving a
/// location looks it up and refreshes the Home card at once.
class WeatherSection extends ConsumerStatefulWidget {
  const WeatherSection({super.key, required this.canManage});
  final bool canManage;

  @override
  ConsumerState<WeatherSection> createState() => _WeatherSectionState();
}

class _WeatherSectionState extends ConsumerState<WeatherSection> {
  final _controller = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final location = _controller.text.trim();
    if (location.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.wsWeatherEnterLocation)));
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final forecast = await ref.read(weatherRepositoryProvider).setLocation(requireWorkspaceIdFromWidget(ref), location);
      ref.invalidate(weatherForecastProvider);
      _controller.clear();
      messenger.showSnackBar(SnackBar(content: Text(l10n.wsWeatherSaved(forecast.location))));
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.wCouldNotSet))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _clear() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(weatherRepositoryProvider).clearLocation(requireWorkspaceIdFromWidget(ref));
      ref.invalidate(weatherForecastProvider);
      messenger.showSnackBar(SnackBar(content: Text(l10n.wsWeatherCleared)));
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.wCouldNotSet))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final on = ref.watch(weatherOnProvider);
    final forecast = ref.watch(weatherForecastProvider);
    final current = forecast.value;
    return SettingsCard(
      icon: Icons.cloud_rounded,
      title: l10n.wsWeatherTitle,
      help: l10n.wsWeatherSubtitle,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.wsWeatherSwitch),
          value: on,
          onChanged: (value) => ref.read(weatherOnProvider.notifier).set(value),
        ),
        const SizedBox(height: 8),
        Text(l10n.wsWeatherLocation, style: theme.textTheme.labelLarge),
        const SizedBox(height: 4),
        forecast.when(
          loading: () => const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: LinearProgressIndicator()),
          error: (error, _) => Text(apiErrorMessage(error, l10n.wCouldNotLoad), style: TextStyle(color: theme.colorScheme.error)),
          data: (data) => Text(
            data == null ? l10n.wsWeatherNoLocation : data.location,
            style: theme.textTheme.titleMedium,
          ),
        ),
        if (current != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              l10n.wsWeatherNow(temperatureLabel(current.current.temperatureC), weatherConditionLabel(l10n, current.current.condition)),
              style: theme.textTheme.bodySmall,
            ),
          ),
        const SizedBox(height: 12),
        if (widget.canManage) ...[
          TextField(
            controller: _controller,
            enabled: !_busy,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(labelText: l10n.wCityCountry, hintText: l10n.wLocationHint),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: _busy ? null : _save,
                icon: _busy ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.add_location_alt_rounded),
                label: Text(l10n.wsWeatherSave),
              ),
              if (current != null)
                OutlinedButton.icon(onPressed: _busy ? null : _clear, icon: const Icon(Icons.location_off_rounded), label: Text(l10n.wsWeatherClear)),
            ],
          ),
        ] else
          Text(l10n.wsWeatherOwnerOnly, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

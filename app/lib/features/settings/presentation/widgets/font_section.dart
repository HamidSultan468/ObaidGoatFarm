import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/font_scale_controller.dart';
import '../../../../core/widgets/chawli_page.dart';

/// Settings → Fonts: one slider plus four presets change the text size of the
/// whole app immediately and keep it on this device.
class FontSection extends ConsumerWidget {
  const FontSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scale = ref.watch(fontScaleProvider);
    final controller = ref.read(fontScaleProvider.notifier);
    final labels = [l10n.seFontSmall, l10n.seFontNormal, l10n.seFontLarge, l10n.seFontXLarge];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.text_fields_rounded, size: 20, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(child: Text(l10n.seFonts, style: chawliSectionTitleStyle(Theme.of(context)))),
              ],
            ),
            const SizedBox(height: 4),
            Text(l10n.seFontsHelp, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < fontScalePresets.length; i++)
                  ChoiceChip(
                    label: Text(labels[i]),
                    selected: (scale - fontScalePresets[i]).abs() < 0.01,
                    onSelected: (_) => controller.setScale(fontScalePresets[i]),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('A', style: TextStyle(fontSize: 12)),
                Expanded(
                  child: Slider(
                    min: minFontScale,
                    max: maxFontScale,
                    divisions: 13,
                    value: scale,
                    label: '${(scale * 100).round()}%',
                    semanticFormatterCallback: (v) => '${(v * 100).round()}%',
                    onChanged: controller.setScale,
                  ),
                ),
                const Text('A', style: TextStyle(fontSize: 24)),
              ],
            ),
            Text('${l10n.seFontSize}: ${(scale * 100).round()}%', style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: Text(l10n.seFontSample),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: (scale - 1.0).abs() < 0.01 ? null : () => controller.setScale(1.0),
                icon: const Icon(Icons.restart_alt_rounded),
                label: Text(l10n.seFontReset),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

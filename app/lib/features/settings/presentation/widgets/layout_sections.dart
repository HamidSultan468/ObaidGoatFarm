import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/l10n/locale_controller.dart';
import '../../../../core/layout/home_layout.dart';
import '../../../../core/layout/tab_layout.dart';
import '../../../../core/theme/chawli_theme.dart';
import '../../../../core/widgets/chawli_3d.dart';
import '../../../dashboard/presentation/chawli_home_screen.dart' show homeTileSpecs;
import '../../../shell/presentation/widgets/chawli_bottom_nav.dart' show chawliNavTabs;
import 'settings_card.dart';

/// The "Start in English" switch, shared by Languages and Startup & home.
class StartInEnglishTile extends ConsumerWidget {
  const StartInEnglishTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(l10n.sxStartInEnglish),
      subtitle: Text(l10n.sxStartInEnglishHelp),
      value: ref.watch(startInEnglishProvider),
      onChanged: ref.read(startInEnglishProvider.notifier).set,
    );
  }
}

/// Settings → Startup & home: the app opens on Home in English (the base
/// language) and no Home tile starts selected.
class StartupSection extends ConsumerWidget {
  const StartupSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isUrdu = ref.watch(localeProvider).languageCode == 'ur';
    final startInEnglish = ref.watch(startInEnglishProvider);
    final layout = ref.watch(homeLayoutProvider);
    return SettingsCard(
      icon: Icons.home_rounded,
      title: l10n.sxWhenAppOpens,
      help: l10n.sxStartupHelp,
      children: [
        const StartInEnglishTile(),
        const Divider(height: 24),
        SettingsInfoLine(label: l10n.sxOpensOn, value: l10n.chwNavHome),
        SettingsInfoLine(label: l10n.sxStartLanguage, value: startInEnglish ? l10n.sxEnglishName : l10n.sxLastUsedLanguage),
        SettingsInfoLine(label: l10n.sxPreselectedTab, value: l10n.sxNone),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            if (isUrdu)
              OutlinedButton.icon(
                onPressed: () => ref.read(localeProvider.notifier).setLocale(baseLocale),
                icon: const Icon(Icons.translate_rounded),
                label: Text(l10n.sxSwitchToEnglish),
              ),
            OutlinedButton.icon(
              onPressed: layout.isDefault ? null : ref.read(homeLayoutProvider.notifier).reset,
              icon: const Icon(Icons.restart_alt_rounded),
              label: Text(l10n.sxResetDashboard),
            ),
          ],
        ),
      ],
    );
  }
}

/// Settings → Touch to move tabs: the switch, and the bottom bar's tab order
/// (dragged here or, with the switch on, by long-pressing a tab in the bar).
class TouchMoveSection extends ConsumerWidget {
  const TouchMoveSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final enabled = ref.watch(touchMoveTabsProvider);
    final order = ref.watch(navTabOrderProvider);
    final controller = ref.read(navTabOrderProvider.notifier);
    final tabs = arrangeByOrder(chawliNavTabs, (tab) => tab.route, order);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsCard(
          icon: Icons.pan_tool_alt_rounded,
          title: l10n.sxRearrangeByTouch,
          help: l10n.sxTouchMoveHelp,
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.sxTouchMove),
              subtitle: Text(enabled ? l10n.sxTouchMoveOn : l10n.sxTouchMoveOff),
              value: enabled,
              onChanged: ref.read(touchMoveTabsProvider.notifier).set,
            ),
          ],
        ),
        const SizedBox(height: 16),
        SettingsCard(
          icon: Icons.swap_vert_rounded,
          title: l10n.sxBottomTabs,
          help: enabled ? l10n.sxBottomTabsHelp : l10n.sxBottomTabsLocked,
          children: [
            ReorderableListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              onReorderItem: (oldIndex, newIndex) {
                final routes = [for (final tab in tabs) tab.route];
                routes.insert(newIndex, routes.removeAt(oldIndex));
                controller.setOrder(routes);
              },
              children: [
                for (var i = 0; i < tabs.length; i++)
                  ListTile(
                    key: ValueKey(tabs[i].route),
                    contentPadding: EdgeInsets.zero,
                    leading: tabs[i].icon(28, false),
                    title: Text(tabs[i].label(l10n)),
                    trailing: enabled
                        ? ReorderableDragStartListener(
                            index: i,
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Icon(Icons.drag_indicator_rounded, semanticLabel: l10n.sxDragToMove),
                            ),
                          )
                        : Icon(Icons.lock_outline_rounded, color: theme.disabledColor),
                  ),
              ],
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: order.isEmpty ? null : controller.reset,
                icon: const Icon(Icons.restart_alt_rounded),
                label: Text(l10n.sxResetTabOrder),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

String accentName(AppLocalizations l10n, ChawliAccent accent) => switch (accent) {
  ChawliAccent.gold => l10n.sxAccentGold,
  ChawliAccent.silver => l10n.sxAccentSilver,
  ChawliAccent.copper => l10n.sxAccentCopper,
  ChawliAccent.emerald => l10n.sxAccentEmerald,
};

String tileSizeName(AppLocalizations l10n, HomeTileSize size) => switch (size) {
  HomeTileSize.small => l10n.sxSizeSmall,
  HomeTileSize.medium => l10n.sxSizeMedium,
  HomeTileSize.large => l10n.sxSizeLarge,
};

/// Settings → Dashboard customization: order (drag), size and colour of each
/// Home tile, the tiles' font and text size, and a reset. Saved on this device.
class DashboardCustomizationSection extends ConsumerWidget {
  const DashboardCustomizationSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final layout = ref.watch(homeLayoutProvider);
    final controller = ref.read(homeLayoutProvider.notifier);
    final routes = layout.arrange(homeTileRoutes);
    final fonts = [
      (HomeTileFont.reference, l10n.sxTileFontReference),
      (HomeTileFont.poppins, l10n.sxFontPoppins),
      (HomeTileFont.playfair, l10n.sxFontPlayfair),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsCard(
          icon: Icons.dashboard_customize_rounded,
          title: l10n.sxHomeTiles,
          help: l10n.sxHomeTilesHelp,
          children: [
            ReorderableListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              onReorderItem: (oldIndex, newIndex) {
                final next = [...routes];
                next.insert(newIndex, next.removeAt(oldIndex));
                controller.setOrder(next);
              },
              children: [
                for (var i = 0; i < routes.length; i++)
                  _TileEditor(
                    key: ValueKey(routes[i]),
                    index: i,
                    route: routes[i],
                    size: layout.sizeOf(routes[i]),
                    accent: layout.accentOf(routes[i]),
                    onSize: (size) => controller.setSize(routes[i], size),
                    onAccent: (accent) => controller.setAccent(routes[i], accent),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        SettingsCard(
          icon: Icons.text_fields_rounded,
          title: l10n.sxTileLettering,
          help: l10n.sxTileLetteringHelp,
          children: [
            for (final (font, name) in fonts)
              SettingsChoiceTile(title: name, selected: layout.font == font, onTap: () => controller.setFont(font)),
            const SizedBox(height: 8),
            Text(l10n.seFontSize, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final scale in homeFontScales)
                  ChoiceChip(
                    // Percentages are digits: always left-to-right.
                    label: Text('${(scale * 100).round()}%', textDirection: TextDirection.ltr),
                    selected: layout.fontScale == scale,
                    onSelected: (_) => controller.setFontScale(scale),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            FilledButton.icon(onPressed: () => context.go('/dashboard'), icon: const Icon(Icons.home_rounded), label: Text(l10n.sxOpenHome)),
            OutlinedButton.icon(
              onPressed: layout.isDefault ? null : controller.reset,
              icon: const Icon(Icons.restart_alt_rounded),
              label: Text(l10n.sxResetDashboard),
            ),
          ],
        ),
      ],
    );
  }
}

/// One Home tile in the customization list: drag handle, name, size and colour.
class _TileEditor extends StatelessWidget {
  const _TileEditor({super.key, required this.index, required this.route, required this.size, required this.accent, required this.onSize, required this.onAccent});

  final int index;
  final String route;
  final HomeTileSize size;
  final ChawliAccent accent;
  final ValueChanged<HomeTileSize> onSize;
  final ValueChanged<ChawliAccent> onAccent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spec = homeTileSpecs[route]!;
    final label = spec.label(l10n);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Chawli3DIcon.custom(spec.glyph, size: 30, accent: accent),
              const SizedBox(width: 12),
              Expanded(child: Text(label, style: Theme.of(context).textTheme.titleMedium)),
              ReorderableDragStartListener(
                index: index,
                child: Padding(padding: const EdgeInsets.all(10), child: Icon(Icons.drag_indicator_rounded, semanticLabel: l10n.sxDragToMove)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SegmentedButton<HomeTileSize>(
            showSelectedIcon: false,
            segments: [for (final s in HomeTileSize.values) ButtonSegment(value: s, label: Text(tileSizeName(l10n, s)))],
            selected: {size},
            onSelectionChanged: (selection) => onSize(selection.first),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final a in ChawliAccent.values)
                _AccentDot(accent: a, selected: a == accent, label: accentName(l10n, a), onTap: () => onAccent(a)),
            ],
          ),
          const Divider(height: 20),
        ],
      ),
    );
  }
}

/// A round metal sample (48 dp touch target) for one tile colour.
class _AccentDot extends StatelessWidget {
  const _AccentDot({required this.accent, required this.selected, required this.label, required this.onTap});

  final ChawliAccent accent;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final metal = ChawliColors.palette.metal(accent);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Tooltip(
        message: label,
        child: InkResponse(
          onTap: onTap,
          radius: 26,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: metal.iconFace),
                  border: Border.all(color: selected ? ChawliColors.cream : metal.iconEdge, width: selected ? 3 : 1),
                ),
                child: selected ? Icon(Icons.check_rounded, size: 18, color: ChawliColors.onGold) : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

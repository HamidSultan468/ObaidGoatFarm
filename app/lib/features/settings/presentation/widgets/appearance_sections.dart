import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/appearance_controller.dart';
import '../../../../core/theme/chawli_theme.dart';
import 'settings_card.dart';
import '../../../../core/admin/platform_admin.dart' show appConfigProvider;

String themeName(AppLocalizations l10n, ChawliThemeVariant variant) => switch (variant) {
  ChawliThemeVariant.emerald => l10n.sxThemeEmerald,
  ChawliThemeVariant.onyx => l10n.sxThemeOnyx,
  ChawliThemeVariant.walnut => l10n.sxThemeWalnut,
};

/// Settings → Themes: the leather colour of the whole app. Every theme keeps
/// the 3D leather + metallic gold design; only the leather tone changes.
class ThemeSection extends ConsumerWidget {
  const ThemeSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final appearance = ref.watch(appearanceProvider);
    final controller = ref.read(appearanceProvider.notifier);
    String help(ChawliThemeVariant v) => switch (v) {
      ChawliThemeVariant.emerald => l10n.sxThemeEmeraldHelp,
      ChawliThemeVariant.onyx => l10n.sxThemeOnyxHelp,
      ChawliThemeVariant.walnut => l10n.sxThemeWalnutHelp,
    };
    // The Super Admin can set one leather colour for every client (D082).
    final forced = ref.watch(appConfigProvider).value?.forceTheme ?? false;
    return SettingsCard(
      icon: Icons.palette_rounded,
      title: l10n.sxLeatherColour,
      help: forced ? l10n.saThemeForced : l10n.sxThemesHelp,
      children: [
        for (final variant in ChawliThemeVariant.values)
          SettingsChoiceTile(
            leading: _Swatch(palette: ChawliPalette.of(variant, appearance.dayNight)),
            title: themeName(l10n, variant),
            subtitle: help(variant),
            selected: appearance.variant == variant,
            onTap: forced ? null : () => controller.setVariant(variant),
          ),
      ],
    );
  }
}

/// A small leather sample with a gold edge, drawn from the theme's palette.
class _Swatch extends StatelessWidget {
  const _Swatch({required this.palette});
  final ChawliPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 32,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [palette.cardHi, palette.cardMid, palette.cardLo]),
        border: Border.all(color: palette.gold, width: 1.5),
      ),
      alignment: Alignment.center,
      child: Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [palette.goldHi, palette.goldLo])),
      ),
    );
  }
}

/// Settings → Day / Night: dark leather (the approved design) or light
/// parchment leather. Both use the same tokens, so every screen follows.
class DayNightSection extends ConsumerWidget {
  const DayNightSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final appearance = ref.watch(appearanceProvider);
    final controller = ref.read(appearanceProvider.notifier);
    return SettingsCard(
      icon: Icons.brightness_6_rounded,
      title: l10n.sxLightOrDark,
      help: l10n.sxDayNightHelp,
      children: [
        SettingsChoiceTile(
          leading: const Icon(Icons.dark_mode_rounded),
          title: l10n.sxNight,
          subtitle: l10n.sxNightHelp,
          selected: !appearance.isDay,
          onTap: () => controller.setDayNight(ChawliDayNight.night),
        ),
        SettingsChoiceTile(
          leading: const Icon(Icons.light_mode_rounded),
          title: l10n.sxDay,
          subtitle: l10n.sxDayHelp,
          selected: appearance.isDay,
          onTap: () => controller.setDayNight(ChawliDayNight.day),
        ),
      ],
    );
  }
}

/// Settings → Designs: how strong the 3D relief is, the leather grain, and a
/// reset to the approved design.
class DesignSection extends ConsumerWidget {
  const DesignSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final appearance = ref.watch(appearanceProvider);
    final controller = ref.read(appearanceProvider.notifier);
    final depths = [
      (ChawliDepth.relief, l10n.sxDepthRelief, l10n.sxDepthReliefHelp),
      (ChawliDepth.soft, l10n.sxDepthSoft, l10n.sxDepthSoftHelp),
      (ChawliDepth.flat, l10n.sxDepthFlat, l10n.sxDepthFlatHelp),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsCard(
          icon: Icons.layers_rounded,
          title: l10n.sxDepth,
          help: l10n.sxDepthHelp,
          children: [
            for (final (depth, title, help) in depths)
              SettingsChoiceTile(title: title, subtitle: help, selected: appearance.depth == depth, onTap: () => controller.setDepth(depth)),
            const Divider(height: 24),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.sxTexture),
              subtitle: Text(l10n.sxTextureHelp),
              value: appearance.texture,
              onChanged: controller.setTexture,
            ),
          ],
        ),
        const SizedBox(height: 16),
        SettingsCard(
          icon: Icons.restart_alt_rounded,
          title: l10n.sxResetLook,
          help: l10n.sxResetLookHelp,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                onPressed: appearance == Appearance.defaults ? null : controller.reset,
                icon: const Icon(Icons.restart_alt_rounded),
                label: Text(l10n.sxResetLook),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Settings → Fonts → Typeface. Bundled fonts only (no new font files);
/// Urdu text always uses the phone's Urdu font, so it never breaks.
class FontFamilySection extends ConsumerWidget {
  const FontFamilySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final appearance = ref.watch(appearanceProvider);
    final controller = ref.read(appearanceProvider.notifier);
    final fonts = [
      (ChawliFont.poppins, l10n.sxFontPoppins),
      (ChawliFont.playfair, l10n.sxFontPlayfair),
      (ChawliFont.system, l10n.sxFontSystem),
    ];
    return SettingsCard(
      icon: Icons.font_download_rounded,
      title: l10n.sxTypeface,
      help: l10n.sxTypefaceHelp,
      children: [
        for (final (font, name) in fonts)
          SettingsChoiceTile(
            title: name,
            subtitle: l10n.seFontSample,
            leading: Text('Aa', style: TextStyle(fontFamily: font.family, fontSize: 22, fontWeight: FontWeight.w600, color: ChawliColors.gold)),
            selected: appearance.font == font,
            onTap: () => controller.setFont(font),
          ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/locale_controller.dart';
import '../../../../core/l10n/l10n_context.dart';
import 'layout_sections.dart' show StartInEnglishTile;
import 'settings_card.dart';

/// Settings → Languages: English (the base language) or Urdu, applied at
/// once through localeProvider, plus "Start in English".
class LanguageSection extends ConsumerWidget {
  const LanguageSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isUrdu = ref.watch(localeProvider).languageCode == 'ur';
    final controller = ref.read(localeProvider.notifier);

    return SettingsCard(
      icon: Icons.language_rounded,
      title: l10n.sxAppLanguage,
      help: l10n.sxLanguagesHelp,
      children: [
        // Each language is named in its own script, so it can be found from
        // either language.
        SettingsChoiceTile(
          title: 'English',
          subtitle: l10n.sxBaseLanguage,
          selected: !isUrdu,
          onTap: () => controller.setLocale(baseLocale),
        ),
        SettingsChoiceTile(
          title: 'اردو',
          selected: isUrdu,
          onTap: () => controller.setLocale(const Locale('ur')),
        ),
        const Divider(height: 24),
        const StartInEnglishTile(),
      ],
    );
  }
}

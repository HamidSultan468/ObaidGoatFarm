import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/locale_controller.dart';

/// A compact EN / اردو pill in the top bar — the same real, functional
/// switch as Settings > Language, just reachable without leaving the
/// current screen. Each button is labelled in its own language by design
/// (a user who cannot read the current language must still find theirs).
class LanguageToggle extends ConsumerWidget {
  const LanguageToggle({super.key, this.compact = false});

  /// Slightly tighter padding for the phone top bar.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final isUrdu = (locale?.languageCode ?? Localizations.localeOf(context).languageCode) == 'ur';
    final scheme = Theme.of(context).colorScheme;

    Widget segment(String label, bool selected, VoidCallback onTap) => Material(
      color: selected ? scheme.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 14, vertical: 7),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: selected ? scheme.onPrimary : scheme.onSurface,
            ),
          ),
        ),
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border.all(color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(22),
      ),
      padding: const EdgeInsets.all(2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          segment('EN', !isUrdu, () => ref.read(localeProvider.notifier).setLocale(const Locale('en'))),
          segment('اردو', isUrdu, () => ref.read(localeProvider.notifier).setLocale(const Locale('ur'))),
        ],
      ),
    );
  }
}

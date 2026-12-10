import 'package:flutter/material.dart';

import '../../../../core/theme/chawli_theme.dart';
import '../../../../core/widgets/chawli_page.dart';

/// A Settings card: icon + title, optional help line, then its controls,
/// stacked vertically (Settings has no horizontal strips or carousels).
class SettingsCard extends StatelessWidget {
  const SettingsCard({super.key, required this.icon, required this.title, this.help, required this.children});

  final IconData icon;
  final String title;
  final String? help;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(child: Text(title, style: chawliSectionTitleStyle(theme))),
              ],
            ),
            if (help != null) ...[
              const SizedBox(height: 4),
              Text(help!, style: theme.textTheme.bodySmall),
            ],
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// One option of a single-choice list (a radio row): the whole row is the
/// touch target and the selected row shows a filled gold radio mark.
class SettingsChoiceTile extends StatelessWidget {
  const SettingsChoiceTile({super.key, required this.title, this.subtitle, this.leading, required this.selected, required this.onTap});

  final String title;
  final String? subtitle;
  final Widget? leading;
  final bool selected;
  /// Null = the choice is locked (for example the theme is set by the provider): the row stays but does not react.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          minVerticalPadding: 10,
          leading: leading,
          title: Text(title),
          subtitle: subtitle == null ? null : Text(subtitle!),
          trailing: Icon(
            selected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
            color: selected ? ChawliColors.gold : ChawliColors.muted,
          ),
          selected: selected,
          onTap: onTap,
        ),
      ),
    );
  }
}

/// A label / value line (read-only facts such as "Opens on: Home").
class SettingsInfoLine extends StatelessWidget {
  const SettingsInfoLine({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant))),
          const SizedBox(width: 12),
          Expanded(flex: 3, child: Text(value, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../theme/chawli_surfaces.dart';
import '../theme/chawli_theme.dart';
import 'chawli_3d.dart';

/// The one page-header pattern used by every screen: a metallic gold title
/// (optionally with a 3D gold icon), a muted one-paragraph subtitle, and the
/// page's actions in a wrapping row (primary action first). Keeping the
/// title on its own line means long titles and Urdu text never squeeze the
/// buttons, and every page reads the same way.
class ChawliPageHeader extends StatelessWidget {
  const ChawliPageHeader({super.key, required this.title, this.subtitle, this.icon, this.actions = const []});

  final String title;
  final String? subtitle;
  final IconData? icon;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            if (icon != null) ...[Chawli3DIcon(icon!, size: 28), const SizedBox(width: 10)],
            Expanded(
              child: Semantics(
                header: true,
                child: GoldText(title, style: chawliPageTitleStyle(theme)),
              ),
            ),
          ],
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(subtitle!, style: theme.textTheme.bodySmall?.copyWith(color: ChawliColors.muted, height: 1.4)),
        ],
        if (actions.isNotEmpty) ...[
          const SizedBox(height: 14),
          Wrap(spacing: 10, runSpacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: actions),
        ],
      ],
    );
  }
}

/// Text style of page titles (metallic gold via [GoldText]).
TextStyle chawliPageTitleStyle(ThemeData theme) =>
    (theme.textTheme.headlineSmall ?? const TextStyle(fontSize: 24)).copyWith(fontWeight: FontWeight.w700, height: 1.25);

/// Section heading inside a page or card ("Recent entries", "Account").
class ChawliSectionTitle extends StatelessWidget {
  const ChawliSectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final title = Semantics(
      header: true,
      child: Text(text, style: chawliSectionTitleStyle(Theme.of(context))),
    );
    if (trailing == null) return title;
    return Row(children: [Expanded(child: title), trailing!]);
  }
}

/// Text style of section headings: gold, semi-bold, one step below the
/// page title.
TextStyle chawliSectionTitleStyle(ThemeData theme) =>
    (theme.textTheme.titleMedium ?? const TextStyle(fontSize: 16)).copyWith(color: ChawliColors.goldHi, fontWeight: FontWeight.w700, fontSize: 16.5);

/// The one empty-state pattern: a raised leather panel with a 3D gold icon,
/// a short sentence and, when there is an obvious next step, one action.
class ChawliEmptyState extends StatelessWidget {
  const ChawliEmptyState({super.key, required this.icon, required this.message, this.action});

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      message,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: ChawliColors.cream, height: 1.45),
    );
    return LayoutBuilder(
      builder: (context, box) {
        // Short space (a phone page with a header and filters above): the
        // same panel in a compact row, so it is never cut off at the bottom.
        final compact = box.maxHeight < 240;
        final panel = Chawli3D(
          width: double.infinity,
          padding: compact ? const EdgeInsets.symmetric(horizontal: 16, vertical: 12) : const EdgeInsets.fromLTRB(20, 22, 20, 22),
          child: compact
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Chawli3DIcon(icon, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(message, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: ChawliColors.cream, height: 1.4)),
                        ),
                      ],
                    ),
                    if (action != null) ...[const SizedBox(height: 10), action!],
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Chawli3DIcon(icon, size: 40),
                    const SizedBox(height: 12),
                    text,
                    if (action != null) ...[const SizedBox(height: 16), action!],
                  ],
                ),
        );
        // Top-aligned like ChawliListPanel, so an empty page and a filled
        // page put their content in the same place under the controls.
        return Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(vertical: compact ? 4 : 8),
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: panel),
          ),
        );
      },
    );
  }
}

/// The one list pattern: rows sit inside a raised leather card (themed
/// [Card]) separated by thin gold hairlines, instead of floating on the
/// page background.
class ChawliListPanel extends StatelessWidget {
  const ChawliListPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Top-aligned and only as tall as its rows (the list inside uses
    // shrinkWrap), so one row does not sit in a page-high empty card; long
    // lists still scroll inside the available height. The system insets are
    // removed so a ListView inside does not add status-bar / nav-bar padding
    // as empty space at the top or bottom of the card.
    return Align(
      alignment: Alignment.topCenter,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          removeBottom: true,
          child: Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: child),
        ),
      ),
    );
  }
}

/// The one tab pattern: every tab set in the app, drawn as the themed tab
/// labels with the selected one on the raised gold pill. Unlike a scrolling
/// TabBar it wraps onto a second line when the labels do not fit, so no tab
/// is ever cut off at the screen edge (long Urdu labels, narrow phones). It
/// drives the same TabController as the TabBarView below it (the given
/// [controller], or the DefaultTabController), so taps and swipes stay in
/// sync.
class ChawliTabStrip extends StatelessWidget {
  const ChawliTabStrip({super.key, required this.labels, this.controller});

  final List<String> labels;
  final TabController? controller;

  @override
  Widget build(BuildContext context) {
    final tabs = controller ?? DefaultTabController.of(context);
    final divider = Theme.of(context).tabBarTheme.dividerColor ?? ChawliColors.gold.withValues(alpha: 0.3);
    return AnimatedBuilder(
      animation: tabs,
      builder: (context, _) => DecoratedBox(
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: divider))),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: 2,
              runSpacing: 0,
              children: [
                for (var i = 0; i < labels.length; i++)
                  _ChawliTabPill(label: labels[i], selected: tabs.index == i, onTap: () => tabs.animateTo(i)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChawliTabPill extends StatelessWidget {
  const _ChawliTabPill({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tabTheme = Theme.of(context).tabBarTheme;
    final style = (selected ? tabTheme.labelStyle : tabTheme.unselectedLabelStyle) ?? const TextStyle(fontSize: 14);
    final color = selected ? (tabTheme.labelColor ?? ChawliColors.onGold) : (tabTheme.unselectedLabelColor ?? ChawliColors.cream);
    return Semantics(
      selected: selected,
      button: true,
      inMutuallyExclusiveGroup: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: tabTheme.splashBorderRadius ?? BorderRadius.circular(10),
          child: DecoratedBox(
            decoration: selected ? const ChawliTabIndicator() : const BoxDecoration(),
            child: Padding(
              padding: tabTheme.labelPadding ?? const EdgeInsets.symmetric(horizontal: 12),
              child: DefaultTextStyle.merge(style: style.copyWith(color: color), child: Tab(text: label)),
            ),
          ),
        ),
      ),
    );
  }
}

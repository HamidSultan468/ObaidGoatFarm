import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/chawli_theme.dart';
import '../../../../core/widgets/chawli_3d.dart';

/// Back and Forward through the pages the user opened (`NavHistory`).
///
/// A null callback means there is no page in that direction: the button
/// stays in place, dimmed and disabled, so nothing moves when it becomes
/// available. Both are themed leather buttons (raised, gold rim, pressed-in
/// while held) with a 3D gold arrow. The arrows follow the reading
/// direction: in Urdu (right-to-left) Back sits on the right and points
/// right, Forward on the left and points left.
class HistoryButtons extends StatelessWidget {
  const HistoryButtons({super.key, required this.onBack, required this.onForward, this.compact = false});

  final VoidCallback? onBack;
  final VoidCallback? onForward;

  /// Icon-only buttons side by side (desktop top bar, with tooltips);
  /// otherwise labelled buttons at the two ends of the row (phone strip).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final back = _HistoryButton(
      key: const ValueKey('history-back'),
      label: l10n.navHistoryBack,
      icon: Icons.arrow_back_rounded,
      onPressed: onBack,
      compact: compact,
    );
    final forward = _HistoryButton(
      key: const ValueKey('history-forward'),
      label: l10n.navHistoryForward,
      icon: Icons.arrow_forward_rounded,
      onPressed: onForward,
      compact: compact,
      iconAtEnd: true,
    );
    if (compact) return Row(mainAxisSize: MainAxisSize.min, children: [back, const SizedBox(width: 8), forward]);
    // At the two ends; on a very narrow screen with large text each button
    // may shrink (its word scales down) instead of overflowing.
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Flexible(child: back), const SizedBox(width: 16), Flexible(child: forward)],
    );
  }
}

class _HistoryButton extends StatelessWidget {
  const _HistoryButton({super.key, required this.label, required this.icon, required this.onPressed, required this.compact, this.iconAtEnd = false});

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool compact;

  /// Forward puts its arrow after the word ("Forward →"), Back before it.
  final bool iconAtEnd;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final arrow = Chawli3DIcon(icon, size: compact ? 22 : 20);
    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(compact ? const Size(44, 40) : const Size(108, 40)),
      fixedSize: compact ? const WidgetStatePropertyAll(Size(44, 40)) : null,
      padding: WidgetStatePropertyAll(
        compact
            ? EdgeInsets.zero
            : iconAtEnd
            ? const EdgeInsetsDirectional.fromSTEB(18, 8, 12, 8)
            : const EdgeInsetsDirectional.fromSTEB(12, 8, 18, 8),
      ),
      // Raised while available, flat (no shadow) while dimmed, lower while held.
      elevation: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? 0
            : states.contains(WidgetState.pressed)
            ? ChawliDesign.elevation(1)
            : ChawliDesign.elevation(5),
      ),
      tapTargetSize: MaterialTapTargetSize.padded,
    );
    final Widget button = compact
        ? OutlinedButton(onPressed: onPressed, style: style, child: arrow)
        : OutlinedButton.icon(
            onPressed: onPressed,
            style: style,
            icon: arrow,
            iconAlignment: iconAtEnd ? IconAlignment.end : IconAlignment.start,
            label: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1)),
          );
    // Same size either way: only the opacity changes, so nothing shifts.
    final dimmed = AnimatedOpacity(opacity: enabled ? 1 : 0.42, duration: const Duration(milliseconds: 160), child: button);
    // Icon-only buttons are named by their tooltip (also the screen-reader label).
    return compact ? Tooltip(message: label, child: dimmed) : dimmed;
  }
}

/// Phone layout: Back and Forward at the two ends of a slim row just above
/// the bottom navigation, on every page including Home (the phone top bar
/// has no room left, and Home draws the measured reference header; the
/// bottom is also within thumb reach). The app shell leaves it out while the
/// keyboard is open, like the bottom navigation it sits on.
class HistoryStrip extends StatelessWidget {
  const HistoryStrip({super.key, required this.onBack, required this.onForward});

  final VoidCallback? onBack;
  final VoidCallback? onForward;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 2),
      child: HistoryButtons(onBack: onBack, onForward: onForward),
    );
  }
}

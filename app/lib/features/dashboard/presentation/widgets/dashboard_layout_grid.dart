import 'package:flutter/material.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/l10n/l10n_context.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/auth/auth_controller.dart';
import '../../../../core/auth/auth_models.dart';
import '../../../../core/dashboard_layout/dashboard_layout_controller.dart';
import '../../../../core/dashboard_layout/dashboard_layout_models.dart';
import '../../../../core/dashboard_layout/dashboard_widget_registry.dart';
import '../../../../core/feature_flags/feature_flags.dart';
import '../../../../core/workspace/workspace_models.dart';

/// Dashboard widget id -> the Feature Flag key that must be enabled to show
/// it (Super Admin Console) — mirrors sidebarNavItems'/the router's
/// featureFlag wiring for the matching standalone screens.
const _widgetFeatureFlags = {
  'weather': 'weather',
  'agriculture': 'crops',
  'milk_record': 'milk_records',
  'inventory': 'inventory',
};

const _wideBreakpoint = 900.0;

/// Drag/resize/hide customizable dashboard. Long-press any widget (500ms —
/// Flutter's default `onLongPress` delay) to enter Edit Mode: drag handle +
/// shake animation + a 3-dot menu appear on every widget, normal taps stop
/// working, and a toolbar with Done/Reset/Hide-Show (and, for OWNER, Set as
/// Default) appears above the grid. Every drag-end, resize, and hide/show
/// change is saved immediately; the exact same layout opens again next
/// login because it's read from the backend, not local storage.
class DashboardLayoutGrid extends ConsumerWidget {
  const DashboardLayoutGrid({super.key, required this.workspace});
  final Workspace workspace;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final layoutAsync = ref.watch(dashboardLayoutControllerProvider);
    final editMode = ref.watch(dashboardEditModeProvider);

    return layoutAsync.when(
      loading: () => const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator())),
      error: (error, _) => Padding(padding: const EdgeInsets.all(16), child: Text(context.l10n.couldNotLoadLayout)),
      data: (allItems) {
        // A Super Admin-disabled flag hides the widget outright, even in
        // Edit Mode — unlike a user's own hide/show, which is reversible.
        final items = allItems.where((i) {
          final flagKey = _widgetFeatureFlags[i.widgetId];
          return flagKey == null || isFeatureEnabled(ref, flagKey);
        }).toList();
        final fullWidth = items.where((i) => i.size == 'FULL_WIDTH' && (editMode || i.isVisible)).toList()
          ..sort((a, b) => a.positionOrder.compareTo(b.positionOrder));
        final columned = items.where((i) => i.size != 'FULL_WIDTH').toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (editMode) _EditModeToolbar(workspace: workspace),
            if (editMode) const SizedBox(height: 12),
            for (var i = 0; i < fullWidth.length; i++) ...[
              _DropGap(items: fullWidth, slotColumn: -1, index: i, editMode: editMode),
              _WidgetSlot(item: fullWidth[i], editMode: editMode, workspace: workspace),
            ],
            _DropGap(items: fullWidth, slotColumn: -1, index: fullWidth.length, editMode: editMode),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth <= _wideBreakpoint) {
                  final merged = [...columned]
                    ..sort((a, b) => a.column != b.column ? a.column.compareTo(b.column) : a.positionOrder.compareTo(b.positionOrder));
                  return _ColumnList(allInColumn: merged, column: 0, mergedForMobile: true, editMode: editMode, workspace: workspace);
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _ColumnList(allInColumn: columnItems(columned, 0), column: 0, mergedForMobile: false, editMode: editMode, workspace: workspace)),
                    const SizedBox(width: 16),
                    Expanded(child: _ColumnList(allInColumn: columnItems(columned, 1), column: 1, mergedForMobile: false, editMode: editMode, workspace: workspace)),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _EditModeToolbar extends ConsumerWidget {
  const _EditModeToolbar({required this.workspace});
  final Workspace workspace;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final l10n = context.l10n;
    final isOwner = workspace.myRole == 'OWNER';
    return Material(
      color: Theme.of(context).colorScheme.primaryContainer,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          runSpacing: 4,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.open_with_rounded, size: 18, color: Theme.of(context).colorScheme.onPrimaryContainer),
                const SizedBox(width: 8),
                Flexible(child: Text(l10n.dbCustomizeHint, style: TextStyle(color: Theme.of(context).colorScheme.onPrimaryContainer))),
              ],
            ),
            const SizedBox(width: 8),
            TextButton.icon(
              onPressed: () => showDialog<void>(context: context, builder: (_) => const _HideShowDialog()),
              icon: const Icon(Icons.visibility_rounded),
              label: Text(l10n.layoutHideShow),
            ),
            TextButton.icon(
              onPressed: () => ref.read(dashboardLayoutControllerProvider.notifier).reset(),
              icon: const Icon(Icons.restore_rounded),
              label: Text(l10n.layoutReset),
            ),
            if (isOwner && authState is AuthAuthenticated)
              TextButton.icon(
                onPressed: () async {
                  await ref.read(dashboardLayoutControllerProvider.notifier).setAsWorkspaceDefault();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.layoutSavedDefault)));
                  }
                },
                icon: const Icon(Icons.policy_rounded),
                label: Text(l10n.layoutSetDefault),
              ),
            FilledButton(onPressed: () => ref.read(dashboardEditModeProvider.notifier).exit(), child: Text(l10n.done)),
          ],
        ),
      ),
    );
  }
}

class _HideShowDialog extends ConsumerWidget {
  const _HideShowDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final layoutAsync = ref.watch(dashboardLayoutControllerProvider);
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.layoutHideShowTitle),
      content: SizedBox(
        width: 360,
        child: layoutAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Text(l10n.couldNotLoadWidgets),
          data: (items) {
            final sorted = [...items]..sort((a, b) => dashboardWidgetTitle(l10n, a.widgetId).compareTo(dashboardWidgetTitle(l10n, b.widgetId)));
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final item in sorted)
                    CheckboxListTile(
                      value: item.isVisible,
                      title: Text(dashboardWidgetTitle(l10n, item.widgetId)),
                      onChanged: (value) => ref.read(dashboardLayoutControllerProvider.notifier).setVisible(item.widgetId, value ?? true),
                    ),
                ],
              ),
            );
          },
        ),
      ),
      actions: [FilledButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.close))],
    );
  }
}

/// Renders one column's widgets with a drop-gap before each item and one
/// trailing gap, so a drag can land above, between, or below any item —
/// the mechanism behind "other widgets auto-shift." [mergedForMobile] means
/// [allInColumn] actually interleaves both real columns (for the 1-column
/// phone layout); a drop still assigns the dragged widget to whichever real
/// column the drop slot's neighboring item belongs to, preserving the
/// desktop 2-column arrangement for when the window widens again.
class _ColumnList extends ConsumerWidget {
  const _ColumnList({required this.allInColumn, required this.column, required this.mergedForMobile, required this.editMode, required this.workspace});
  final List<DashboardLayoutItem> allInColumn;
  final int column;
  final bool mergedForMobile;
  final bool editMode;
  final Workspace workspace;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = editMode ? allInColumn : allInColumn.where((i) => i.isVisible).toList();
    return Column(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          _DropGap(items: items, slotColumn: mergedForMobile ? -2 : column, index: i, editMode: editMode),
          _WidgetSlot(item: items[i], editMode: editMode, workspace: workspace),
        ],
        _DropGap(items: items, slotColumn: mergedForMobile ? -2 : column, index: items.length, editMode: editMode),
      ],
    );
  }
}

/// A thin drop target between widgets. `slotColumn == -1` is the full-width
/// section; `-2` means "use the neighboring item's own column" (mobile
/// merged list); otherwise it's a real column index.
class _DropGap extends ConsumerStatefulWidget {
  const _DropGap({required this.items, required this.slotColumn, required this.index, required this.editMode});
  final List<DashboardLayoutItem> items;
  final int slotColumn;
  final int index;
  final bool editMode;

  @override
  ConsumerState<_DropGap> createState() => _DropGapState();
}

class _DropGapState extends ConsumerState<_DropGap> {
  bool _hovering = false;

  int _resolveColumn() {
    if (widget.slotColumn != -2) return widget.slotColumn;
    final neighbor = widget.index < widget.items.length ? widget.items[widget.index] : (widget.items.isNotEmpty ? widget.items.last : null);
    return neighbor?.column ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.editMode) return const SizedBox(height: 8);
    return DragTarget<String>(
      onWillAcceptWithDetails: (details) {
        setState(() => _hovering = true);
        return true;
      },
      onLeave: (_) => setState(() => _hovering = false),
      onAcceptWithDetails: (details) {
        setState(() => _hovering = false);
        final notifier = ref.read(dashboardLayoutControllerProvider.notifier);
        if (widget.slotColumn == -1) {
          notifier.moveFullWidth(details.data, widget.index);
        } else {
          notifier.moveWidget(details.data, _resolveColumn(), widget.index);
        }
      },
      builder: (context, candidate, rejected) => AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: _hovering ? 48 : 10,
        margin: const EdgeInsets.symmetric(vertical: 2),
        decoration: _hovering
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Theme.of(context).colorScheme.primary, width: 2),
              )
            : null,
      ),
    );
  }
}

String _sizeLabel(AppLocalizations l, String size) => switch (size) {
  'SMALL' => l.sizeSmall,
  'MEDIUM' => l.sizeMedium,
  'LARGE' => l.sizeLarge,
  'FULL_WIDTH' => l.sizeFullWidth,
  _ => size.replaceAll('_', ' '),
};

class _WidgetSlot extends ConsumerStatefulWidget {
  const _WidgetSlot({required this.item, required this.editMode, required this.workspace});
  final DashboardLayoutItem item;
  final bool editMode;
  final Workspace workspace;

  @override
  ConsumerState<_WidgetSlot> createState() => _WidgetSlotState();
}

class _WidgetSlotState extends ConsumerState<_WidgetSlot> with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 160));
  bool _dragging = false;

  @override
  void didUpdateWidget(_WidgetSlot old) {
    super.didUpdateWidget(old);
    if (widget.editMode && !_shake.isAnimating) {
      _shake.repeat(reverse: true);
    } else if (!widget.editMode && _shake.isAnimating) {
      _shake.stop();
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.editMode) _shake.repeat(reverse: true);
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final def = dashboardWidgetById[widget.item.widgetId];
    if (def == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final defTitle = dashboardWidgetTitle(l10n, def.id);
    final content = def.builder(ref, widget.workspace);

    Widget card = Opacity(
      opacity: widget.item.isVisible ? 1 : 0.35,
      child: widget.item.size == 'SMALL'
          ? ConstrainedBox(constraints: const BoxConstraints(maxHeight: 220), child: ClipRect(child: content))
          : content,
    );

    if (!widget.editMode) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: GestureDetector(onLongPress: () => ref.read(dashboardEditModeProvider.notifier).enter(), child: card),
      );
    }

    card = IgnorePointer(child: card);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AnimatedBuilder(
        animation: _shake,
        builder: (context, child) => Transform.rotate(angle: (_shake.value - 0.5) * 0.015, child: child),
        child: AnimatedScale(
          scale: _dragging ? 1.04 : 1.0,
          duration: const Duration(milliseconds: 150),
          child: Opacity(
            opacity: _dragging ? 0.6 : 1.0,
            child: Stack(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: Theme.of(context).colorScheme.outlineVariant, width: 1.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: card,
                ),
                Positioned(
                  right: 4,
                  top: 4,
                  child: Row(
                    children: [
                      PopupMenuButton<String>(
                        tooltip: l10n.layoutOptions(defTitle),
                        icon: const Icon(Icons.more_vert_rounded),
                        onSelected: (value) {
                          if (value == 'hide') {
                            ref.read(dashboardLayoutControllerProvider.notifier).setVisible(widget.item.widgetId, false);
                          } else if (dashboardWidgetSizes.contains(value)) {
                            ref.read(dashboardLayoutControllerProvider.notifier).setSize(widget.item.widgetId, value);
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(enabled: false, child: Text(l10n.layoutResize, style: const TextStyle(fontWeight: FontWeight.w600))),
                          for (final size in dashboardWidgetSizes) PopupMenuItem(value: size, child: Text(_sizeLabel(l10n, size))),
                          const PopupMenuDivider(),
                          PopupMenuItem(value: 'hide', child: Text(l10n.layoutHide)),
                        ],
                      ),
                      Draggable<String>(
                        data: widget.item.widgetId,
                        onDragStarted: () => setState(() => _dragging = true),
                        onDragEnd: (_) => setState(() => _dragging = false),
                        feedback: Material(
                          color: Colors.transparent,
                          child: Opacity(
                            opacity: 0.85,
                            child: SizedBox(
                              width: 280,
                              child: Card(
                                elevation: 8,
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(children: [Icon(def.icon), const SizedBox(width: 8), Text(defTitle)]),
                                ),
                              ),
                            ),
                          ),
                        ),
                        child: const Padding(padding: EdgeInsets.all(8), child: Icon(Icons.drag_indicator_rounded)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../accounting/accounting_controller.dart';
import '../auth/auth_controller.dart';
import 'dashboard_layout_models.dart';
import 'dashboard_layout_repository.dart';
import 'dashboard_widget_registry.dart';

final dashboardLayoutRepositoryProvider = Provider<DashboardLayoutRepository>(
  (ref) => DashboardLayoutRepository(ref.watch(apiClientProvider)),
);

/// Whether the dashboard is in drag/resize/hide "Edit Mode" right now.
final dashboardEditModeProvider = NotifierProvider<DashboardEditModeController, bool>(DashboardEditModeController.new);

class DashboardEditModeController extends Notifier<bool> {
  @override
  bool build() => false;

  void enter() => state = true;
  void exit() => state = false;
}

/// The signed-in user's dashboard layout for the current workspace — their
/// own saved order/columns/sizes/visibility, resolved against their role.
/// Every mutation here both updates local state immediately (so drag feels
/// instant) and persists to the backend, per the "auto-save on every drag
/// end" requirement.
final dashboardLayoutControllerProvider = AsyncNotifierProvider<DashboardLayoutController, List<DashboardLayoutItem>>(
  DashboardLayoutController.new,
);

class DashboardLayoutController extends AsyncNotifier<List<DashboardLayoutItem>> {
  @override
  Future<List<DashboardLayoutItem>> build() {
    final workspaceId = requireWorkspaceId(ref);
    return ref.read(dashboardLayoutRepositoryProvider).getLayout(workspaceId);
  }

  List<DashboardLayoutItem> get _current => state.value ?? const [];

  Future<void> _persist(List<DashboardLayoutItem> next) async {
    state = AsyncData(next);
    final workspaceId = requireWorkspaceId(ref);
    final saved = await ref.read(dashboardLayoutRepositoryProvider).saveLayout(workspaceId, next);
    state = AsyncData(saved);
  }

  /// Moves [widgetId] into [column] at [targetIndex] among that column's
  /// non-full-width items. Dropping a currently-Full-Width widget into a
  /// column demotes it to MEDIUM — a column slot and the full-width strip
  /// are mutually exclusive, so a drag between them has to resize, not just
  /// reposition (promotion back to Full Width stays a 3-dot-menu action —
  /// there's no drag target for "become full width").
  Future<void> moveWidget(String widgetId, int column, int targetIndex) async {
    final items = [..._current];
    final moving = items.firstWhere((i) => i.widgetId == widgetId);
    items.remove(moving);

    final columnItems = items.where((i) => i.column == column && i.size != 'FULL_WIDTH').toList()
      ..sort((a, b) => a.positionOrder.compareTo(b.positionOrder));
    final insertAt = targetIndex.clamp(0, columnItems.length);
    final demoted = moving.size == 'FULL_WIDTH' ? moving.copyWith(column: column, size: 'MEDIUM') : moving.copyWith(column: column);
    columnItems.insert(insertAt, demoted);

    final others = items.where((i) => i.column != column || i.size == 'FULL_WIDTH').toList();
    final renumbered = [for (var i = 0; i < columnItems.length; i++) columnItems[i].copyWith(positionOrder: i)];
    await _persist([...others, ...renumbered]);
  }

  /// Reorders within the full-width strip only (every Full-Width widget,
  /// regardless of its stored `column`).
  Future<void> moveFullWidth(String widgetId, int targetIndex) async {
    final items = [..._current];
    final moving = items.firstWhere((i) => i.widgetId == widgetId);
    items.remove(moving);

    final fullWidthItems = items.where((i) => i.size == 'FULL_WIDTH').toList()..sort((a, b) => a.positionOrder.compareTo(b.positionOrder));
    final insertAt = targetIndex.clamp(0, fullWidthItems.length);
    fullWidthItems.insert(insertAt, moving.copyWith(size: 'FULL_WIDTH'));

    final others = items.where((i) => i.size != 'FULL_WIDTH').toList();
    final renumbered = [for (var i = 0; i < fullWidthItems.length; i++) fullWidthItems[i].copyWith(positionOrder: i)];
    await _persist([...others, ...renumbered]);
  }

  Future<void> setSize(String widgetId, String size) async {
    final items = [for (final i in _current) i.widgetId == widgetId ? i.copyWith(size: size) : i];
    await _persist(items);
  }

  Future<void> setVisible(String widgetId, bool visible) async {
    final items = [for (final i in _current) i.widgetId == widgetId ? i.copyWith(isVisible: visible) : i];
    await _persist(items);
  }

  Future<void> reset() async {
    final workspaceId = requireWorkspaceId(ref);
    state = const AsyncLoading();
    final reset = await ref.read(dashboardLayoutRepositoryProvider).resetLayout(workspaceId);
    state = AsyncData(reset);
  }

  /// OWNER only — the backend re-rejects this for anyone else regardless.
  Future<void> setAsWorkspaceDefault() async {
    final workspaceId = requireWorkspaceId(ref);
    await ref.read(dashboardLayoutRepositoryProvider).setWorkspaceDefault(workspaceId, _current);
  }
}

/// [column]'s items, sorted, including hidden ones (the Edit Mode grid shows
/// hidden widgets dimmed so they can still be dragged/unhidden in place) —
/// outside Edit Mode, callers should filter `isVisible` themselves.
List<DashboardLayoutItem> columnItems(List<DashboardLayoutItem> all, int column) {
  final items = all.where((i) => i.column == column && dashboardWidgetById.containsKey(i.widgetId)).toList();
  items.sort((a, b) => a.positionOrder.compareTo(b.positionOrder));
  return items;
}

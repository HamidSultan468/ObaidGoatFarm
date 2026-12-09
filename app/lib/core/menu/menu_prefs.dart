import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/secure_storage_provider.dart';

const _orderKey = 'menu_order';
const _hiddenKey = 'menu_hidden';

/// Pages that can never be hidden, so the owner cannot lock themselves out.
const alwaysVisibleRoutes = {'/dashboard', '/settings'};

/// The user's own arrangement of the side menu: the order of the pages and
/// which ones are hidden. Saved on this device. An unknown / new page simply
/// appears at its built-in position, so adding a page never needs a reset.
class MenuPrefs {
  const MenuPrefs({this.order = const [], this.hidden = const {}});
  final List<String> order;
  final Set<String> hidden;

  /// [routes] arrive in the built-in order; returns them as the user arranged them.
  List<T> arrange<T>(List<T> items, String Function(T) routeOf) {
    final rank = {for (var i = 0; i < order.length; i++) order[i]: i};
    final indexed = [for (var i = 0; i < items.length; i++) (i, items[i])];
    indexed.sort((a, b) {
      final ra = rank[routeOf(a.$2)];
      final rb = rank[routeOf(b.$2)];
      if (ra != null && rb != null) return ra.compareTo(rb);
      if (ra != null) return -1;
      if (rb != null) return 1;
      return a.$1.compareTo(b.$1);
    });
    return [for (final e in indexed) e.$2];
  }

  bool isHidden(String route) => hidden.contains(route) && !alwaysVisibleRoutes.contains(route);
}

final menuPrefsProvider = NotifierProvider<MenuPrefsController, MenuPrefs>(MenuPrefsController.new);

class MenuPrefsController extends Notifier<MenuPrefs> {
  @override
  MenuPrefs build() {
    _load();
    return const MenuPrefs();
  }

  Future<void> _load() async {
    final storage = ref.read(secureStorageProvider);
    final order = await storage.read(_orderKey);
    final hidden = await storage.read(_hiddenKey);
    state = MenuPrefs(
      order: (order ?? '').split(',').where((e) => e.isNotEmpty).toList(),
      hidden: (hidden ?? '').split(',').where((e) => e.isNotEmpty).toSet(),
    );
  }

  void _save() {
    final storage = ref.read(secureStorageProvider);
    storage.write(_orderKey, state.order.join(','));
    storage.write(_hiddenKey, state.hidden.join(','));
  }

  /// [routes] is the full list in its current on-screen order.
  void setOrder(List<String> routes) {
    state = MenuPrefs(order: routes, hidden: state.hidden);
    _save();
  }

  void setHidden(String route, bool hidden) {
    if (alwaysVisibleRoutes.contains(route)) return;
    final next = {...state.hidden};
    hidden ? next.add(route) : next.remove(route);
    state = MenuPrefs(order: state.order, hidden: next);
    _save();
  }

  void reset() {
    state = const MenuPrefs();
    _save();
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/secure_storage_provider.dart';

/// Reads a saved UI setting; a storage that cannot be read (no secure
/// storage on this device, a test without it) counts as "nothing saved", so
/// the built-in default is used instead of an error.
Future<String?> readSavedSetting(Ref ref, String key) async {
  try {
    return await ref.read(secureStorageProvider).read(key);
  } on Object {
    return null;
  }
}

/// Saves a UI setting; when the storage cannot be written the change still
/// applies for this session (it is just not kept), never an error.
Future<void> saveSetting(Ref ref, String key, String value) async {
  try {
    await ref.read(secureStorageProvider).write(key, value);
  } on Object {
    // Not persisted; the in-memory setting stays.
  }
}

const touchMoveTabsStorageKey = 'touch_move_tabs';
const navTabOrderStorageKey = 'nav_tab_order';

/// The routes of the bottom navigation tabs in their built-in order.
const bottomNavRoutes = ['/dashboard', '/goat-farm', '/ai-assistant', '/notifications', '/settings'];

/// [items] in the user's saved [order] (by key). Keys missing from [order]
/// (a new tab, a reset) keep their built-in position after the saved ones,
/// and saved keys that no longer exist are ignored, so adding or removing a
/// tab never needs a reset.
List<T> arrangeByOrder<T>(List<T> items, String Function(T) keyOf, List<String> order) {
  final rank = {for (var i = 0; i < order.length; i++) order[i]: i};
  final indexed = [for (var i = 0; i < items.length; i++) (i, items[i])];
  indexed.sort((a, b) {
    final ra = rank[keyOf(a.$2)];
    final rb = rank[keyOf(b.$2)];
    if (ra != null && rb != null) return ra.compareTo(rb);
    if (ra != null) return -1;
    if (rb != null) return 1;
    return a.$1.compareTo(b.$1);
  });
  return [for (final e in indexed) e.$2];
}

/// [keys] with [moved] taken out and put where [target] is (dragging one tab
/// onto another). Unknown keys leave the list unchanged.
List<String> moveKey(List<String> keys, String moved, String target) {
  final from = keys.indexOf(moved);
  final to = keys.indexOf(target);
  if (from < 0 || to < 0 || from == to) return keys;
  final next = [...keys]..removeAt(from);
  next.insert(to, moved);
  return next;
}

/// Settings → Touch to move tabs. When on, a long press picks up a bottom
/// navigation tab or a Home tile and dropping it on another moves it there.
/// Off by default, so a long press never rearranges anything by accident.
final touchMoveTabsProvider = NotifierProvider<TouchMoveTabsController, bool>(TouchMoveTabsController.new);

class TouchMoveTabsController extends Notifier<bool> {
  @override
  bool build() {
    _load();
    return false;
  }

  Future<void> _load() async {
    final saved = await readSavedSetting(ref, touchMoveTabsStorageKey);
    if (saved != null && ref.mounted) state = saved == '1';
  }

  void set(bool enabled) {
    state = enabled;
    saveSetting(ref, touchMoveTabsStorageKey, enabled ? '1' : '0');
  }
}

/// The user's order of the bottom navigation tabs (routes), saved on this
/// device; empty = the built-in order.
final navTabOrderProvider = NotifierProvider<NavTabOrderController, List<String>>(NavTabOrderController.new);

class NavTabOrderController extends Notifier<List<String>> {
  @override
  List<String> build() {
    _load();
    return const [];
  }

  Future<void> _load() async {
    final saved = await readSavedSetting(ref, navTabOrderStorageKey);
    if (saved == null || !ref.mounted) return;
    state = saved.split(',').where(bottomNavRoutes.contains).toList();
  }

  /// The tabs in their current on-screen order.
  List<String> get arranged => arrangeByOrder(bottomNavRoutes, (r) => r, state);

  void setOrder(List<String> routes) {
    state = [...routes];
    saveSetting(ref, navTabOrderStorageKey, state.join(','));
  }

  /// Drag-and-drop: puts [moved] where [target] is.
  void move(String moved, String target) => setOrder(moveKey(arranged, moved, target));

  void reset() => setOrder(const []);
}

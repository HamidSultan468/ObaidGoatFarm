import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/chawli_palette.dart';
import 'tab_layout.dart';

const homeLayoutStorageKey = 'home_layout';

/// The Home tiles (one per app tab) in their built-in order: the approved
/// reference layout, two rows of three. None of them starts selected.
const homeTileRoutes = ['/goat-farm', '/crops', '/household', '/staff', '/calculator', '/whatsapp'];

/// Width of a Home tile in sixths of a row: small = a third (three per row,
/// the reference), medium = a half, large = the whole row.
enum HomeTileSize {
  small(2),
  medium(3),
  large(6);

  const HomeTileSize(this.units);
  final int units;
}

/// Lettering of the Home tiles: the reference (condensed sans) or one of the
/// fonts bundled with the app. No new font files.
enum HomeTileFont {
  reference(null),
  poppins('Poppins'),
  playfair('PlayfairDisplay');

  const HomeTileFont(this.family);

  /// Null = the reference lettering.
  final String? family;
}

/// Text sizes offered for the tile labels (1.0 = the reference size).
const homeFontScales = [0.85, 1.0, 1.15, 1.3];

/// The user's arrangement of the Home tiles, saved on this device: their
/// order, each tile's size and colour, and the label font and size.
@immutable
class HomeLayout {
  const HomeLayout({this.order = const [], this.sizes = const {}, this.accents = const {}, this.fontScale = 1.0, this.font = HomeTileFont.reference});

  static const defaults = HomeLayout();

  final List<String> order;
  final Map<String, HomeTileSize> sizes;
  final Map<String, ChawliAccent> accents;
  final double fontScale;
  final HomeTileFont font;

  HomeTileSize sizeOf(String route) => sizes[route] ?? HomeTileSize.small;
  ChawliAccent accentOf(String route) => accents[route] ?? ChawliAccent.gold;

  /// [routes] (built-in order) in the user's order.
  List<String> arrange(List<String> routes) => arrangeByOrder(routes, (r) => r, order);

  bool get isDefault => this == defaults;

  /// [routes] (already arranged) split into rows of six units; a tile that
  /// does not fit in the current row starts the next one. With every tile
  /// small this gives the reference two rows of three.
  List<List<String>> rows(List<String> routes) {
    final result = <List<String>>[];
    var row = <String>[];
    var used = 0;
    for (final route in routes) {
      final units = sizeOf(route).units;
      if (used + units > 6 && row.isNotEmpty) {
        result.add(row);
        row = [];
        used = 0;
      }
      row.add(route);
      used += units;
    }
    if (row.isNotEmpty) result.add(row);
    return result;
  }

  HomeLayout copyWith({List<String>? order, Map<String, HomeTileSize>? sizes, Map<String, ChawliAccent>? accents, double? fontScale, HomeTileFont? font}) => HomeLayout(
    order: order ?? this.order,
    sizes: sizes ?? this.sizes,
    accents: accents ?? this.accents,
    fontScale: fontScale ?? this.fontScale,
    font: font ?? this.font,
  );

  String encode() => jsonEncode({
    'order': order,
    'sizes': {for (final e in sizes.entries) e.key: e.value.name},
    'accents': {for (final e in accents.entries) e.key: e.value.name},
    'fontScale': fontScale,
    'font': font.name,
  });

  /// Reads a saved layout; anything unreadable or unknown falls back to the
  /// default for that part, never an error.
  static HomeLayout decode(String? raw) {
    if (raw == null || raw.isEmpty) return defaults;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      T? byName<T extends Enum>(List<T> values, Object? name) => values.where((v) => v.name == name).firstOrNull;
      final sizes = <String, HomeTileSize>{};
      for (final e in ((json['sizes'] as Map?) ?? const {}).entries) {
        final size = byName(HomeTileSize.values, e.value);
        if (size != null) sizes['${e.key}'] = size;
      }
      final accents = <String, ChawliAccent>{};
      for (final e in ((json['accents'] as Map?) ?? const {}).entries) {
        final accent = byName(ChawliAccent.values, e.value);
        if (accent != null) accents['${e.key}'] = accent;
      }
      final scale = (json['fontScale'] as num?)?.toDouble() ?? 1.0;
      return HomeLayout(
        order: [for (final r in (json['order'] as List?) ?? const []) '$r'],
        sizes: sizes,
        accents: accents,
        fontScale: homeFontScales.contains(scale) ? scale : 1.0,
        font: byName(HomeTileFont.values, json['font']) ?? HomeTileFont.reference,
      );
    } on Object {
      return defaults;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is HomeLayout && listEquals(other.order, order) && mapEquals(other.sizes, sizes) && mapEquals(other.accents, accents) && other.fontScale == fontScale && other.font == font;

  @override
  int get hashCode => Object.hash(Object.hashAll(order), Object.hashAllUnordered(sizes.entries.map((e) => '${e.key}=${e.value.name}')), Object.hashAllUnordered(accents.entries.map((e) => '${e.key}=${e.value.name}')), fontScale, font);
}

final homeLayoutProvider = NotifierProvider<HomeLayoutController, HomeLayout>(HomeLayoutController.new);

class HomeLayoutController extends Notifier<HomeLayout> {
  @override
  HomeLayout build() {
    _load();
    return HomeLayout.defaults;
  }

  Future<void> _load() async {
    final saved = await readSavedSetting(ref, homeLayoutStorageKey);
    if (saved != null && ref.mounted) state = HomeLayout.decode(saved);
  }

  void _set(HomeLayout next) {
    state = next;
    saveSetting(ref, homeLayoutStorageKey, next.encode());
  }

  /// The tiles in their current order.
  List<String> get arranged => state.arrange(homeTileRoutes);

  void setOrder(List<String> routes) => _set(state.copyWith(order: [...routes]));

  /// Drag-and-drop: puts [moved] where [target] is.
  void move(String moved, String target) => setOrder(moveKey(arranged, moved, target));

  void setSize(String route, HomeTileSize size) => _set(state.copyWith(sizes: {...state.sizes, route: size}));

  void setAccent(String route, ChawliAccent accent) => _set(state.copyWith(accents: {...state.accents, route: accent}));

  void setFontScale(double scale) => _set(state.copyWith(fontScale: scale));

  void setFont(HomeTileFont font) => _set(state.copyWith(font: font));

  void reset() => _set(HomeLayout.defaults);
}

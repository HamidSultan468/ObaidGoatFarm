import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../layout/tab_layout.dart' show readSavedSetting, saveSetting;
import 'chawli_theme.dart';
import '../admin/platform_admin.dart' show AppConfig, platformThemeProvider;

const appearanceStorageKey = 'appearance';

/// Typefaces offered in Settings -> Fonts. All are bundled or system fonts
/// (no new font files); Urdu text always falls back to the device's Urdu font.
enum ChawliFont { poppins, playfair, system }

extension ChawliFontFamily on ChawliFont {
  /// Family name used in TextStyles.
  String get family => switch (this) {
    ChawliFont.poppins => 'Poppins',
    ChawliFont.playfair => 'PlayfairDisplay',
    ChawliFont.system => 'Roboto',
  };
}

/// Everything the user chose about how the app looks (Settings -> Themes,
/// Designs, Fonts, Day / Night). Saved on this device as one short string.
@immutable
class Appearance {
  const Appearance({
    this.variant = ChawliThemeVariant.emerald,
    this.dayNight = ChawliDayNight.night,
    this.depth = ChawliDepth.relief,
    this.texture = true,
    this.font = ChawliFont.poppins,
  });

  /// The approved design: emerald leather, Night, full 3D relief, leather
  /// texture, Poppins.
  static const defaults = Appearance();

  final ChawliThemeVariant variant;
  final ChawliDayNight dayNight;
  final ChawliDepth depth;
  final bool texture;
  final ChawliFont font;

  bool get isDay => dayNight == ChawliDayNight.day;

  ChawliPalette get palette => ChawliPalette.of(variant, dayNight);

  Appearance copyWith({ChawliThemeVariant? variant, ChawliDayNight? dayNight, ChawliDepth? depth, bool? texture, ChawliFont? font}) => Appearance(
    variant: variant ?? this.variant,
    dayNight: dayNight ?? this.dayNight,
    depth: depth ?? this.depth,
    texture: texture ?? this.texture,
    font: font ?? this.font,
  );

  String encode() => [variant.name, dayNight.name, depth.name, texture ? '1' : '0', font.name].join('|');

  /// Reads a saved string; unknown or missing parts fall back to the default,
  /// so an older or damaged value never breaks the app.
  static Appearance decode(String? value) {
    if (value == null || value.isEmpty) return defaults;
    final parts = value.split('|');
    T pick<T extends Enum>(List<T> values, int index, T fallback) {
      if (index >= parts.length) return fallback;
      for (final v in values) {
        if (v.name == parts[index]) return v;
      }
      return fallback;
    }

    return Appearance(
      variant: pick(ChawliThemeVariant.values, 0, defaults.variant),
      dayNight: pick(ChawliDayNight.values, 1, defaults.dayNight),
      depth: pick(ChawliDepth.values, 2, defaults.depth),
      texture: parts.length > 3 ? parts[3] != '0' : defaults.texture,
      font: pick(ChawliFont.values, 4, defaults.font),
    );
  }

  /// Points the global design tokens at this appearance.
  void apply() {
    ChawliColors.use(palette);
    ChawliDesign.depth = depth;
    ChawliDesign.texture = texture;
    ChawliTheme.fontFamily = font.family;
  }

  @override
  bool operator ==(Object other) =>
      other is Appearance && other.variant == variant && other.dayNight == dayNight && other.depth == depth && other.texture == texture && other.font == font;

  @override
  int get hashCode => Object.hash(variant, dayNight, depth, texture, font);
}

/// The appearance read before the first frame (see main.dart), so a saved
/// Day mode or theme never flashes the default first. Tests leave it at the
/// default.
final initialAppearanceProvider = Provider<Appearance?>((ref) => null);

final appearanceProvider = NotifierProvider<AppearanceController, Appearance>(AppearanceController.new);

/// Remembers that the user picked a leather colour themselves (D082): only then
/// is the platform theme left alone (unless the Super Admin forces it).
const variantChosenStorageKey = 'appearance_variant_chosen';

class AppearanceController extends Notifier<Appearance> {
  /// What the user chose and what is saved; [state] is this with the platform theme applied.
  Appearance _own = Appearance.defaults;
  bool _variantChosen = false;
  AppConfig? _platform;

  @override
  Appearance build() {
    _platform = ref.read(platformThemeProvider);
    // The Super Admin's theme (D082) arrives after sign-in and can change later.
    ref.listen(platformThemeProvider, (_, next) {
      _platform = next;
      _refresh();
    });
    final initial = ref.read(initialAppearanceProvider);
    if (initial != null) {
      _own = initial;
      _loadChosen();
      final effective = _effective();
      effective.apply();
      return effective;
    }
    _loadSaved();
    Appearance.defaults.apply();
    return _effective();
  }

  Future<void> _loadSaved() async {
    final saved = Appearance.decode(await readSavedSetting(ref, appearanceStorageKey));
    _variantChosen = await readSavedSetting(ref, variantChosenStorageKey) == '1';
    if (!ref.mounted) return;
    _own = saved;
    _refresh();
  }

  Future<void> _loadChosen() async {
    final chosen = await readSavedSetting(ref, variantChosenStorageKey) == '1';
    if (!ref.mounted || chosen == _variantChosen) return;
    _variantChosen = chosen;
    _refresh();
  }

  /// The user's own appearance with the platform's leather colour where it applies.
  Appearance _effective() {
    final platform = ChawliThemeVariant.values.where((v) => v.name == _platform?.theme).firstOrNull;
    if (platform != null && ((_platform?.forceTheme ?? false) || !_variantChosen)) return _own.copyWith(variant: platform);
    return _own;
  }

  void _refresh() {
    final next = _effective();
    if (next == state) return;
    next.apply();
    state = next;
  }

  void _set(Appearance own, {bool save = true}) {
    _own = own;
    if (save) saveSetting(ref, appearanceStorageKey, own.encode());
    final next = _effective();
    next.apply();
    state = next;
  }

  void setVariant(ChawliThemeVariant variant) {
    _variantChosen = true;
    saveSetting(ref, variantChosenStorageKey, '1');
    _set(_own.copyWith(variant: variant));
  }

  void setDayNight(ChawliDayNight dayNight) => _set(_own.copyWith(dayNight: dayNight));
  void setDepth(ChawliDepth depth) => _set(_own.copyWith(depth: depth));
  void setTexture(bool texture) => _set(_own.copyWith(texture: texture));
  void setFont(ChawliFont font) => _set(_own.copyWith(font: font));

  /// Back to the approved design (Settings -> Designs -> Reset).
  void reset() {
    _variantChosen = false;
    saveSetting(ref, variantChosenStorageKey, '0');
    _set(Appearance.defaults);
  }
}

/// Rebuilds and repaints everything below it when the appearance changes.
/// Many widgets read [ChawliColors] directly (not through Theme.of), so a
/// theme change alone would leave them in the old colours. Widget state
/// (scroll positions, text fields, the route stack) is kept.
class AppearanceScope extends StatefulWidget {
  const AppearanceScope({super.key, required this.appearance, required this.child});

  final Appearance appearance;
  final Widget child;

  @override
  State<AppearanceScope> createState() => _AppearanceScopeState();
}

class _AppearanceScopeState extends State<AppearanceScope> {
  @override
  void didUpdateWidget(AppearanceScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.appearance != widget.appearance) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _refreshAll());
    }
  }

  void _refreshAll() {
    if (!mounted) return;
    void rebuild(Element element) {
      element.markNeedsBuild();
      element.visitChildren(rebuild);
    }

    (context as Element).visitChildren(rebuild);
    void repaint(RenderObject object) {
      object.markNeedsPaint();
      object.visitChildren(repaint);
    }

    final root = context.findRenderObject();
    if (root != null) repaint(root);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

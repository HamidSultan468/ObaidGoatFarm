import 'package:flutter/material.dart';

/// Leather family of the app: every theme keeps the 3D leather + metallic
/// gold design, only the leather tone changes.
enum ChawliThemeVariant { emerald, onyx, walnut }

/// Day = light parchment leather, Night = the dark leather of the approved
/// design (the default).
enum ChawliDayNight { night, day }

/// How strongly the 3D relief is drawn on every surface.
enum ChawliDepth { relief, soft, flat }

/// Metal colour of a dashboard element's text and icon.
enum ChawliAccent { gold, silver, copper, emerald }

/// Metallic gradients for raised lettering and 3D icons.
@immutable
class ChawliMetal {
  const ChawliMetal({
    required this.text,
    required this.textBase,
    required this.textShadows,
    required this.iconFace,
    required this.iconEdge,
    required this.bevelLight,
    required this.bevelDark,
    required this.dropShadow,
  });

  /// Top-to-bottom gradient of raised text (4 stops).
  final List<Color> text;

  /// Colour of the shadow copy drawn under raised text.
  final Color textBase;
  final List<Shadow> textShadows;

  /// Top-to-bottom gradient of a 3D icon face (4 stops).
  final List<Color> iconFace;
  final Color iconEdge;
  final Color bevelLight;
  final Color bevelDark;
  final Color dropShadow;
}

/// Every colour the app draws with. Screens never use colour literals; they
/// read these through [ChawliColors], so Day/Night and the leather themes
/// change the whole app at once.
@immutable
class ChawliPalette {
  const ChawliPalette({
    required this.variant,
    required this.dayNight,
    required this.bg,
    required this.cardHi,
    required this.cardMid,
    required this.cardLo,
    required this.field,
    required this.gold,
    required this.goldHi,
    required this.goldLo,
    required this.goldBorderOnGold,
    required this.goldFill,
    required this.onPrimary,
    required this.cream,
    required this.text,
    required this.muted,
    required this.onGold,
    required this.ok,
    required this.warn,
    required this.fail,
    required this.containerLowest,
    required this.containerHigh,
    required this.primaryContainer,
    required this.secondaryContainer,
    required this.tertiaryContainer,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.leatherPressedLo,
    required this.nav,
    required this.navDivider,
    required this.panel,
    required this.panelAlt,
    required this.tile,
    required this.search,
    required this.shadow,
    required this.shadowScale,
    required this.gloss,
    required this.homeText,
    required this.homeSubtitle,
    required this.homeTextShadow,
    required this.texture,
    required this.metals,
  });

  final ChawliThemeVariant variant;
  final ChawliDayNight dayNight;

  // Leather surfaces.
  final Color bg;
  final Color cardHi;
  final Color cardMid;
  final Color cardLo;
  final Color field;

  // Gold used as ink (text, icons, rims) on the leather.
  final Color gold;
  final Color goldHi;
  final Color goldLo;
  final Color goldBorderOnGold;

  /// Gold used as a fill under dark text (selected chips, checkboxes, the
  /// FAB): bright in both Day and Night so [onGold] text stays readable.
  final Color goldFill;

  /// Text on a [gold] ink fill (Material's onPrimary).
  final Color onPrimary;

  // Text roles.
  final Color cream;
  final Color text;
  final Color muted;
  final Color onGold;

  // Status only.
  final Color ok;
  final Color warn;
  final Color fail;

  // Material 3 container roles.
  final Color containerLowest;
  final Color containerHigh;
  final Color primaryContainer;
  final Color secondaryContainer;
  final Color tertiaryContainer;
  final Color errorContainer;
  final Color onErrorContainer;

  /// Darkest stop of a pressed leather button.
  final Color leatherPressedLo;

  /// Bottom navigation bar gradient (3 stops) and its dividers.
  final List<Color> nav;
  final Color navDivider;

  /// Home dashboard panel fills (3 stops each): notifications panel, bank
  /// panel, small tiles inside a panel, and the green search button.
  final List<Color> panel;
  final List<Color> panelAlt;
  final List<Color> tile;
  final List<Color> search;

  /// Base colour of drop shadows and how strong they are (1 = night).
  final Color shadow;
  final double shadowScale;

  /// Strength of the glossy highlight on raised surfaces (1 = night).
  final double gloss;

  /// Home dashboard text colours.
  final Color homeText;
  final Color homeSubtitle;
  final Color homeTextShadow;

  /// Tint applied to the leather photo texture; null keeps it as photographed.
  final ColorFilter? texture;

  final Map<ChawliAccent, ChawliMetal> metals;

  bool get isDay => dayNight == ChawliDayNight.day;
  Brightness get brightness => isDay ? Brightness.light : Brightness.dark;

  ChawliMetal metal([ChawliAccent accent = ChawliAccent.gold]) => metals[accent]!;

  /// A drop-shadow colour at [alpha] (night strength), scaled for this palette.
  Color shadowAt(double alpha) => shadow.withValues(alpha: (alpha * shadowScale).clamp(0, 1));

  static ChawliPalette of(ChawliThemeVariant variant, ChawliDayNight dayNight) =>
      dayNight == ChawliDayNight.night ? _night(variant) : _day(variant);
}

// --- Metals ---------------------------------------------------------------

const _nightShadows = [
  Shadow(color: Color(0xE6000000), offset: Offset(0, 2.5), blurRadius: 3),
  Shadow(color: Color(0x66000000), offset: Offset(0, 1), blurRadius: 1),
];
const _dayShadows = [
  Shadow(color: Color(0x99FFFFFF), offset: Offset(0, 1.2), blurRadius: 0.5),
  Shadow(color: Color(0x333B2A10), offset: Offset(0, 1.5), blurRadius: 2),
];

ChawliMetal _metalNight(List<Color> text, List<Color> face, Color edge, Color bevelLight, Color bevelDark) => ChawliMetal(
  text: text,
  textBase: const Color(0xFF3A2806),
  textShadows: _nightShadows,
  iconFace: face,
  iconEdge: edge,
  bevelLight: bevelLight,
  bevelDark: bevelDark,
  dropShadow: const Color(0xE6000000),
);

ChawliMetal _metalDay(List<Color> text, List<Color> face, Color edge, Color bevelDark) => ChawliMetal(
  text: text,
  textBase: const Color(0x00000000),
  textShadows: _dayShadows,
  iconFace: face,
  iconEdge: edge,
  bevelLight: const Color(0xFFFFFFFF),
  bevelDark: bevelDark,
  dropShadow: const Color(0x553B2A10),
);

final _nightMetals = <ChawliAccent, ChawliMetal>{
  ChawliAccent.gold: _metalNight(
    const [Color(0xFFFFF0BC), Color(0xFFF0CF78), Color(0xFFD4A947), Color(0xFFB08A2E)],
    const [Color(0xFFFFF4C8), Color(0xFFF3D585), Color(0xFFD9B45B), Color(0xFF9A7222)],
    const Color(0xFF5E420F),
    const Color(0xFFFFF7DA),
    const Color(0xFF7A5514),
  ),
  ChawliAccent.silver: _metalNight(
    const [Color(0xFFFFFFFF), Color(0xFFE4E7EB), Color(0xFFBCC1C7), Color(0xFF8E949B)],
    const [Color(0xFFFFFFFF), Color(0xFFE4E7EB), Color(0xFFB4BAC1), Color(0xFF7D838B)],
    const Color(0xFF3E4348),
    const Color(0xFFFFFFFF),
    const Color(0xFF5A6067),
  ),
  ChawliAccent.copper: _metalNight(
    const [Color(0xFFFFE0CC), Color(0xFFF2AE85), Color(0xFFD5814F), Color(0xFFA9592C)],
    const [Color(0xFFFFE6D6), Color(0xFFF2AE85), Color(0xFFD07A48), Color(0xFF94491F)],
    const Color(0xFF552A10),
    const Color(0xFFFFEFE4),
    const Color(0xFF7A3D18),
  ),
  ChawliAccent.emerald: _metalNight(
    const [Color(0xFFDCFFE8), Color(0xFFA2E8BA), Color(0xFF63C288), Color(0xFF348E59)],
    const [Color(0xFFE2FFEC), Color(0xFFA2E8BA), Color(0xFF5BBE81), Color(0xFF2A7A4B)],
    const Color(0xFF14432A),
    const Color(0xFFEFFFF5),
    const Color(0xFF1F5E3A),
  ),
};

final _dayMetals = <ChawliAccent, ChawliMetal>{
  ChawliAccent.gold: _metalDay(
    const [Color(0xFFB0832A), Color(0xFF94691C), Color(0xFF7A5414), Color(0xFF5E400C)],
    const [Color(0xFFD9AC4C), Color(0xFFB98A2C), Color(0xFF94681B), Color(0xFF6A480D)],
    const Color(0xFF4A3308),
    const Color(0xFF5E420A),
  ),
  ChawliAccent.silver: _metalDay(
    const [Color(0xFF7E848B), Color(0xFF656B72), Color(0xFF4F545A), Color(0xFF3B3F44)],
    const [Color(0xFFA9AFB6), Color(0xFF878D94), Color(0xFF666C73), Color(0xFF474C52)],
    const Color(0xFF2E3236),
    const Color(0xFF3E4348),
  ),
  ChawliAccent.copper: _metalDay(
    const [Color(0xFFB0663A), Color(0xFF96522A), Color(0xFF7B421F), Color(0xFF5F3215)],
    const [Color(0xFFD08455), Color(0xFFB2653A), Color(0xFF8F4D26), Color(0xFF673414)],
    const Color(0xFF4A250D),
    const Color(0xFF5F3215),
  ),
  ChawliAccent.emerald: _metalDay(
    const [Color(0xFF3C8E5C), Color(0xFF2E7A4C), Color(0xFF22643D), Color(0xFF174D2E)],
    const [Color(0xFF5BAE7C), Color(0xFF3F915F), Color(0xFF2C7349), Color(0xFF1B5434)],
    const Color(0xFF0F3A22),
    const Color(0xFF174D2E),
  ),
};

// --- Leather tones ----------------------------------------------------------

/// Turns the dark leather photo into a light, cream leather with the same
/// grain: output = luminance * 1.4 + the given base colour.
ColorFilter _lightLeather(int r, int g, int b) => ColorFilter.matrix([
  0.2126 * 1.4, 0.7152 * 1.4, 0.0722 * 1.4, 0, r.toDouble(), //
  0.2126 * 1.4, 0.7152 * 1.4, 0.0722 * 1.4, 0, g.toDouble(),
  0.2126 * 1.4, 0.7152 * 1.4, 0.0722 * 1.4, 0, b.toDouble(),
  0, 0, 0, 1, 0,
]);

/// Keeps the grain but moves the leather to a neutral black.
const _blackLeather = ColorFilter.matrix([
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0, 0, 0, 1, 0,
]);

/// Keeps the grain but moves the leather to a dark walnut brown.
const _brownLeather = ColorFilter.matrix([
  0.2126 * 1.25, 0.7152 * 1.25, 0.0722 * 1.25, 0, 6, //
  0.2126 * 0.95, 0.7152 * 0.95, 0.0722 * 0.95, 0, 1,
  0.2126 * 0.7, 0.7152 * 0.7, 0.0722 * 0.7, 0, 0,
  0, 0, 0, 1, 0,
]);

ChawliPalette _night(ChawliThemeVariant variant) {
  final (bg, hi, mid, lo, field, nav, divider, panel, panelAlt, tile, search, texture) = switch (variant) {
    ChawliThemeVariant.emerald => (
      const Color(0xFF0A1A12),
      const Color(0xFF2B2F2A),
      const Color(0xFF1F2522),
      const Color(0xFF151B18),
      const Color(0xFF09120D),
      const [Color(0xFF2D4534), Color(0xFF233829), Color(0xFF1C3427)],
      const Color(0xFF0F2117),
      const [Color(0xFF18201C), Color(0xFF111A16), Color(0xFF0E1613)],
      const [Color(0xFF1B231F), Color(0xFF141C18), Color(0xFF101814)],
      const [Color(0xFF1E201F), Color(0xFF1A1C1B), Color(0xFF151716)],
      const [Color(0xFF2B3D2E), Color(0xFF223527), Color(0xFF1A2D21)],
      null,
    ),
    ChawliThemeVariant.onyx => (
      const Color(0xFF0B0B0B),
      const Color(0xFF2D2D2C),
      const Color(0xFF212121),
      const Color(0xFF171717),
      const Color(0xFF0A0A0A),
      const [Color(0xFF363636), Color(0xFF2B2B2B), Color(0xFF222222)],
      const Color(0xFF141414),
      const [Color(0xFF1C1C1C), Color(0xFF161616), Color(0xFF121212)],
      const [Color(0xFF1F1F1F), Color(0xFF181818), Color(0xFF141414)],
      const [Color(0xFF212121), Color(0xFF1C1C1C), Color(0xFF171717)],
      const [Color(0xFF303A33), Color(0xFF27302A), Color(0xFF1F2722)],
      _blackLeather,
    ),
    ChawliThemeVariant.walnut => (
      const Color(0xFF1A120B),
      const Color(0xFF35291E),
      const Color(0xFF281F16),
      const Color(0xFF1C150F),
      const Color(0xFF120C07),
      const [Color(0xFF4A3626), Color(0xFF3C2C1F), Color(0xFF33261A)],
      const Color(0xFF1E150D),
      const [Color(0xFF241B13), Color(0xFF1C150F), Color(0xFF17110B)],
      const [Color(0xFF271E15), Color(0xFF1F1811), Color(0xFF19130D)],
      const [Color(0xFF2A2119), Color(0xFF231B14), Color(0xFF1C160F)],
      const [Color(0xFF3B3A26), Color(0xFF302F1F), Color(0xFF282719)],
      _brownLeather,
    ),
  };
  return ChawliPalette(
    variant: variant,
    dayNight: ChawliDayNight.night,
    bg: bg,
    cardHi: hi,
    cardMid: mid,
    cardLo: lo,
    field: field,
    gold: const Color(0xFFD9B45B),
    goldHi: const Color(0xFFF3D585),
    goldLo: const Color(0xFFB08A2E),
    goldBorderOnGold: const Color(0xFFF7DE96),
    goldFill: const Color(0xFFD9B45B),
    onPrimary: const Color(0xFF1A1405),
    cream: const Color(0xFFEFDDA8),
    text: const Color(0xFFF2E9D0),
    muted: const Color(0xFFC9BC95),
    onGold: const Color(0xFF1A1405),
    ok: const Color(0xFF7FD18B),
    warn: const Color(0xFFF2B84B),
    fail: const Color(0xFFFF8A80),
    containerLowest: Color.lerp(bg, lo, 0.5)!,
    containerHigh: Color.lerp(mid, hi, 0.5)!,
    primaryContainer: const Color(0xFF4A3A14),
    secondaryContainer: Color.lerp(hi, const Color(0xFF3A3A20), 0.25)!,
    tertiaryContainer: const Color(0xFF3A3220),
    errorContainer: const Color(0xFF4A1C1A),
    onErrorContainer: const Color(0xFFFFDAD6),
    leatherPressedLo: Color.lerp(lo, Colors.black, 0.35)!,
    nav: nav,
    navDivider: divider,
    panel: panel,
    panelAlt: panelAlt,
    tile: tile,
    search: search,
    shadow: Colors.black,
    shadowScale: 1,
    gloss: 1,
    homeText: const Color(0xFFF1E8D2),
    homeSubtitle: const Color(0xFFE6D7AE),
    homeTextShadow: const Color(0xCC000000),
    texture: texture,
    metals: _nightMetals,
  );
}

ChawliPalette _day(ChawliThemeVariant variant) {
  final (bg, hi, mid, lo, nav, divider, search, texture) = switch (variant) {
    ChawliThemeVariant.emerald => (
      const Color(0xFFE9E3CF),
      const Color(0xFFFFFBF0),
      const Color(0xFFF6F0DF),
      const Color(0xFFEBE3CC),
      const [Color(0xFFF2EEDD), Color(0xFFE7E3CE), Color(0xFFDCD8C0)],
      const Color(0xFFCFC9AE),
      const [Color(0xFFE6EEDD), Color(0xFFDAE6D1), Color(0xFFCCDBC2)],
      _lightLeather(206, 201, 178),
    ),
    ChawliThemeVariant.onyx => (
      const Color(0xFFECEAE4),
      const Color(0xFFFFFFFF),
      const Color(0xFFF7F6F2),
      const Color(0xFFECEAE3),
      const [Color(0xFFF4F3EF), Color(0xFFEAE8E2), Color(0xFFDFDDD6)],
      const Color(0xFFD0CEC6),
      const [Color(0xFFE8ECE6), Color(0xFFDDE2DA), Color(0xFFD1D7CE)],
      _lightLeather(206, 205, 201),
    ),
    ChawliThemeVariant.walnut => (
      const Color(0xFFF2E6D2),
      const Color(0xFFFFF8EC),
      const Color(0xFFF7ECDA),
      const Color(0xFFEDDFC6),
      const [Color(0xFFF6ECDB), Color(0xFFEDE0CA), Color(0xFFE3D4BA)],
      const Color(0xFFD6C5A6),
      const [Color(0xFFEAEBD8), Color(0xFFDFE1CB), Color(0xFFD3D6BE)],
      _lightLeather(214, 199, 176),
    ),
  };
  return ChawliPalette(
    variant: variant,
    dayNight: ChawliDayNight.day,
    bg: bg,
    cardHi: hi,
    cardMid: mid,
    cardLo: lo,
    field: Color.lerp(hi, Colors.white, 0.5)!,
    // Ink golds are darker in Day so text and icons stay readable (>= 4.5:1)
    // on the light leather; gold fills keep their bright metal.
    gold: const Color(0xFF8C6416),
    goldHi: const Color(0xFF74520D),
    goldLo: const Color(0xFF5E420A),
    goldBorderOnGold: const Color(0xFFF7DE96),
    goldFill: const Color(0xFFD9B45B),
    onPrimary: const Color(0xFFFFFBF0),
    cream: const Color(0xFF4A3912),
    text: const Color(0xFF2A2212),
    muted: const Color(0xFF63553A),
    onGold: const Color(0xFF1A1405),
    ok: const Color(0xFF2E7D32),
    warn: const Color(0xFF8D5A00),
    fail: const Color(0xFFB3261E),
    containerLowest: Color.lerp(bg, Colors.white, 0.3)!,
    containerHigh: Color.lerp(mid, lo, 0.5)!,
    primaryContainer: const Color(0xFFF3E2B0),
    secondaryContainer: Color.lerp(lo, const Color(0xFFD9CFA8), 0.4)!,
    tertiaryContainer: const Color(0xFFF0E4C2),
    errorContainer: const Color(0xFFFFDAD6),
    onErrorContainer: const Color(0xFF410002),
    leatherPressedLo: Color.lerp(lo, const Color(0xFF8A7A55), 0.25)!,
    nav: nav,
    navDivider: divider,
    panel: [Color.lerp(hi, mid, 0.2)!, mid, lo],
    panelAlt: [Color.lerp(hi, mid, 0.1)!, Color.lerp(mid, lo, 0.2)!, lo],
    tile: [hi, Color.lerp(hi, mid, 0.6)!, mid],
    search: search,
    shadow: const Color(0xFF3B2A10),
    shadowScale: 0.4,
    gloss: 0.6,
    homeText: const Color(0xFF2A2212),
    homeSubtitle: const Color(0xFF5A4A2A),
    homeTextShadow: const Color(0x80FFFFFF),
    texture: texture,
    metals: _dayMetals,
  );
}

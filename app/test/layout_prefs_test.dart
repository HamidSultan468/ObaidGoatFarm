import 'package:app/core/api/secure_storage_provider.dart';
import 'package:app/core/l10n/locale_controller.dart';
import 'package:app/core/layout/home_layout.dart';
import 'package:app/core/layout/tab_layout.dart';
import 'package:app/core/theme/appearance_controller.dart';
import 'package:app/core/theme/chawli_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

/// A container whose settings live in [storage] (a "device"); a second
/// container on the same storage is the app started again.
ProviderContainer _app(InMemoryTokenStorage storage) {
  final container = ProviderContainer(overrides: [secureStorageProvider.overrideWithValue(storage)]);
  addTearDown(container.dispose);
  return container;
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  group('ordering helpers', () {
    test('saved order first, new items keep their built-in place, unknown keys ignored', () {
      expect(arrangeByOrder(['a', 'b', 'c', 'd'], (s) => s, ['c', 'x', 'a']), ['c', 'a', 'b', 'd']);
      expect(arrangeByOrder(['a', 'b'], (s) => s, const []), ['a', 'b']);
    });

    test('drag-and-drop moves one key onto another', () {
      expect(moveKey(['a', 'b', 'c', 'd'], 'a', 'c'), ['b', 'c', 'a', 'd']);
      expect(moveKey(['a', 'b', 'c', 'd'], 'd', 'a'), ['d', 'a', 'b', 'c']);
      expect(moveKey(['a', 'b'], 'a', 'zz'), ['a', 'b']);
    });
  });

  group('Home layout', () {
    test('default = the reference: two rows of three, no tile preselected, Goat Farm not first-class', () {
      const layout = HomeLayout.defaults;
      expect(layout.rows(layout.arrange(homeTileRoutes)), [
        ['/goat-farm', '/crops', '/household'],
        ['/staff', '/calculator', '/whatsapp'],
      ]);
      for (final route in homeTileRoutes) {
        expect(layout.sizeOf(route), HomeTileSize.small);
        expect(layout.accentOf(route), ChawliAccent.gold);
      }
    });

    test('larger tiles take more of a row and push the rest down', () {
      final layout = HomeLayout.defaults.copyWith(sizes: {'/goat-farm': HomeTileSize.large, '/crops': HomeTileSize.medium});
      expect(layout.rows(layout.arrange(homeTileRoutes)), [
        ['/goat-farm'],
        ['/crops', '/household'],
        ['/staff', '/calculator', '/whatsapp'],
      ]);
    });

    test('encode / decode round trip; damaged values fall back to defaults', () {
      final layout = HomeLayout.defaults.copyWith(
        order: ['/whatsapp', '/goat-farm'],
        sizes: {'/crops': HomeTileSize.large},
        accents: {'/staff': ChawliAccent.copper},
        fontScale: 1.15,
        font: HomeTileFont.playfair,
      );
      expect(HomeLayout.decode(layout.encode()), layout);
      expect(HomeLayout.decode(null), HomeLayout.defaults);
      expect(HomeLayout.decode('not json'), HomeLayout.defaults);
      expect(HomeLayout.decode('{"fontScale": 9, "font": "comic", "sizes": {"/crops": "huge"}}'), HomeLayout.defaults);
    });

    test('resize, recolour, reorder, font and reset are saved on the device', () async {
      final storage = InMemoryTokenStorage();
      final first = _app(storage);
      final controller = first.read(homeLayoutProvider.notifier);
      await _settle();
      controller
        ..setSize('/crops', HomeTileSize.large)
        ..setAccent('/crops', ChawliAccent.emerald)
        ..move('/whatsapp', '/goat-farm')
        ..setFont(HomeTileFont.poppins)
        ..setFontScale(1.3);
      await _settle();

      final again = _app(storage);
      again.read(homeLayoutProvider);
      await _settle();
      final saved = again.read(homeLayoutProvider);
      expect(saved.sizeOf('/crops'), HomeTileSize.large);
      expect(saved.accentOf('/crops'), ChawliAccent.emerald);
      expect(saved.arrange(homeTileRoutes).first, '/whatsapp');
      expect(saved.font, HomeTileFont.poppins);
      expect(saved.fontScale, 1.3);

      again.read(homeLayoutProvider.notifier).reset();
      await _settle();
      final third = _app(storage);
      third.read(homeLayoutProvider);
      await _settle();
      expect(third.read(homeLayoutProvider), HomeLayout.defaults);
    });
  });

  group('Touch to move tabs', () {
    test('off by default; the switch and the bottom-bar order are saved', () async {
      final storage = InMemoryTokenStorage();
      final first = _app(storage);
      expect(first.read(touchMoveTabsProvider), isFalse);
      first.read(navTabOrderProvider);
      await _settle();
      first.read(touchMoveTabsProvider.notifier).set(true);
      first.read(navTabOrderProvider.notifier).move('/settings', '/dashboard');
      await _settle();

      final again = _app(storage);
      again.read(touchMoveTabsProvider);
      again.read(navTabOrderProvider);
      await _settle();
      expect(again.read(touchMoveTabsProvider), isTrue);
      expect(again.read(navTabOrderProvider.notifier).arranged, ['/settings', '/dashboard', '/goat-farm', '/ai-assistant', '/notifications']);

      again.read(navTabOrderProvider.notifier).reset();
      expect(again.read(navTabOrderProvider.notifier).arranged, bottomNavRoutes);
    });

    test('a storage that cannot be read gives the defaults, not an error', () async {
      final container = ProviderContainer(overrides: [secureStorageProvider.overrideWithValue(_BrokenStorage())]);
      addTearDown(container.dispose);
      expect(container.read(touchMoveTabsProvider), isFalse);
      expect(container.read(homeLayoutProvider), HomeLayout.defaults);
      container.read(touchMoveTabsProvider.notifier).set(true);
      await _settle();
      expect(container.read(touchMoveTabsProvider), isTrue, reason: 'still applies for this session');
    });
  });

  group('English is the base language', () {
    test('a fresh install starts in English', () async {
      final container = _app(InMemoryTokenStorage());
      await _settle();
      expect(container.read(localeProvider), const Locale('en'));
      expect(container.read(startInEnglishProvider), isTrue);
    });

    test('with Start in English on, a saved Urdu choice does not change the start language', () async {
      final storage = InMemoryTokenStorage();
      final first = _app(storage);
      first.read(localeProvider.notifier).setLocale(const Locale('ur'));
      await _settle();
      final again = _app(storage);
      again.read(localeProvider);
      await _settle();
      expect(again.read(localeProvider), const Locale('en'));
    });

    test('with Start in English off, the last language is restored', () async {
      final storage = InMemoryTokenStorage();
      final first = _app(storage);
      first.read(startInEnglishProvider);
      await _settle();
      first.read(startInEnglishProvider.notifier).set(false);
      first.read(localeProvider.notifier).setLocale(const Locale('ur'));
      await _settle();
      final again = _app(storage);
      again.read(localeProvider);
      await _settle();
      await _settle();
      expect(again.read(localeProvider), const Locale('ur'));
    });
  });

  group('Appearance (Themes, Day / Night, Designs, Fonts)', () {
    test('encode / decode, unknown parts fall back to the approved design', () {
      const custom = Appearance(variant: ChawliThemeVariant.walnut, dayNight: ChawliDayNight.day, depth: ChawliDepth.flat, texture: false, font: ChawliFont.playfair);
      expect(Appearance.decode(custom.encode()), custom);
      expect(Appearance.decode(null), Appearance.defaults);
      expect(Appearance.decode('nope|x'), Appearance.defaults);
    });

    test('choices apply to the global tokens and are saved', () async {
      final storage = InMemoryTokenStorage();
      final first = _app(storage);
      first.read(appearanceProvider);
      await _settle();
      first.read(appearanceProvider.notifier)
        ..setVariant(ChawliThemeVariant.onyx)
        ..setDayNight(ChawliDayNight.day)
        ..setDepth(ChawliDepth.soft)
        ..setFont(ChawliFont.system);
      expect(ChawliColors.palette.isDay, isTrue);
      expect(ChawliDesign.depth, ChawliDepth.soft);
      expect(ChawliTheme.fontFamily, 'Roboto');
      await _settle();

      final again = _app(storage);
      again.read(appearanceProvider);
      await _settle();
      final saved = again.read(appearanceProvider);
      expect(saved.variant, ChawliThemeVariant.onyx);
      expect(saved.isDay, isTrue);

      again.read(appearanceProvider.notifier).reset();
      expect(again.read(appearanceProvider), Appearance.defaults);
      expect(ChawliColors.palette.isDay, isFalse);
    });
  });
}

class _BrokenStorage extends InMemoryTokenStorage {
  @override
  Future<String?> read(String key) async => throw StateError('no secure storage');

  @override
  Future<void> write(String key, String value) async => throw StateError('no secure storage');
}

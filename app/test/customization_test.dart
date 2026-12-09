import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:app/core/api/secure_storage_provider.dart';
import 'package:app/core/branding/branding.dart';
import 'package:app/core/l10n/generated/app_localizations.dart';
import 'package:app/core/menu/menu_prefs.dart';
import 'package:app/core/theme/font_scale_controller.dart';
import 'package:app/core/theme/theme_controller.dart';
import 'package:app/features/settings/presentation/widgets/font_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

ProviderContainer _container(InMemoryTokenStorage storage) =>
    ProviderContainer(overrides: [secureStorageProvider.overrideWithValue(storage)]);

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  group('font size', () {
    test('is clamped to the allowed range and saved', () async {
      final storage = InMemoryTokenStorage();
      final c = _container(storage);
      addTearDown(c.dispose);
      expect(c.read(fontScaleProvider), 1.0);
      c.read(fontScaleProvider.notifier).setScale(3.0);
      expect(c.read(fontScaleProvider), maxFontScale);
      c.read(fontScaleProvider.notifier).setScale(0.2);
      expect(c.read(fontScaleProvider), minFontScale);
      c.read(fontScaleProvider.notifier).setScale(1.2);
      await _settle();
      expect(await storage.read('font_scale'), '1.20');

      // A fresh start reads the saved size back.
      final c2 = _container(storage);
      addTearDown(c2.dispose);
      c2.read(fontScaleProvider);
      await _settle();
      expect(c2.read(fontScaleProvider), 1.2);
    });

    testWidgets('applyFontScale multiplies the device text scale for every Text', (tester) async {
      double? seen;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.1)),
          child: Builder(
            builder: (context) => applyFontScale(
              context,
              Builder(builder: (inner) {
                seen = MediaQuery.of(inner).textScaler.scale(10);
                return const SizedBox();
              }),
              1.4,
            ),
          ),
        ),
      );
      expect(seen, closeTo(15.4, 0.001)); // 10 x 1.1 x 1.4
    });

    testWidgets('Settings -> Fonts: tapping "Large" changes the size', (tester) async {
      final storage = InMemoryTokenStorage();
      final c = _container(storage);
      addTearDown(c.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: SingleChildScrollView(child: FontSection())),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Large'));
      await tester.pumpAndSettle();
      expect(c.read(fontScaleProvider), 1.2);
      await tester.tap(find.text('Back to normal'));
      await tester.pumpAndSettle();
      expect(c.read(fontScaleProvider), 1.0);
    });
  });

  group('menu order and visibility', () {
    const routes = ['/dashboard', '/goat-farm', '/crops', '/staff', '/settings'];
    List<String> arranged(MenuPrefs prefs) => prefs.arrange(routes, (r) => r);

    test('keeps the built-in order until the user changes it', () {
      expect(arranged(const MenuPrefs()), routes);
    });

    test('follows the user order and puts a page added later at its built-in place', () {
      final prefs = const MenuPrefs(order: ['/staff', '/dashboard', '/settings']);
      // /goat-farm and /crops are unknown to the saved order: after the known ones, in built-in order.
      expect(arranged(prefs), ['/staff', '/dashboard', '/settings', '/goat-farm', '/crops']);
    });

    test('Dashboard and Settings can never be hidden', () async {
      final storage = InMemoryTokenStorage();
      final c = _container(storage);
      addTearDown(c.dispose);
      final menu = c.read(menuPrefsProvider.notifier);
      menu.setHidden('/settings', true);
      menu.setHidden('/dashboard', true);
      menu.setHidden('/crops', true);
      final prefs = c.read(menuPrefsProvider);
      expect(prefs.isHidden('/settings'), isFalse);
      expect(prefs.isHidden('/dashboard'), isFalse);
      expect(prefs.isHidden('/crops'), isTrue);
    });

    test('is saved, restored and can be reset', () async {
      final storage = InMemoryTokenStorage();
      final c = _container(storage);
      addTearDown(c.dispose);
      c.read(menuPrefsProvider.notifier)
        ..setOrder(['/staff', '/dashboard'])
        ..setHidden('/crops', true);
      await _settle();

      final c2 = _container(storage);
      addTearDown(c2.dispose);
      c2.read(menuPrefsProvider);
      await _settle();
      expect(c2.read(menuPrefsProvider).order, ['/staff', '/dashboard']);
      expect(c2.read(menuPrefsProvider).hidden, {'/crops'});

      c2.read(menuPrefsProvider.notifier).reset();
      expect(c2.read(menuPrefsProvider).order, isEmpty);
      expect(c2.read(menuPrefsProvider).hidden, isEmpty);
    });
  });

  test('accent colour is saved and can be cleared', () async {
    final storage = InMemoryTokenStorage();
    final c = _container(storage);
    addTearDown(c.dispose);
    expect(c.read(accentColorProvider), isNull);
    c.read(accentColorProvider.notifier).setAccent(accentChoices[3]);
    await _settle();
    final c2 = _container(storage);
    addTearDown(c2.dispose);
    c2.read(accentColorProvider);
    await _settle();
    expect(c2.read(accentColorProvider)?.toARGB32(), accentChoices[3].toARGB32());
    c2.read(accentColorProvider.notifier).setAccent(null);
    await _settle();
    expect(c2.read(accentColorProvider), isNull);
  });

  group('logo and pictures', () {
    test('the server overview is read, and file names map to their slot', () {
      final info = BrandingInfo.fromJson({
        'monogram': 'CSF',
        'slots': {'logo': {'updatedAt': '2026-12-05T01:00:00.000Z', 'sizeBytes': 10}},
      });
      expect(info.monogram, 'CSF');
      expect(info.has(BrandSlot.logo), isTrue);
      expect(info.has(BrandSlot.hero), isFalse);
      expect(BrandSlot.forAsset('wheat.jpg'), BrandSlot.crops);
      expect(BrandSlot.forAsset('hero.jpg'), BrandSlot.hero);
      expect(BrandSlot.forAsset('other.png'), isNull);
    });

    testWidgets('a big picture is shrunk to the slot width; a non-picture is refused', (tester) async {
      await tester.runAsync(() async {
        final recorder = ui.PictureRecorder();
        ui.Canvas(recorder).drawRect(const ui.Rect.fromLTWH(0, 0, 2000, 500), ui.Paint()..color = const ui.Color(0xFF2E7D32));
        final image = await recorder.endRecording().toImage(2000, 500);
        final png = (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();

        final small = await shrinkPicture(png, 512);
        final codec = await ui.instantiateImageCodec(small);
        final decoded = (await codec.getNextFrame()).image;
        expect(decoded.width, 512);
        expect(decoded.height, 128); // aspect ratio kept

        await expectLater(shrinkPicture(png.sublist(0, 20), 512), throwsA(isA<UnreadablePictureException>()));
        await expectLater(shrinkPicture(Uint8List.fromList(List.filled(40, 7)), 512), throwsA(isA<UnreadablePictureException>()));
      });
    });
  });
}

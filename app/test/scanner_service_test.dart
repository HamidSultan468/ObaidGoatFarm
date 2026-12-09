import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/core/l10n/generated/app_localizations.dart';
import 'package:app/core/scanner/scanner_service.dart';
import 'package:app/features/scanner/presentation/scanner_screen.dart';

/// A scanner that fails the way a real phone can, without a camera.
class _FakeScanner extends ScannerService {
  const _FakeScanner(this.failure);
  final ScanFailure failure;

  @override
  Future<List<String>> scanPages({int pageLimit = 20}) async => throw failure;

  @override
  Future<List<String>> pickFromGallery() async => throw failure;
}

Widget _app(ScannerService service, {Locale locale = const Locale('en')}) => ProviderScope(
  child: MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: ScannerScreen(service: service)),
  ),
);

void main() {
  group('scanFailureFrom maps plugin errors to what the user is told', () {
    test('cancel', () => expect(scanFailureFrom(PlatformException(code: 'DocumentScanner', message: 'Operation cancelled')).kind, ScanFailureKind.cancelled));
    test('camera permission denied', () => expect(scanFailureFrom(PlatformException(code: 'camera_access_denied')).kind, ScanFailureKind.permissionDenied));
    test('no Play Services module', () => expect(scanFailureFrom(PlatformException(code: 'ERROR', message: 'Module not available')).kind, ScanFailureKind.unavailable));
    test('scanner module not downloaded yet', () => expect(scanFailureFrom(PlatformException(code: 'DocumentScanner', message: 'Failed to start document scanner')).kind, ScanFailureKind.unavailable));
    test('missing plugin (desktop/web)', () => expect(scanFailureFrom(MissingPluginException()).kind, ScanFailureKind.unavailable));
    test('anything else', () => expect(scanFailureFrom(PlatformException(code: 'IO', message: 'disk full')).kind, ScanFailureKind.failed));
  });

  testWidgets('empty state invites a first scan', (tester) async {
    await tester.pumpWidget(_app(const _FakeScanner(ScanFailure(ScanFailureKind.cancelled))));
    expect(find.text('Scan document'), findsOneWidget);
    expect(find.text('Nothing scanned yet. Tap Scan document to start.'), findsOneWidget);
  });

  testWidgets('permission denied explains how to allow the camera', (tester) async {
    await tester.pumpWidget(_app(const _FakeScanner(ScanFailure(ScanFailureKind.permissionDenied))));
    await tester.tap(find.text('Scan document'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Camera access was denied'), findsOneWidget);
  });

  testWidgets('cancelling says nothing and keeps the empty state', (tester) async {
    await tester.pumpWidget(_app(const _FakeScanner(ScanFailure(ScanFailureKind.cancelled))));
    await tester.tap(find.text('From gallery'));
    await tester.pumpAndSettle();
    expect(find.textContaining('denied'), findsNothing);
    expect(find.text('Nothing scanned yet. Tap Scan document to start.'), findsOneWidget);
  });

  testWidgets('Urdu, right-to-left, no overflow at phone width', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(const _FakeScanner(ScanFailure(ScanFailureKind.unavailable)), locale: const Locale('ur')));
    await tester.tap(find.text('دستاویز سکین کریں'));
    await tester.pumpAndSettle();
    expect(find.text('اس ڈیوائس پر سکین دستیاب نہیں۔'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

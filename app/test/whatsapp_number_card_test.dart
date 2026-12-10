import 'package:app/core/api/secure_storage_provider.dart';
import 'package:app/core/l10n/active_locale.dart';
import 'package:app/core/l10n/generated/app_localizations.dart';
import 'package:app/core/theme/chawli_theme.dart';
import 'package:app/core/whatsapp/whatsapp.dart';
import 'package:app/core/workspace/workspace_controller.dart';
import 'package:app/core/workspace/workspace_models.dart';
import 'package:app/features/whatsapp/presentation/whatsapp_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

class _Workspace extends WorkspaceController {
  @override
  WorkspaceState build() {
    const workspace = Workspace(id: 'w1', name: 'Farm A', slug: 'farm-a', myRole: 'OWNER');
    return WorkspaceSelected(workspace, [workspace]);
  }
}

/// Stand-in for the server: the saved number lives in one field, like the workspace row.
class _FakeWhatsApp extends Fake implements WhatsAppRepository {
  _FakeWhatsApp({this.number, this.metaConfigured = false, this.forbidden = false});
  String? number;
  bool metaConfigured;
  bool forbidden;
  final calls = <String>[];

  WhatsAppConfigInfo get _info => WhatsAppConfigInfo(configured: metaConfigured, businessNumber: number);

  @override
  Future<WhatsAppConfigInfo> config(String ws) async {
    if (forbidden) throw DioException(requestOptions: RequestOptions(path: '/x'), response: Response(requestOptions: RequestOptions(path: '/x'), statusCode: 403));
    return _info;
  }

  @override
  Future<WhatsAppConfigInfo> saveNumber(String ws, String value) async {
    calls.add('save $value');
    number = value;
    return _info;
  }

  @override
  Future<WhatsAppConfigInfo> removeNumber(String ws) async {
    calls.add('remove');
    number = null;
    return _info;
  }

  @override
  Future<WhatsAppHealth> health(String ws) async => WhatsAppHealth(
    status: metaConfigured && number != null ? 'CONNECTED' : 'DISCONNECTED',
    checkedAt: DateTime(2026, 12, 10, 9),
    checks: const [],
  );
}

Future<void> _open(WidgetTester tester, _FakeWhatsApp fake) async {
  activeLanguageCode = 'en';
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        secureStorageProvider.overrideWithValue(InMemoryTokenStorage()),
        workspaceControllerProvider.overrideWith(_Workspace.new),
        whatsAppRepositoryProvider.overrideWithValue(fake),
      ],
      child: MaterialApp(
        theme: ChawliTheme.build(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: SingleChildScrollView(child: WhatsAppNumberCard())),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// A Text whose content has all of [parts] (the number is wrapped in invisible direction marks, so `find.text` cannot match it whole).
Finder _textWith(List<String> parts) => find.byWidgetPredicate((w) => w is Text && parts.every((p) => (w.data ?? '').contains(p)));

void main() {
  testWidgets('no number: asks for it; saving shows it with an honest "not connected yet" until the Meta details exist', (tester) async {
    final fake = _FakeWhatsApp();
    await _open(tester, fake);
    expect(find.text('Enter your WhatsApp Business number to connect'), findsOneWidget);
    expect(find.text('Enter WhatsApp Business Number'), findsOneWidget);
    expect(find.text('Remove number'), findsNothing);

    await tester.enterText(find.byType(TextField), '+923001234567');
    await tester.tap(find.text('Save number'));
    await tester.pumpAndSettle();

    expect(fake.calls, ['save +923001234567']);
    expect(_textWith(['+923001234567', 'not connected yet']), findsOneWidget);
    expect(find.textContaining('add the Meta details'), findsOneWidget);
    expect(find.text('Remove number'), findsOneWidget);
    expect(find.text('Add Meta details'), findsOneWidget);
    expect(find.widgetWithText(TextField, '+923001234567'), findsOneWidget);
  });

  testWidgets('number plus Meta details and a healthy check: "Connected"; removing the number returns to the first message', (tester) async {
    final fake = _FakeWhatsApp(number: '+923001234567', metaConfigured: true);
    await _open(tester, fake);
    expect(_textWith(['Connected on', '+923001234567']), findsOneWidget);
    expect(find.text('Add Meta details'), findsNothing);

    await tester.tap(find.text('Remove number'));
    await tester.pumpAndSettle();
    expect(fake.calls, ['remove']);
    expect(find.text('Enter your WhatsApp Business number to connect'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
  });

  testWidgets('an empty field is refused before any request, and a member without access sees no card', (tester) async {
    final fake = _FakeWhatsApp();
    await _open(tester, fake);
    await tester.tap(find.text('Save number'));
    await tester.pump();
    expect(fake.calls, isEmpty);
    expect(find.text('Enter a number first'), findsOneWidget);

    await _open(tester, _FakeWhatsApp(forbidden: true));
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Save number'), findsNothing);
  });
}

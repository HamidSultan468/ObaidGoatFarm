import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/core/l10n/generated/app_localizations.dart';
import 'package:app/core/whatsapp/whatsapp.dart';
import 'package:app/core/widgets/error_retry_view.dart';
import 'package:app/features/whatsapp/presentation/whatsapp_screen.dart';

WhatsAppHealth _health(String status, List<(String, String, String?)> checks) => WhatsAppHealth(
  status: status,
  checkedAt: DateTime(2026, 12, 9, 10, 30),
  checks: [for (final (key, level, detail) in checks) WhatsAppHealthCheck(key: key, level: level, detail: detail)],
);

Widget _app(Locale locale, FutureOr<WhatsAppHealth> Function() health) => ProviderScope(
  key: UniqueKey(),
  overrides: [whatsAppHealthProvider.overrideWith((ref) async => health())],
  child: MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: const Scaffold(body: WhatsappScreen()),
  ),
);

/// Phone width (360 dp) — overflow shows up as a test exception.
void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 3600);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('connected: green status, every check listed, Test connection button', (tester) async {
    _phone(tester);
    await tester.pumpWidget(
      _app(
        const Locale('en'),
        () => _health('CONNECTED', [('CONFIG', 'OK', '+92 300 1234567'), ('GRAPH', 'OK', 'Chawli Farms'), ('WEBHOOK', 'OK', null), ('VOICE', 'INFO', 'Voice notes are off')]),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Connected'), findsOneWidget);
    expect(find.text('WhatsApp server and access token'), findsOneWidget);
    expect(find.text('Voice notes'), findsOneWidget);
    expect(find.text('Test connection'), findsOneWidget);
    expect(find.text('Open WhatsApp settings'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('degraded and disconnected states, with a settings shortcut when not configured', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(const Locale('en'), () => _health('DEGRADED', [('CONFIG', 'OK', null), ('WEBHOOK', 'WARN', 'No message has reached the webhook yet')])));
    await tester.pumpAndSettle();
    expect(find.text('Partly working'), findsOneWidget);
    expect(find.text('No message has reached the webhook yet'), findsOneWidget);

    await tester.pumpWidget(_app(const Locale('en'), () => _health('DISCONNECTED', [('CONFIG', 'FAIL', 'WhatsApp Business details have not been entered')])));
    await tester.pumpAndSettle();
    expect(find.text('Not connected'), findsOneWidget);
    expect(find.text('Open WhatsApp settings'), findsOneWidget);
  });

  testWidgets('Urdu: the server\'s fixed check sentences are shown in Urdu, dynamic details as sent', (tester) async {
    _phone(tester);
    await tester.pumpWidget(
      _app(
        const Locale('ur'),
        () => _health('DISCONNECTED', [
          ('CONFIG', 'FAIL', 'WhatsApp Business details have not been entered'),
          ('MY_LINK', 'INFO', 'Your phone is not linked yet'),
          ('GRAPH', 'FAIL', 'Graph API 500: upstream error'),
        ]),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('WhatsApp Business details have not been entered'), findsNothing);
    expect(find.text('Your phone is not linked yet'), findsNothing);
    expect(find.text('واٹس ایپ بزنس کی تفصیلات ابھی درج نہیں کی گئیں'), findsOneWidget);
    expect(find.text('آپ کا فون ابھی منسلک نہیں'), findsOneWidget);
    expect(find.text('Graph API 500: upstream error'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('checking state while the server answers', (tester) async {
    final pending = Completer<WhatsAppHealth>();
    await tester.pumpWidget(_app(const Locale('en'), () => pending.future));
    await tester.pump();
    expect(find.text('Checking…'), findsOneWidget);
    pending.complete(_health('CONNECTED', const []));
    await tester.pumpAndSettle();
    expect(find.text('Connected'), findsOneWidget);
  });

  testWidgets('unreachable server shows the retry view; a non-admin sees why it is hidden', (tester) async {
    await tester.pumpWidget(_app(const Locale('en'), () => throw DioException(requestOptions: RequestOptions(path: '/health'), type: DioExceptionType.connectionError)));
    await tester.pumpAndSettle();
    expect(find.byType(ErrorRetryView), findsOneWidget);

    await tester.pumpWidget(
      _app(
        const Locale('en'),
        () => throw DioException(
          requestOptions: RequestOptions(path: '/health'),
          response: Response(requestOptions: RequestOptions(path: '/health'), statusCode: 403),
          type: DioExceptionType.badResponse,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Only the owner or an admin can check the connection.'), findsOneWidget);
  });

  testWidgets('Urdu: right-to-left with no overflow at phone width', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(const Locale('ur'), () => _health('DEGRADED', [('CONFIG', 'OK', null), ('AI', 'WARN', 'No AI provider'), ('MY_LINK', 'INFO', null)])));
    await tester.pumpAndSettle();
    expect(find.text('جزوی طور پر کام کر رہا ہے'), findsOneWidget);
    expect(find.text('آواز یا تحریر سے کنٹرول'), findsOneWidget);
    final direction = tester.widget<Directionality>(find.ancestor(of: find.text('جزوی طور پر کام کر رہا ہے'), matching: find.byType(Directionality)).first);
    expect(direction.textDirection, TextDirection.rtl);
    expect(tester.takeException(), isNull);
  });

  testWidgets('command outcome shows what was heard, the intent and the status', (tester) async {
    Widget outcome(CommandOutcome o) => MaterialApp(
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(body: CommandOutcomeView(outcome: o)),
    );
    await tester.pumpWidget(outcome(const CommandOutcome(said: 'G-12 delete karo', intent: 'blocked', status: 'BLOCKED', reply: 'For safety, deleting…')));
    expect(find.text('“G-12 delete karo”'), findsOneWidget);
    expect(find.text('Blocked for safety'), findsOneWidget);
    expect(find.text('Not done'), findsOneWidget);
    expect(find.text('Review drafts'), findsNothing);

    await tester.pumpWidget(outcome(const CommandOutcome(said: '2 bakriyan bechi', intent: 'record', status: 'DRAFT_CREATED', reply: 'Draft created', draftId: 'd1')));
    expect(find.text('Draft waiting for approval'), findsOneWidget);
    expect(find.text('Review drafts'), findsOneWidget);
  });
}

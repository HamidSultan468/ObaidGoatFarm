import 'package:app/core/l10n/generated/app_localizations.dart';
import 'package:app/core/widgets/error_retry_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Locale locale, Widget child) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  testWidgets('shows the message and calls onRetry when Retry is tapped', (tester) async {
    var retries = 0;
    await tester.pumpWidget(_host(const Locale('en'), ErrorRetryView(message: 'Could not reach the server.', onRetry: () => retries++)));

    expect(find.text('Could not reach the server.'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retries, 1);
    // Spinner shows briefly after the tap, then the button comes back.
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('uses the Urdu retry label in Urdu', (tester) async {
    await tester.pumpWidget(_host(const Locale('ur'), ErrorRetryView(message: 'x', onRetry: () {})));
    expect(find.text('دوبارہ کوشش کریں'), findsOneWidget);
  });

  testWidgets('shows a spinner instead of the button while busy', (tester) async {
    await tester.pumpWidget(_host(const Locale('en'), ErrorRetryView(message: 'x', onRetry: () {}, busy: true)));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    // The hidden button keeps its space but cannot be tapped.
    expect(tester.widget<OutlinedButton>(find.byWidgetPredicate((w) => w is OutlinedButton)).onPressed, isNull);
  });
}

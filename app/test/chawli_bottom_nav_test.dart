import 'package:app/core/l10n/generated/app_localizations.dart';
import 'package:app/core/notifications/notifications.dart' show unreadCountProvider;
import 'package:app/features/shell/presentation/widgets/chawli_bottom_nav.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('each tab is announced once, with the unread count, and a semantic tap selects it', (tester) async {
    final handle = tester.ensureSemantics();
    String? selected;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [unreadCountProvider.overrideWith((ref) async => 3)],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(bottomNavigationBar: ChawliBottomNav(currentRoute: '/dashboard', onSelect: (r) => selected = r)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // One node per tab; the visible text does not repeat the label.
    expect(find.bySemanticsLabel('Settings'), findsOneWidget);
    expect(find.bySemanticsLabel('Notifications, 3'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^Settings\s+Settings$')), findsNothing);

    tester.semantics.tap(find.semantics.byLabel('Settings'));
    expect(selected, '/settings');
    handle.dispose();
  });
}

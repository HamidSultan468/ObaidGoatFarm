import 'package:app/core/api/secure_storage_provider.dart';
import 'package:app/core/auth/account_tier.dart';
import 'package:app/core/l10n/generated/app_localizations.dart';
import 'package:app/core/layout/home_layout.dart';
import 'package:app/core/layout/tab_layout.dart';
import 'package:app/core/theme/chawli_theme.dart';
import 'package:app/core/widgets/chawli_3d.dart';
import 'package:app/core/workspace/workspace_controller.dart';
import 'package:app/core/workspace/workspace_models.dart';
import 'package:app/features/dashboard/presentation/chawli_home_screen.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

class _Workspace extends WorkspaceController {
  _Workspace(this.role);
  final String role;

  @override
  WorkspaceState build() {
    final workspace = Workspace(id: 'w1', name: 'Farm A', slug: 'farm-a', myRole: role);
    return WorkspaceSelected(workspace, [workspace]);
  }
}

Future<ProviderContainer> _pump(WidgetTester tester, {AccountTier tier = AccountTier.admin, String role = 'OWNER'}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        secureStorageProvider.overrideWithValue(InMemoryTokenStorage()),
        accountTierProvider.overrideWithValue(tier),
        workspaceControllerProvider.overrideWith(() => _Workspace(role)),
      ],
      child: MaterialApp(
        theme: ChawliTheme.build(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: ChawliHomeScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(ChawliHomeScreen)));
}

Finder _tile(String label) => find.byWidgetPredicate((w) => w is Chawli3D && w.semanticLabel == label);

void main() {
  testWidgets('no Home tile starts selected (Goat Farm included)', (tester) async {
    await _pump(tester);
    for (final label in ['Goat Farm', 'Agriculture', 'Staff', 'Calculator', 'WhatsApp']) {
      expect(_tile(label), findsOneWidget, reason: label);
      expect(tester.widget<Chawli3D>(_tile(label)).gold, isFalse, reason: '$label must not be preselected');
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Client accounts get no Staff tile', (tester) async {
    await _pump(tester, tier: AccountTier.client, role: 'VIEWER');
    expect(_tile('Staff'), findsNothing);
    expect(_tile('Goat Farm'), findsOneWidget);
  });

  testWidgets('the saved order and sizes are drawn: a large tile fills its row', (tester) async {
    final container = await _pump(tester);
    container.read(homeLayoutProvider.notifier)
      ..move('/whatsapp', '/goat-farm')
      ..setSize('/crops', HomeTileSize.large);
    await tester.pumpAndSettle();
    final whatsapp = tester.getRect(_tile('WhatsApp'));
    final goat = tester.getRect(_tile('Goat Farm'));
    final crops = tester.getRect(_tile('Agriculture'));
    expect(whatsapp.left, lessThan(goat.left), reason: 'WhatsApp moved to the first place');
    // Rows: [WhatsApp, Goat Farm] (the large tile does not fit beside them),
    // then [Agriculture] alone. Small tiles keep their size in a short row.
    expect(crops.top, greaterThan(goat.bottom));
    expect(goat.width, closeTo(whatsapp.width, 0.5));
    expect(crops.width, greaterThan(goat.width * 3), reason: 'large = the whole row, small = a third');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Touch to move tabs: long-press a tile and drop it on another', (tester) async {
    final container = await _pump(tester);
    // Off: a long press does not pick tiles up.
    expect(find.byType(LongPressDraggable<String>), findsNothing);
    container.read(touchMoveTabsProvider.notifier).set(true);
    await tester.pumpAndSettle();
    expect(find.byType(LongPressDraggable<String>), findsNWidgets(6));

    final gesture = await tester.startGesture(tester.getCenter(_tile('Calculator')));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
    await gesture.moveTo(tester.getCenter(_tile('Goat Farm')));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(container.read(homeLayoutProvider).arrange(homeTileRoutes).first, '/calculator');
  });
}

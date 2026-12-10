import 'package:app/core/api/api_client.dart';
import 'package:app/core/api/secure_storage_provider.dart';
import 'package:app/core/auth/auth_controller.dart';
import 'package:app/core/auth/auth_models.dart';
import 'package:app/core/farm/farm_controller.dart';
import 'package:app/core/farm/farm_models.dart';
import 'package:app/core/feed_logs/feed_logs.dart';
import 'package:app/core/l10n/active_locale.dart';
import 'package:app/core/l10n/generated/app_localizations.dart';
import 'package:app/core/theme/chawli_theme.dart';
import 'package:app/core/workspace/workspace_controller.dart';
import 'package:app/core/workspace/workspace_models.dart';
import 'package:app/features/feed_logs/presentation/feed_log_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

class _Auth extends AuthController {
  @override
  AuthState build() => const AuthAuthenticated(
    UserProfile(id: 'u1', email: 'owner@example.com', fullName: 'Owner Ali', globalRole: 'USER', preferredLanguage: 'en', mfaEnabled: false),
  );
}

class _Workspace extends WorkspaceController {
  @override
  WorkspaceState build() {
    final workspace = Workspace(id: 'w1', name: 'Farm A', slug: 'farm-a', myRole: 'OWNER');
    return WorkspaceSelected(workspace, [workspace]);
  }
}

class _FakeRepository extends FeedLogsRepository {
  _FakeRepository() : super(ApiClient(tokenStorage: InMemoryTokenStorage()));
  final created = <FeedLogInput>[];
  FeedLogFilter? lastFilter;

  static final _logs = [
    FeedLog.fromJson({
      'id': 'f1',
      'logDate': '2026-12-09T12:00:00.000Z',
      'animalId': null,
      'animal': null,
      'groupName': 'Kids pen',
      'feedType': 'Wanda',
      'quantityKg': '12.50',
      'givenBy': 'Ali',
      'notes': null,
    }),
  ];

  @override
  Future<List<FeedLog>> list(String workspaceId, FeedLogFilter filter) async {
    lastFilter = filter;
    return _logs;
  }

  @override
  Future<FeedSummary> summary(String workspaceId, FeedLogFilter filter, {required bool byWeek}) async => FeedSummary.fromJson({
    'by': byWeek ? 'week' : 'day',
    'totalKg': '12.50',
    'entries': 1,
    'periods': [
      {'period': byWeek ? '2026-12-07' : '2026-12-09', 'totalKg': '12.50', 'entries': 1},
    ],
  });

  @override
  Future<FeedLog> create(String workspaceId, FeedLogInput input) async {
    created.add(input);
    return _logs.first;
  }
}

Future<_FakeRepository> _pump(WidgetTester tester, {String lang = 'en', double width = 390}) async {
  activeLanguageCode = lang;
  tester.view.physicalSize = Size(width, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repository = _FakeRepository();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        secureStorageProvider.overrideWithValue(InMemoryTokenStorage()),
        authControllerProvider.overrideWith(_Auth.new),
        workspaceControllerProvider.overrideWith(_Workspace.new),
        feedLogsRepositoryProvider.overrideWithValue(repository),
        herdProvider.overrideWith((ref) async => const <Animal>[]),
      ],
      child: MaterialApp(
        theme: ChawliTheme.build(),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: FeedLogScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

void main() {
  group('Feed log data', () {
    test('parses a group feeding and a goat feeding', () {
      final goat = FeedLog.fromJson({
        'id': 'f2',
        'logDate': '2026-12-08T12:00:00.000Z',
        'animalId': 'a1',
        'animal': {'tagNumber': 'G-12', 'name': 'Rani'},
        'groupName': null,
        'feedType': 'Hay',
        'quantityKg': '2.00',
        'givenBy': 'Ali',
        'notes': 'Morning',
      });
      expect(goat.animalLabel, 'G-12 · Rani');
      expect(goat.quantityKg, '2.00');
      expect(_FakeRepository._logs.first.groupName, 'Kids pen');
    });

    test('the last 7 days run from 00:00 six days ago to the end of today', () {
      final filter = FeedLogFilter.lastDays(7, now: DateTime(2026, 12, 9, 15));
      expect(filter.from, DateTime(2026, 12, 3));
      expect(filter.to, DateTime(2026, 12, 9, 23, 59, 59));
      expect(filter, FeedLogFilter.lastDays(7, now: DateTime(2026, 12, 9, 8)), reason: 'same day, same filter (provider cache key)');
    });

    test('a feeding is sent on its calendar day (noon UTC), one goat or one group', () {
      final json = FeedLogInput(logDate: DateTime(2026, 12, 9, 23, 30), groupName: 'Kids pen', feedType: 'Wanda', quantityKg: '3.5', givenBy: 'Ali').toJson();
      expect(json['logDate'], '2026-12-09T12:00:00.000Z');
      expect(json['animalId'], isNull);
      expect(json['groupName'], 'Kids pen');
    });
  });

  group('Feed log screen', () {
    testWidgets('lists feedings with the total, switches day / week, filters by date', (tester) async {
      final repository = await _pump(tester);
      expect(find.text('Feed log'), findsWidgets); // gold title: face + shadow copy
      expect(find.text('12.50 kg · Wanda'), findsOneWidget);
      expect(find.textContaining('Kids pen'), findsOneWidget);
      expect(find.text('12.50 kg'), findsWidgets);

      await tester.tap(find.text('Per week'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Week of'), findsOneWidget);

      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      expect(repository.lastFilter?.from, isNull, reason: 'All = no date limit');
      expect(tester.takeException(), isNull);
    });

    testWidgets('Urdu: right-to-left, no overflow at 360 dp', (tester) async {
      await _pump(tester, lang: 'ur', width: 360);
      expect(find.text('چارے کا ریکارڈ'), findsWidgets);
      expect(find.text('12.50 کلو · Wanda'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the add form checks the quantity, then saves a group feeding', (tester) async {
      final repository = await _pump(tester);
      await tester.tap(find.text('Add feeding'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, 'Owner Ali'), findsOneWidget, reason: '"Given by" starts with the signed-in name');

      await tester.tap(find.text('Group'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Group name'), 'Kids pen');
      await tester.enterText(find.widgetWithText(TextField, 'Feed type'), 'Wanda');
      await tester.enterText(find.widgetWithText(TextField, 'Quantity (kg)'), '2.555');
      await tester.tap(find.widgetWithText(FilledButton, 'Add'));
      await tester.pumpAndSettle();
      expect(find.textContaining('up to 2 decimals'), findsOneWidget);
      expect(repository.created, isEmpty);

      await tester.enterText(find.widgetWithText(TextField, 'Quantity (kg)'), '2.5');
      await tester.tap(find.widgetWithText(FilledButton, 'Add'));
      await tester.pumpAndSettle();
      expect(repository.created.single.groupName, 'Kids pen');
      expect(repository.created.single.quantityKg, '2.5');
      expect(repository.created.single.givenBy, 'Owner Ali');
    });
  });
}

import 'package:app/core/admin/admin_controller.dart';
import 'package:app/core/admin/admin_models.dart';
import 'package:app/core/admin/admin_repository.dart';
import 'package:app/core/api/api_client.dart';
import 'package:app/core/l10n/active_locale.dart';
import 'package:app/core/l10n/generated/app_localizations.dart';
import 'package:app/features/admin/presentation/admin_screen.dart';
import 'package:app/features/auth/presentation/forgot_password_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'test_helpers.dart';

class _FakeAdminRepository extends AdminRepository {
  _FakeAdminRepository() : super(ApiClient(tokenStorage: InMemoryTokenStorage()));

  @override
  Future<List<AdminWorkspace>> listWorkspaces() async => [
    AdminWorkspace(
      id: 'w1',
      name: 'Farm A',
      slug: 'farm-a',
      isActive: true,
      memberCount: 3,
      createdAt: DateTime(2026, 11, 4),
      ownerEmail: 'owner@example.com',
      ownerName: 'Owner',
      roleBreakdown: const {'OWNER': 1, 'STAFF': 2},
      animalCount: 12,
      landParcelCount: 2,
      transactionCount: 40,
    ),
  ];

  @override
  Future<List<AdminUser>> listUsers() async => [
    AdminUser(
      id: 'u1',
      email: 'owner@example.com',
      fullName: 'Owner',
      globalRole: 'SUPER_ADMIN_OWNER',
      isActive: true,
      mfaEnabled: true,
      createdAt: DateTime(2026, 11, 4),
      preferredLanguage: 'ur',
      workspaces: const [AdminUserWorkspace(id: 'w1', name: 'Farm A', role: 'OWNER')],
    ),
  ];

  @override
  Future<List<SystemLogEntry>> listLogs({String? action}) async => [
    SystemLogEntry(id: 'l1', action: 'admin.workspace.setActive', entityType: 'Workspace', createdAt: DateTime(2026, 12, 1, 9, 30)),
  ];

  @override
  Future<List<FeatureFlag>> listFeatureFlags(String workspaceId) async => const [FeatureFlag(key: 'crops', enabled: true), FeatureFlag(key: 'milk_records', enabled: false)];
}

Future<List<String>> _visibleTexts(WidgetTester tester) async {
  final texts = <String>[];
  for (final element in find.byType(Text).evaluate()) {
    final widget = element.widget as Text;
    final data = widget.data ?? widget.textSpan?.toPlainText();
    if (data != null && data.trim().isNotEmpty) texts.add(data.trim());
  }
  for (final element in find.byType(Tab).evaluate()) {
    final tab = element.widget as Tab;
    if (tab.text != null) texts.add(tab.text!);
  }
  return texts;
}

/// Letters of the user's own data (names, emails, ids) are not UI wording.
final _data = RegExp(r'Owner|(?<![A-Za-z])O(?![A-Za-z])|Farm A|farm-a|owner@example\.com|admin\.workspace\.setActive|Workspace(?= ·)|Rs\.|MFA');
final _latin = RegExp(r'[A-Za-z]');

Future<void> _pump(WidgetTester tester, Widget screen, String lang) async {
  activeLanguageCode = lang;
  tester.view.physicalSize = const Size(1200, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [adminRepositoryProvider.overrideWithValue(_FakeAdminRepository())],
      child: MaterialApp(
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: screen),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('ur');
  });

  for (final lang in ['en', 'ur']) {
    testWidgets('Super Admin Panel in $lang: the section list, all three pages, the role menu and the feature-flags dialog use one language', (tester) async {
      final seen = <String>[];
      // The panel is a vertical list of sections, each on its own page.
      await _pump(tester, const AdminScreen(), lang);
      expect(find.byType(Tab), findsNothing);
      seen.addAll(await _visibleTexts(tester));
      await _pump(tester, const AdminScreen(section: AdminSection.users), lang);
      seen.addAll(await _visibleTexts(tester));
      final roleMenus = find.byIcon(Icons.admin_panel_settings_rounded);
      if (roleMenus.evaluate().isNotEmpty) {
        await tester.tap(roleMenus.first);
        await tester.pumpAndSettle();
        seen.addAll(await _visibleTexts(tester));
        await tester.tapAt(const Offset(4, 4));
        await tester.pumpAndSettle();
      }
      await _pump(tester, const AdminScreen(section: AdminSection.logs), lang);
      seen.addAll(await _visibleTexts(tester));
      await _pump(tester, const AdminScreen(section: AdminSection.workspaces), lang);
      await tester.tap(find.byIcon(Icons.toggle_on_outlined));
      await tester.pumpAndSettle();
      seen.addAll(await _visibleTexts(tester));

      expect(tester.takeException(), isNull);
      expect(seen, isNotEmpty);
      if (lang == 'ur') {
        final leaks = [for (final t in seen) if (_latin.hasMatch(t.replaceAll(_data, ''))) t];
        expect(leaks, isEmpty, reason: 'English in Urdu mode: $leaks');
      } else {
        final arabic = RegExp(r'[؀-ۿ]');
        expect([for (final t in seen) if (arabic.hasMatch(t)) t], isEmpty);
      }
    });

    testWidgets('Forgot password in $lang uses one language and shows validation in it', (tester) async {
      await _pump(tester, const ForgotPasswordScreen(), lang);
      await tester.tap(find.byType(FilledButton).first); // empty email -> validation message
      await tester.pumpAndSettle();
      final texts = await _visibleTexts(tester);
      final l = lookupAppLocalizations(Locale(lang));
      expect(texts, contains(l.fpEnterEmail));
      expect(texts, contains(l.fpTitle));
      if (lang == 'ur') {
        expect([for (final t in texts) if (_latin.hasMatch(t)) t], isEmpty);
      }
    });
  }
}

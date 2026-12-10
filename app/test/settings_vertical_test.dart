import 'package:app/core/api/secure_storage_provider.dart';
import 'package:app/core/auth/account_tier.dart';
import 'package:app/core/auth/auth_controller.dart';
import 'package:app/core/auth/auth_models.dart';
import 'package:app/core/l10n/active_locale.dart';
import 'package:app/core/l10n/generated/app_localizations.dart';
import 'package:app/core/l10n/locale_controller.dart';
import 'package:app/core/layout/home_layout.dart';
import 'package:app/core/layout/tab_layout.dart';
import 'package:app/core/theme/appearance_controller.dart';
import 'package:app/core/theme/chawli_theme.dart';
import 'package:app/core/weather/weather.dart';
import 'package:app/core/workspace/workspace_controller.dart';
import 'package:app/core/workspace/workspace_models.dart';
import 'package:app/features/settings/presentation/settings_screen.dart';
import 'package:app/features/settings/presentation/settings_section_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

class _Auth extends AuthController {
  @override
  AuthState build() => const AuthAuthenticated(
    UserProfile(id: 'u1', email: 'owner@example.com', fullName: 'Owner', globalRole: 'USER', preferredLanguage: 'en', mfaEnabled: false),
  );
}

class _Workspace extends WorkspaceController {
  _Workspace(this.role);
  final String role;

  @override
  WorkspaceState build() {
    final workspace = Workspace(id: 'w1', name: 'Farm A', slug: 'farm-a', myRole: role);
    return WorkspaceSelected(workspace, [workspace]);
  }
}

Future<ProviderContainer> _pump(WidgetTester tester, Widget screen, {AccountTier tier = AccountTier.admin, String role = 'OWNER', String lang = 'en', double width = 390}) async {
  activeLanguageCode = lang;
  // Tall enough that every row of a page is built (lists build lazily).
  tester.view.physicalSize = Size(width, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  addTearDown(Appearance.defaults.apply);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        secureStorageProvider.overrideWithValue(InMemoryTokenStorage()),
        authControllerProvider.overrideWith(_Auth.new),
        accountTierProvider.overrideWithValue(tier),
        workspaceControllerProvider.overrideWith(() => _Workspace(role)),
        // The Dashboard page has a Weather section; with no server in a test, "no location set" (null) is the settled answer.
        weatherForecastProvider.overrideWith((ref) async => null),
      ],
      child: MaterialApp(
        theme: ChawliTheme.build(),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: screen),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(Scaffold)));
}

List<String> _texts(WidgetTester tester) => [
  for (final element in find.byType(Text).evaluate())
    if (((element.widget as Text).data ?? (element.widget as Text).textSpan?.toPlainText())?.trim() case final text? when text.isNotEmpty) text,
];

final _latin = RegExp(r'[A-Za-z]');

void main() {
  group('Settings list', () {
    // Back / Forward live in the app shell (history_buttons_test.dart), not in the list.
    testWidgets('one vertical list: no tab strip, no horizontal scrolling, no row arrows', (tester) async {
      await _pump(tester, const SettingsScreen());
      expect(find.byType(TabBar), findsNothing);
      expect(find.byType(Tab), findsNothing);
      for (final scrollable in tester.widgetList<Scrollable>(find.byType(Scrollable))) {
        expect(scrollable.axisDirection, AxisDirection.down);
      }
      expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);
      expect(find.byIcon(Icons.arrow_forward_ios_rounded), findsNothing);
      expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
      for (final label in ['Languages', 'Themes', 'Designs', 'Fonts', 'Admin Panel', 'Day / Night', 'Touch to move tabs', 'Dashboard customization', 'Startup and home']) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(find.text('Super Admin Panel'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the panels appear by tier', (tester) async {
      await _pump(tester, const SettingsScreen(), tier: AccountTier.client, role: 'VIEWER');
      expect(find.text('Admin Panel'), findsNothing);
      expect(find.text('Super Admin Panel'), findsNothing);
      expect(find.text('Workspace'), findsNothing, reason: 'workspace settings are for those who manage it');
      expect(find.text('Signed in as Client'), findsOneWidget);

      await _pump(tester, const SettingsScreen(), tier: AccountTier.superAdmin);
      expect(find.text('Admin Panel'), findsOneWidget);
      expect(find.text('Super Admin Panel'), findsOneWidget);
    });

    testWidgets('Urdu: right-to-left, no English words', (tester) async {
      await _pump(tester, const SettingsScreen(), lang: 'ur');
      expect(Directionality.of(tester.element(find.byType(ListView).first)), TextDirection.rtl);
      final leaks = [for (final t in _texts(tester)) if (_latin.hasMatch(t)) t];
      expect(leaks, isEmpty, reason: 'English in Urdu mode: $leaks');
    });
  });

  group('new Settings pages', () {
    const pages = [
      SettingsSection.language,
      SettingsSection.startup,
      SettingsSection.themes,
      SettingsSection.dayNight,
      SettingsSection.designs,
      SettingsSection.fonts,
      SettingsSection.dashboard,
      SettingsSection.touchMove,
      SettingsSection.account,
    ];
    for (final lang in ['en', 'ur']) {
      testWidgets('render at 360 dp in $lang without overflow, vertical only', (tester) async {
        for (final section in pages) {
          await _pump(tester, SettingsSectionScreen(section: section), lang: lang, width: 360);
          expect(tester.takeException(), isNull, reason: '${section.id} in $lang');
          // A text field scrolls its own single line sideways; that is not the page scrolling.
          final insideTextFields = find.descendant(of: find.byType(EditableText), matching: find.byType(Scrollable)).evaluate().toSet();
          for (final element in find.byType(Scrollable).evaluate().where((e) => !insideTextFields.contains(e))) {
            expect((element.widget as Scrollable).axisDirection, AxisDirection.down, reason: section.id);
          }
        }
      });
    }

    testWidgets('Themes, Day / Night and Designs change the appearance', (tester) async {
      var container = await _pump(tester, const SettingsSectionScreen(section: SettingsSection.themes));
      await tester.tap(find.text('Onyx leather'));
      await tester.pumpAndSettle();
      expect(container.read(appearanceProvider).variant, ChawliThemeVariant.onyx);

      container = await _pump(tester, const SettingsSectionScreen(section: SettingsSection.dayNight));
      await tester.tap(find.text('Day'));
      await tester.pumpAndSettle();
      expect(container.read(appearanceProvider).isDay, isTrue);

      container = await _pump(tester, const SettingsSectionScreen(section: SettingsSection.designs));
      await tester.tap(find.text('Flat'));
      await tester.pumpAndSettle();
      expect(container.read(appearanceProvider).depth, ChawliDepth.flat);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Reset to the approved design'));
      await tester.pumpAndSettle();
      expect(container.read(appearanceProvider), Appearance.defaults);
    });

    testWidgets('Fonts: choosing a typeface', (tester) async {
      final container = await _pump(tester, const SettingsSectionScreen(section: SettingsSection.fonts));
      await tester.tap(find.text('Playfair Display (serif)'));
      await tester.pumpAndSettle();
      expect(container.read(appearanceProvider).font, ChawliFont.playfair);
    });

    testWidgets('Languages: English is the base; switching to Urdu and back', (tester) async {
      final container = await _pump(tester, const SettingsSectionScreen(section: SettingsSection.language));
      expect(container.read(localeProvider), const Locale('en'));
      expect(find.text('Base language'), findsOneWidget);
      await tester.tap(find.text('اردو'));
      await tester.pumpAndSettle();
      expect(container.read(localeProvider), const Locale('ur'));
      expect(find.byType(Switch), findsOneWidget, reason: 'Start in English');
    });

    testWidgets('Touch to move tabs: the switch unlocks the drag handles', (tester) async {
      final container = await _pump(tester, const SettingsSectionScreen(section: SettingsSection.touchMove));
      expect(container.read(touchMoveTabsProvider), isFalse);
      expect(find.byIcon(Icons.drag_indicator_rounded), findsNothing);
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(container.read(touchMoveTabsProvider), isTrue);
      expect(find.byIcon(Icons.drag_indicator_rounded), findsNWidgets(5));
    });

    testWidgets('Dashboard customization: size, colour, font size and reset', (tester) async {
      final container = await _pump(tester, const SettingsSectionScreen(section: SettingsSection.dashboard));
      final first = container.read(homeLayoutProvider).arrange(homeTileRoutes).first;
      await tester.tap(find.text('Large').first);
      await tester.pumpAndSettle();
      expect(container.read(homeLayoutProvider).sizeOf(first), HomeTileSize.large);
      await tester.tap(find.bySemanticsLabel('Copper').first);
      await tester.pumpAndSettle();
      expect(container.read(homeLayoutProvider).accentOf(first), ChawliAccent.copper);
      await tester.tap(find.text('130%'));
      await tester.pumpAndSettle();
      expect(container.read(homeLayoutProvider).fontScale, 1.3);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Reset dashboard'));
      await tester.pumpAndSettle();
      expect(container.read(homeLayoutProvider), HomeLayout.defaults);
    });
  });
}

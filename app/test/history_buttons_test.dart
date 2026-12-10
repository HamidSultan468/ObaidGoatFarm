import 'package:app/core/accounting/accounting_controller.dart';
import 'package:app/core/api/api_client.dart';
import 'package:app/core/api/secure_storage_provider.dart';
import 'package:app/core/auth/account_tier.dart';
import 'package:app/core/auth/auth_controller.dart';
import 'package:app/core/auth/auth_models.dart';
import 'package:app/core/l10n/active_locale.dart';
import 'package:app/core/l10n/generated/app_localizations.dart';
import 'package:app/core/notifications/notifications.dart' show unreadCountProvider;
import 'package:app/core/offline/connectivity_controller.dart';
import 'package:app/core/offline/outbox_controller.dart';
import 'package:app/core/reminders/reminders_controller.dart';
import 'package:app/core/theme/appearance_controller.dart';
import 'package:app/core/theme/chawli_theme.dart';
import 'package:app/core/workspace/workspace_controller.dart';
import 'package:app/core/workspace/workspace_models.dart';
import 'package:app/features/shell/presentation/app_shell.dart';
import 'package:app/features/shell/presentation/top_bar.dart';
import 'package:app/features/shell/presentation/widgets/global_search_field.dart';
import 'package:app/features/shell/presentation/widgets/history_buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'test_helpers.dart';

const _backKey = ValueKey('history-back');
const _forwardKey = ValueKey('history-forward');

ButtonStyleButton _button(WidgetTester tester, Key key) =>
    tester.widget<ButtonStyleButton>(find.descendant(of: find.byKey(key), matching: find.bySubtype<ButtonStyleButton>()));

double _opacity(WidgetTester tester, Key key) =>
    tester.widget<AnimatedOpacity>(find.descendant(of: find.byKey(key), matching: find.byType(AnimatedOpacity))).opacity;

Widget _app({required Widget home, String lang = 'en'}) => MaterialApp(
  theme: ChawliTheme.build(),
  locale: Locale(lang),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

Future<void> _pumpButtons(
  WidgetTester tester, {
  VoidCallback? onBack,
  VoidCallback? onForward,
  bool compact = false,
  String lang = 'en',
  double width = 390,
}) async {
  activeLanguageCode = lang;
  tester.view.physicalSize = Size(width, 240);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final buttons = compact ? HistoryButtons(compact: true, onBack: onBack, onForward: onForward) : HistoryStrip(onBack: onBack, onForward: onForward);
  await tester.pumpWidget(
    _app(
      lang: lang,
      home: Scaffold(body: Align(alignment: Alignment.bottomCenter, child: buttons)),
    ),
  );
  await tester.pumpAndSettle();
}

const _profile = UserProfile(id: 'u1', email: 'owner@example.com', fullName: 'Owner', globalRole: 'USER', preferredLanguage: 'en', mfaEnabled: false);

class _Auth extends AuthController {
  @override
  AuthState build() => const AuthAuthenticated(_profile);
}

class _Workspace extends WorkspaceController {
  @override
  WorkspaceState build() {
    final workspace = Workspace(id: 'w1', name: 'Farm A', slug: 'farm-a', myRole: 'OWNER');
    return WorkspaceSelected(workspace, [workspace]);
  }
}

class _Page extends StatelessWidget {
  const _Page(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Center(child: Text(label));
}

List<Override> _overrides() => [
  apiClientProvider.overrideWithValue(ApiClient(tokenStorage: InMemoryTokenStorage())),
  secureStorageProvider.overrideWithValue(InMemoryTokenStorage()),
  outboxStoreProvider.overrideWithValue(InMemoryOutboxStore()),
  authControllerProvider.overrideWith(_Auth.new),
  workspaceControllerProvider.overrideWith(_Workspace.new),
  accountTierProvider.overrideWithValue(AccountTier.admin),
  unreadCountProvider.overrideWith((ref) async => 0),
  remindersSyncProvider.overrideWith((ref) async {}),
  recurringAutoRunProvider.overrideWith((ref) async => 0),
  connectivityProvider.overrideWith((ref) => Stream.value(true)),
];

/// The real app shell (phone layout) over simple pages, so the test checks
/// the shell's own wiring of the buttons, the system Back and the shortcuts.
Future<GoRouter> _pumpShell(WidgetTester tester, {String lang = 'en', double width = 390}) async {
  activeLanguageCode = lang;
  tester.view.physicalSize = Size(width, 820);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  addTearDown(Appearance.defaults.apply);
  final router = GoRouter(
    initialLocation: '/dashboard',
    routes: [
      ShellRoute(
        builder: (context, state, child) => AppShell(profile: _profile, child: child),
        routes: [
          GoRoute(path: '/dashboard', builder: (context, state) => const _Page('Home page')),
          GoRoute(path: '/goat-farm', builder: (context, state) => const _Page('Goat page')),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const _Page('Settings page'),
            routes: [GoRoute(path: 'themes', builder: (context, state) => const _Page('Themes page'))],
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: _overrides(),
      child: MaterialApp.router(
        theme: ChawliTheme.build(),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

/// The Android system Back button, as the platform sends it.
Future<void> _systemBack(WidgetTester tester) async {
  final message = const JSONMethodCodec().encodeMethodCall(const MethodCall('popRoute'));
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage('flutter/navigation', message, (_) {});
  await tester.pumpAndSettle();
}

Future<void> _altArrow(WidgetTester tester, LogicalKeyboardKey arrow) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
  await tester.sendKeyEvent(arrow);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
  await tester.pumpAndSettle();
}

void main() {
  group('Back / Forward buttons', () {
    testWidgets('only the available direction is enabled; the other stays in place, dimmed', (tester) async {
      final semantics = tester.ensureSemantics();
      var backs = 0;
      var forwards = 0;
      await _pumpButtons(tester, onBack: () => backs++);

      expect(_button(tester, _backKey).enabled, isTrue);
      expect(_button(tester, _forwardKey).enabled, isFalse);
      expect(_opacity(tester, _backKey), 1);
      expect(_opacity(tester, _forwardKey), lessThan(0.5));
      expect(
        tester.getSemantics(find.descendant(of: find.byKey(_backKey), matching: find.bySubtype<ButtonStyleButton>())),
        isSemantics(label: 'Back', isButton: true, hasEnabledState: true, isEnabled: true),
      );
      expect(
        tester.getSemantics(find.descendant(of: find.byKey(_forwardKey), matching: find.bySubtype<ButtonStyleButton>())),
        isSemantics(label: 'Forward', isButton: true, hasEnabledState: true, isEnabled: false),
      );

      await tester.tap(find.byKey(_backKey));
      await tester.tap(find.byKey(_forwardKey), warnIfMissed: false);
      expect(backs, 1);
      expect(forwards, 0, reason: 'a dimmed button does nothing');
      semantics.dispose();
    });

    testWidgets('a button becoming available moves and resizes nothing', (tester) async {
      await _pumpButtons(tester, onBack: () {});
      final back = tester.getRect(find.byKey(_backKey));
      final forward = tester.getRect(find.byKey(_forwardKey));

      await _pumpButtons(tester, onBack: () {}, onForward: () {});
      expect(_button(tester, _forwardKey).enabled, isTrue);
      expect(tester.getRect(find.byKey(_backKey)), back);
      expect(tester.getRect(find.byKey(_forwardKey)), forward);
    });

    testWidgets('English: Back on the left, Forward on the right', (tester) async {
      await _pumpButtons(tester, onBack: () {}, onForward: () {});
      expect(find.text('Back'), findsOneWidget);
      expect(find.text('Forward'), findsOneWidget);
      expect(tester.getCenter(find.byKey(_backKey)).dx, lessThan(tester.getCenter(find.byKey(_forwardKey)).dx));
    });

    testWidgets('Urdu: Back on the right pointing right, Forward on the left pointing left', (tester) async {
      await _pumpButtons(tester, onBack: () {}, onForward: () {}, lang: 'ur');
      expect(find.text('واپس'), findsOneWidget);
      expect(find.text('آگے'), findsOneWidget);
      expect(tester.getCenter(find.byKey(_backKey)).dx, greaterThan(tester.getCenter(find.byKey(_forwardKey)).dx));
      // The arrows are mirrored by the reading direction.
      expect(Icons.arrow_back_rounded.matchTextDirection, isTrue);
      expect(Icons.arrow_forward_rounded.matchTextDirection, isTrue);
      final arrow = find.descendant(of: find.byKey(_backKey), matching: find.byType(Icon)).first;
      expect(Directionality.of(tester.element(arrow)), TextDirection.rtl);
    });

    for (final lang in ['en', 'ur']) {
      testWidgets('$lang: no overflow on a 320 dp phone with large text', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await _pumpButtons(tester, onBack: () {}, onForward: () {}, lang: lang, width: 320);
        expect(tester.takeException(), isNull);
        final back = tester.getRect(find.byKey(_backKey));
        final forward = tester.getRect(find.byKey(_forwardKey));
        expect(back.overlaps(forward), isFalse);
        for (final rect in [back, forward]) {
          expect(rect.left, greaterThanOrEqualTo(0));
          expect(rect.right, lessThanOrEqualTo(320));
        }
      });
    }

    testWidgets('desktop: icon-only buttons named by their tooltips', (tester) async {
      var forwards = 0;
      await _pumpButtons(tester, onBack: () {}, onForward: () => forwards++, compact: true, width: 1200);
      expect(find.byTooltip('Back'), findsOneWidget);
      expect(find.byTooltip('Forward'), findsOneWidget);
      expect(find.text('Back'), findsNothing);
      await tester.tap(find.byKey(_forwardKey));
      expect(forwards, 1);
    });

  });

  group('App shell wiring (phone)', () {
    testWidgets('Back and Forward step through the visited tabs, dimmed where no page exists', (tester) async {
      final router = await _pumpShell(tester);
      expect(find.text('Home page'), findsOneWidget);
      expect(_button(tester, _backKey).enabled, isFalse, reason: 'Home is the first page');
      expect(_button(tester, _forwardKey).enabled, isFalse);

      router.go('/goat-farm');
      await tester.pumpAndSettle();
      expect(_button(tester, _backKey).enabled, isTrue);
      expect(_button(tester, _forwardKey).enabled, isFalse);

      await tester.tap(find.byKey(_backKey));
      await tester.pumpAndSettle();
      expect(find.text('Home page'), findsOneWidget);
      expect(_button(tester, _backKey).enabled, isFalse);
      expect(_button(tester, _forwardKey).enabled, isTrue);

      await tester.tap(find.byKey(_forwardKey));
      await tester.pumpAndSettle();
      expect(find.text('Goat page'), findsOneWidget);
      expect(_button(tester, _backKey).enabled, isTrue);
      expect(_button(tester, _forwardKey).enabled, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the system Back, Alt+Left and Alt+Right use the same history', (tester) async {
      final router = await _pumpShell(tester);
      router.go('/goat-farm');
      await tester.pumpAndSettle();
      router.go('/settings');
      await tester.pumpAndSettle();
      router.go('/settings/themes');
      await tester.pumpAndSettle();
      expect(find.text('Themes page'), findsOneWidget);

      // On a detail page the router itself closes the page: Forward stays.
      await _systemBack(tester);
      expect(find.text('Settings page'), findsOneWidget);
      expect(_button(tester, _forwardKey).enabled, isTrue);

      await _altArrow(tester, LogicalKeyboardKey.arrowRight);
      expect(find.text('Themes page'), findsOneWidget);

      await _altArrow(tester, LogicalKeyboardKey.arrowLeft);
      expect(find.text('Settings page'), findsOneWidget);

      // On a top-level page the shell handles the system Back.
      await _systemBack(tester);
      expect(find.text('Goat page'), findsOneWidget);
      expect(_button(tester, _forwardKey).enabled, isTrue);
      await tester.tap(find.byKey(_forwardKey));
      await tester.pumpAndSettle();
      expect(find.text('Settings page'), findsOneWidget);
    });

    testWidgets('the strip steps aside while the keyboard is open, and comes back', (tester) async {
      final router = await _pumpShell(tester);
      router.go('/goat-farm');
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(find.byKey(_backKey), findsNothing);
      expect(find.byKey(_forwardKey), findsNothing);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(_button(tester, _backKey).enabled, isTrue);
    });

    for (final lang in ['en', 'ur']) {
      testWidgets('$lang at 360 dp: the strip sits above the bottom bar, mirrored in Urdu, no overflow', (tester) async {
        final router = await _pumpShell(tester, lang: lang, width: 360);
        router.go('/goat-farm');
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final back = tester.getCenter(find.byKey(_backKey)).dx;
        final forward = tester.getCenter(find.byKey(_forwardKey)).dx;
        expect(lang == 'ur' ? back > forward : back < forward, isTrue);
        // Above the bottom navigation, inside the screen.
        final strip = tester.getRect(find.byType(HistoryStrip));
        expect(strip.bottom, lessThanOrEqualTo(820));
        expect(strip.left, greaterThanOrEqualTo(0));
        expect(strip.right, lessThanOrEqualTo(360));
      });
    }
  });

  group('Desktop top bar', () {
    // Window width -> top bar width (the 248 dp side menu takes the rest).
    for (final window in [900.0, 1280.0, 1600.0]) {
      for (final lang in ['en', 'ur']) {
        testWidgets('$lang, ${window.toInt()} px window: Back / Forward at the start, nothing overflows', (tester) async {
          activeLanguageCode = lang;
          tester.view.physicalSize = Size(window - 248, 200);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          var backs = 0;
          await tester.pumpWidget(
            ProviderScope(
              overrides: _overrides(),
              child: _app(
                lang: lang,
                home: Scaffold(
                  body: Align(
                    alignment: Alignment.topCenter,
                    child: TopBar(profile: _profile, onLogout: () {}, onBack: () => backs++),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          expect(find.byTooltip(lang == 'ur' ? 'واپس' : 'Back'), findsOneWidget);
          expect(_button(tester, _backKey).enabled, isTrue);
          expect(_button(tester, _forwardKey).enabled, isFalse);
          final back = tester.getCenter(find.byKey(_backKey)).dx;
          final width = window - 248;
          expect(lang == 'ur' ? back > width - 150 : back < 150, isTrue, reason: 'at the start of the bar');
          await tester.tap(find.byKey(_backKey));
          expect(backs, 1);
          // A roomy window shows the inline search field, a narrow one the search icon.
          expect(find.byType(GlobalSearchField), window >= 1600 ? findsOneWidget : findsNothing);
          // The search field retries loading its data for a few seconds (no
          // server here); let those timers finish after the tree is gone.
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 20));
        });
      }
    }
  });
}

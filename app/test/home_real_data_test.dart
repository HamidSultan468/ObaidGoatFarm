import 'package:app/core/accounting/accounting_controller.dart';
import 'package:app/core/accounting/accounting_models.dart';
import 'package:app/core/accounting/money_format.dart';
import 'package:app/core/api/secure_storage_provider.dart';
import 'package:app/core/auth/account_tier.dart';
import 'package:app/core/branding/branding.dart';
import 'package:app/core/farming_tips/farming_tips.dart';
import 'package:app/core/home/home_alerts.dart';
import 'package:app/core/inventory/inventory.dart';
import 'package:app/core/l10n/generated/app_localizations.dart';
import 'package:app/core/l10n/generated/app_localizations_en.dart';
import 'package:app/core/notifications/notifications.dart';
import 'package:app/core/theme/chawli_theme.dart';
import 'package:app/core/weather/weather.dart';
import 'package:app/core/widgets/chawli_3d.dart';
import 'package:app/core/workspace/workspace_controller.dart';
import 'package:app/core/workspace/workspace_models.dart';
import 'package:app/features/dashboard/presentation/chawli_home_screen.dart';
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

AppNotification _note(String id, String title, String body, DateTime at) =>
    AppNotification(id: id, category: 'FARM_HEALTH', severity: 'INFO', title: title, body: body, createdAt: at);

const _hbl = Account(id: 'a1', code: '1010', name: 'HBL Current', type: 'ASSET', kind: 'BANK', isSystemAccount: false, isActive: true, lastFour: '1234');
const _meezan = Account(id: 'a2', code: '1020', name: 'Meezan', type: 'ASSET', kind: 'BANK', isSystemAccount: false, isActive: true, lastFour: '8976');

WeatherForecast _forecast() => WeatherForecast(
  location: 'Lahore, Pakistan',
  current: const CurrentWeather(temperatureC: 31, humidityPercent: 40, condition: 'Clear'),
  daily: [
    for (var i = 0; i < 4; i++)
      DailyWeather(date: DateTime(2026, 12, 11 + i), maxTemperatureC: 30 - i, minTemperatureC: 15 - i, precipitationChancePercent: 10, condition: 'Clear'),
  ],
);

FarmingTip _tip(String title, String body, DateTime at) =>
    FarmingTip(id: title, category: 'GOAT_FARM', title: title, body: body, isActive: true, createdAt: at);

class _Data {
  _Data({
    this.unread = const [],
    this.low = const [],
    BankSummary? bank,
    this.forecast,
    this.tips = const [],
  }) : bank = bank ?? const BankSummary(lines: [], total: '0.0000');
  final List<AppNotification> unread;
  final List<InventoryItem> low;
  final BankSummary bank;
  final WeatherForecast? forecast;
  final List<FarmingTip> tips;
}

Future<ProviderContainer> _pump(WidgetTester tester, _Data data) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        secureStorageProvider.overrideWithValue(InMemoryTokenStorage()),
        accountTierProvider.overrideWithValue(AccountTier.admin),
        workspaceControllerProvider.overrideWith(_Workspace.new),
        notificationListProvider.overrideWith((ref, unread) async => data.unread),
        lowStockProvider.overrideWith((ref) async => data.low),
        bankSummaryProvider.overrideWith((ref) async => data.bank),
        weatherForecastProvider.overrideWith((ref) async => data.forecast),
        topThreeFarmingTipsProvider.overrideWith((ref) async => data.tips),
        brandPictureProvider.overrideWith((ref, slot) async => null),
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

Finder _card(String semanticStart) => find.byWidgetPredicate((w) => w is Chawli3D && (w.semanticLabel ?? '').startsWith(semanticStart));

void main() {
  group('Home alerts (pure)', () {
    final l10n = AppLocalizationsEn();
    final now = DateTime(2026, 12, 10, 9);

    test('newest unread notifications first, then low stock, at most 4', () {
      final alerts = buildHomeAlerts(
        l10n,
        [_note('1', 'Old', 'b', now.subtract(const Duration(days: 2))), _note('2', 'New', 'b', now), _note('3', 'Mid', 'b', now.subtract(const Duration(days: 1)))],
        const [
          InventoryItem(id: 'i1', name: 'Feed', category: 'FEED', quantity: '3.000', unit: 'kg', lowStockThreshold: '10.000'),
          InventoryItem(id: 'i2', name: 'Salt', category: 'FEED', quantity: '1.000', unit: 'kg', lowStockThreshold: '5.000'),
        ],
      );
      expect(alerts.map((a) => a.title).take(3), ['New', 'Mid', 'Old']);
      expect(alerts, hasLength(4));
      expect(alerts[3].lowStock?.name, 'Feed');
      expect(alerts[3].fallbackRoute, '/inventory');
      expect(alerts[0].fallbackRoute, '/notifications');
    });

    test('nothing unread and nothing low means no alerts (nothing is invented)', () {
      expect(buildHomeAlerts(l10n, const [], const []), isEmpty);
    });
  });

  group('exact money helpers', () {
    test('sumDecimals adds server decimals with no floating point', () {
      expect(sumDecimals(['48240.0000', '12500.5000']), '60740.5000');
      expect(sumDecimals(['0.1000', '0.2000']), '0.3000');
      expect(sumDecimals(['100.0000', '-250.2500']), '-150.2500');
      expect(sumDecimals(const []), '0.0000');
    });

    test('formatCurrencyCompact drops only a ".00"', () {
      expect(formatCurrencyCompact('48240.0000'), 'Rs. 48,240');
      expect(formatCurrencyCompact('12500.5000'), 'Rs. 12,500.50');
    });
  });

  testWidgets('Notifications card: real unread notifications and low stock, no sample text', (tester) async {
    await _pump(
      tester,
      _Data(
        unread: [_note('1', 'PPR vaccine due', 'Goat G-12 on 12 Dec', DateTime(2026, 12, 10))],
        low: const [InventoryItem(id: 'i1', name: 'Wheat feed', category: 'FEED', quantity: '3.000', unit: 'kg', lowStockThreshold: '10.000')],
      ),
    );
    expect(_card('PPR vaccine due'), findsOneWidget);
    expect(_card('Wheat feed'), findsOneWidget);
    expect(find.text('2 new vaccinations'), findsNothing);
    expect(find.text('Leave request pending'), findsNothing);
    expect(find.text('No new notifications'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Notifications card: says "No new notifications" when there are none', (tester) async {
    await _pump(tester, _Data());
    expect(find.text('No new notifications'), findsWidgets);
    expect(find.text('2 new vaccinations'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Bank card: real accounts, last 4 digits, balances and the exact total', (tester) async {
    await _pump(
      tester,
      _Data(
        bank: const BankSummary(
          lines: [BankLine(account: _hbl, balance: '48240.0000'), BankLine(account: _meezan, balance: '12500.5000')],
          total: '60740.5000',
        ),
      ),
    );
    expect(find.textContaining('HBL Current'), findsWidgets);
    expect(find.textContaining('•••• 1234'), findsWidgets);
    expect(find.textContaining('•••• 8976'), findsWidgets);
    expect(find.text('Rs. 48,240'), findsWidgets);
    expect(find.text('Rs. 12,500.50'), findsWidgets);
    expect(find.text('Rs. 60,740.50'), findsWidgets, reason: 'the real total');
    expect(find.textContaining('HDFC'), findsNothing);
    expect(find.text('₹48,240'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Bank card: no bank account yet is said plainly, not faked', (tester) async {
    await _pump(tester, _Data());
    expect(find.text('No bank accounts yet'), findsWidgets);
    expect(find.textContaining('HDFC'), findsNothing);
  });

  testWidgets('Weather card: real temperature for the saved location; the switch hides it', (tester) async {
    final container = await _pump(tester, _Data(forecast: _forecast()));
    expect(find.textContaining('31°C'), findsWidgets);
    expect(find.text('28°C • Partly Cloudy'), findsNothing);
    expect(_card('Weather'), findsOneWidget);

    container.read(weatherOnProvider.notifier).set(false);
    await tester.pumpAndSettle();
    expect(_card('Weather'), findsNothing);
    expect(_card('Tips'), findsOneWidget, reason: 'the other cards stay');
    expect(_card('Shortcut'), findsOneWidget);

    container.read(weatherOnProvider.notifier).set(true);
    await tester.pumpAndSettle();
    expect(_card('Weather'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Weather card: no location asks for one', (tester) async {
    await _pump(tester, _Data());
    expect(find.text('No location set'), findsWidgets);
  });

  testWidgets('Tips card: the newest saved tip, else the built-in tip', (tester) async {
    await _pump(tester, _Data(tips: [_tip('Dry hay in winter', 'Give 2 kg per goat', DateTime(2026, 12, 8)), _tip('Check hooves', 'Trim every month', DateTime(2026, 12, 10))]));
    expect(find.text('Check hooves'), findsWidgets);
    expect(find.text('Winter fodder care'), findsNothing);

    await _pump(tester, _Data());
    expect(find.text('Winter fodder care'), findsWidgets, reason: 'no saved tip: the default tip');
  });
}

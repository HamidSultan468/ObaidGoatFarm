import 'package:app/core/api/secure_storage_provider.dart';
import 'package:app/core/l10n/active_locale.dart';
import 'package:app/core/l10n/generated/app_localizations.dart';
import 'package:app/core/theme/chawli_theme.dart';
import 'package:app/core/weather/weather.dart';
import 'package:app/core/workspace/workspace_controller.dart';
import 'package:app/core/workspace/workspace_models.dart';
import 'package:app/features/settings/presentation/widgets/weather_section.dart';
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

WeatherForecast _forecast(String location) => WeatherForecast(
  location: location,
  current: const CurrentWeather(temperatureC: 13, humidityPercent: 93, condition: 'Partly cloudy'),
  daily: const [],
);

/// Stand-in for the server: one stored location, like the workspace row.
class _FakeWeather extends Fake implements WeatherRepository {
  String? stored;
  final calls = <String>[];
  Object? setError;

  @override
  Future<WeatherForecast?> getForecast(String workspaceId) async => stored == null ? null : _forecast(stored!);

  @override
  Future<WeatherForecast> setLocation(String workspaceId, String location) async {
    calls.add('set $location');
    if (setError != null) throw setError!;
    stored = 'Lahore, Pakistan';
    return _forecast(stored!);
  }

  @override
  Future<void> clearLocation(String workspaceId) async {
    calls.add('clear');
    stored = null;
  }
}

Future<ProviderContainer> _open(WidgetTester tester, _FakeWeather fake, {bool canManage = true}) async {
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
        weatherRepositoryProvider.overrideWithValue(fake),
      ],
      child: MaterialApp(
        theme: ChawliTheme.build(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SingleChildScrollView(child: WeatherSection(canManage: canManage))),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(WeatherSection)));
}

void main() {
  testWidgets('no location yet: the card says so; saving a city stores it and shows the live reading', (tester) async {
    final fake = _FakeWeather();
    await _open(tester, fake);
    expect(find.text('No location set yet'), findsOneWidget);
    expect(find.text('Remove location'), findsNothing);

    await tester.enterText(find.byType(TextField), 'Lahore');
    await tester.tap(find.text('Save location'));
    await tester.pumpAndSettle();
    expect(fake.calls, ['set Lahore']);
    expect(find.text('Lahore, Pakistan'), findsOneWidget);
    expect(find.text('Now: 13°C, Partly cloudy'), findsOneWidget);
    expect(find.text('Location saved: Lahore, Pakistan'), findsOneWidget);

    await tester.tap(find.text('Remove location'));
    await tester.pumpAndSettle();
    expect(fake.calls.last, 'clear');
    expect(find.text('No location set yet'), findsOneWidget);
  });

  testWidgets('an empty city is refused before any request; a failing lookup shows its reason', (tester) async {
    final fake = _FakeWeather()
      ..setError = DioException(
        requestOptions: RequestOptions(path: '/x'),
        response: Response(requestOptions: RequestOptions(path: '/x'), statusCode: 503, data: {'message': 'The weather service could not be reached. Check the internet connection and try again.'}),
      );
    await _open(tester, fake);

    await tester.tap(find.text('Save location'));
    await tester.pump();
    expect(fake.calls, isEmpty);
    expect(find.text('Enter a city first'), findsOneWidget);
    // Let that message leave the screen, otherwise the next one waits in the queue behind it.
    await tester.pump(const Duration(seconds: 5)); // the entry animation ends and the 4 s timer starts
    await tester.pump(const Duration(seconds: 5)); // the timer fires and the message is hidden
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Lahore');
    await tester.tap(find.text('Save location'));
    await tester.pumpAndSettle();
    expect(find.text('No location set yet'), findsOneWidget);
    expect(find.textContaining('could not be reached'), findsOneWidget);
  });

  testWidgets('the switch turns the Home Weather card on and off, and a non-manager cannot change the location', (tester) async {
    final container = await _open(tester, _FakeWeather(), canManage: false);
    expect(container.read(weatherOnProvider), isTrue);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(container.read(weatherOnProvider), isFalse);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(container.read(weatherOnProvider), isTrue);

    expect(find.byType(TextField), findsNothing);
    expect(find.text('Save location'), findsNothing);
    expect(find.text('Only the owner or an admin can change the location.'), findsOneWidget);
  });
}

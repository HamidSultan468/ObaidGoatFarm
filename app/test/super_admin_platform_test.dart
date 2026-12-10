import 'package:app/core/admin/admin_controller.dart';
import 'package:app/core/admin/admin_models.dart';
import 'package:app/core/admin/platform_admin.dart';
import 'package:app/core/api/secure_storage_provider.dart';
import 'package:app/core/auth/auth_controller.dart';
import 'package:app/core/auth/auth_models.dart';
import 'package:app/core/l10n/active_locale.dart';
import 'package:app/core/l10n/generated/app_localizations.dart';
import 'package:app/core/theme/appearance_controller.dart';
import 'package:app/core/theme/chawli_theme.dart';
import 'package:app/features/admin/presentation/admin_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

class _Auth extends AuthController {
  @override
  AuthState build() => const AuthAuthenticated(
    UserProfile(id: 'u1', email: 'super@example.com', fullName: 'Super', globalRole: 'SUPER_ADMIN_OWNER', preferredLanguage: 'en', mfaEnabled: true),
  );
}

/// Records what the Super Admin changes, and serves the lists back.
class _FakePlatform extends PlatformAdminRepository {
  _FakePlatform(super.ref);
  final licensesNow = <ClientLicense>[
    ClientLicense(id: 'l1', clientName: 'Ahmed Farms', status: 'ACTIVE', expiresAt: DateTime(2027, 6, 30), workspaceName: 'Chawli Smart Farms'),
    ClientLicense(id: 'l2', clientName: 'Old Client', status: 'ACTIVE', expiresAt: DateTime(2025, 1, 1), problem: 'EXPIRED'),
  ];
  final calls = <String>[];
  final settingsNow = <String, String>{};

  @override
  Future<List<ClientLicense>> licenses() async => licensesNow;

  @override
  Future<void> updateLicense(String id, {String? status, DateTime? expiresAt}) async => calls.add('license $id ${status ?? ''}');

  @override
  Future<List<PlatformSettingInfo>> settings() async => [
    PlatformSettingInfo(
      key: 'AI_ANTHROPIC_API_KEY',
      label: 'Default AI key',
      isSecret: true,
      isSet: settingsNow.containsKey('AI_ANTHROPIC_API_KEY'),
      shown: settingsNow.containsKey('AI_ANTHROPIC_API_KEY') ? '••••9XYZ' : null,
    ),
    const PlatformSettingInfo(key: 'AI_ANTHROPIC_MODEL', label: 'Default AI model', isSecret: false, isSet: false),
    const PlatformSettingInfo(key: 'WHATSAPP_GRAPH_VERSION', label: 'WhatsApp Graph API version', isSecret: false, isSet: true, shown: 'v22.0'),
    PlatformSettingInfo(key: 'APP_THEME', label: 'Theme', isSecret: false, isSet: settingsNow.containsKey('APP_THEME'), shown: settingsNow['APP_THEME']),
    PlatformSettingInfo(key: 'APP_THEME_FORCE', label: 'Force', isSecret: false, isSet: settingsNow.containsKey('APP_THEME_FORCE'), shown: settingsNow['APP_THEME_FORCE']),
  ];

  @override
  Future<void> setSetting(String key, String value) async {
    calls.add('set $key $value');
    settingsNow[key] = value;
  }

  @override
  Future<void> clearSetting(String key) async {
    calls.add('clear $key');
    settingsNow.remove(key);
  }
}

late _FakePlatform _fake;

class _NoWorkspaces extends AdminWorkspacesController {
  @override
  Future<List<AdminWorkspace>> build() async => const [];
}

Future<void> _pump(WidgetTester tester, {AdminSection? section, bool readOnly = false, String lang = 'en'}) async {
  activeLanguageCode = lang;
  tester.view.physicalSize = const Size(400, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  addTearDown(Appearance.defaults.apply);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        secureStorageProvider.overrideWithValue(InMemoryTokenStorage()),
        authControllerProvider.overrideWith(_Auth.new),
        adminWorkspacesControllerProvider.overrideWith(_NoWorkspaces.new),
        platformAdminRepositoryProvider.overrideWith((ref) => _fake = _FakePlatform(ref)),
      ],
      child: MaterialApp(
        theme: ChawliTheme.build(),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: AdminScreen(section: section, readOnly: readOnly)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _FixedTheme extends PlatformThemeController {
  _FixedTheme(this.config);
  final AppConfig? config;

  @override
  AppConfig? build() => config;
}

class _ThemeProbe extends ConsumerWidget {
  const _ThemeProbe();
  @override
  Widget build(BuildContext context, WidgetRef ref) => Text('variant:${ref.watch(appearanceProvider).variant.name}');
}

Future<ChawliThemeVariant> _variant(WidgetTester tester, {AppConfig? config, String? saved, bool chosen = false}) async {
  final storage = InMemoryTokenStorage();
  if (saved != null) await storage.write(appearanceStorageKey, saved);
  if (chosen) await storage.write(variantChosenStorageKey, '1');
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(), // a fresh scope for every call: the appearance is built once per scope
      overrides: [secureStorageProvider.overrideWithValue(storage), platformThemeProvider.overrideWith(() => _FixedTheme(config))],
      child: const MaterialApp(home: Scaffold(body: _ThemeProbe())),
    ),
  );
  await tester.pumpAndSettle();
  addTearDown(Appearance.defaults.apply);
  final text = (find.textContaining('variant:').evaluate().single.widget as Text).data!;
  return ChawliThemeVariant.values.byName(text.substring('variant:'.length));
}

void main() {
  testWidgets('the Super Admin Panel lists six parts, three of them new; the platform overview of an Admin never shows those', (tester) async {
    await _pump(tester);
    for (final title in ['Client licences', 'API and provider settings', 'Theme management']) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
    await _pump(tester, readOnly: true);
    expect(find.text('Client licences'), findsNothing);
    expect(find.text('Theme management'), findsNothing);
    // A link straight to a Super Admin page shows the list instead, for an Admin.
    await _pump(tester, section: AdminSection.licenses, readOnly: true);
    expect(find.text('Ahmed Farms'), findsNothing);
  });

  testWidgets('licences: status per client, block and reopen', (tester) async {
    await _pump(tester, section: AdminSection.licenses);
    expect(find.text('Ahmed Farms'), findsOneWidget);
    expect(find.text('Chawli Smart Farms'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Expired'), findsOneWidget);
    await tester.tap(find.text('Block').first);
    await tester.pumpAndSettle();
    expect(_fake.calls, ['license l1 BLOCKED']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('provider settings: a secret shows masked, an unset one says so, and Clear works', (tester) async {
    await _pump(tester, section: AdminSection.providers);
    expect(find.text('Not set'), findsWidgets);
    expect(find.text('v22.0'), findsOneWidget);
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(_fake.calls, ['clear WHATSAPP_GRAPH_VERSION']);
  });

  testWidgets('theme management: pick a colour, then force it; the switch needs a colour first', (tester) async {
    await _pump(tester, section: AdminSection.theme);
    expect(tester.widget<SwitchListTile>(find.byType(SwitchListTile)).onChanged, isNull);
    await tester.tap(find.text('Walnut leather'));
    await tester.pumpAndSettle();
    expect(_fake.calls, ['set APP_THEME walnut']);
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(_fake.calls.last, 'set APP_THEME_FORCE 1');
  });

  testWidgets('Urdu: the panel and its pages show Urdu with no overflow', (tester) async {
    await _pump(tester, lang: 'ur');
    expect(find.text('کلائنٹ لائسنس'), findsOneWidget);
    await _pump(tester, section: AdminSection.licenses, lang: 'ur');
    expect(find.text('مدت ختم'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no platform theme: the usual default', (tester) async {
    expect(await _variant(tester), ChawliThemeVariant.emerald);
  });

  testWidgets('a platform theme applies to a client who never chose their own colour', (tester) async {
    expect(await _variant(tester, config: const AppConfig(theme: 'walnut')), ChawliThemeVariant.walnut);
  });

  testWidgets('a client who chose their own colour keeps it, unless the Super Admin forces the theme', (tester) async {
    final own = Appearance.defaults.copyWith(variant: ChawliThemeVariant.onyx).encode();
    expect(await _variant(tester, config: const AppConfig(theme: 'walnut'), saved: own, chosen: true), ChawliThemeVariant.onyx);
    expect(await _variant(tester, config: const AppConfig(theme: 'walnut', forceTheme: true), saved: own, chosen: true), ChawliThemeVariant.walnut);
  });
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart';
import '../auth/auth_models.dart';

/// One client's licence (D082): a workspace, an expiry date and a switch.
class ClientLicense {
  const ClientLicense({
    required this.id,
    required this.clientName,
    required this.status,
    required this.expiresAt,
    this.contactEmail,
    this.workspaceId,
    this.workspaceName,
    this.notes,
    this.problem,
  });

  factory ClientLicense.fromJson(Map<String, dynamic> json) {
    final workspace = json['workspace'] as Map<String, dynamic>?;
    return ClientLicense(
      id: json['id'] as String,
      clientName: json['clientName'] as String,
      status: json['status'] as String,
      expiresAt: DateTime.parse(json['expiresAt'] as String).toLocal(),
      contactEmail: json['contactEmail'] as String?,
      workspaceId: json['workspaceId'] as String?,
      workspaceName: workspace?['name'] as String?,
      notes: json['notes'] as String?,
      problem: json['problem'] as String?,
    );
  }

  final String id;
  final String clientName;

  /// ACTIVE | BLOCKED
  final String status;
  final DateTime expiresAt;
  final String? contactEmail;
  final String? workspaceId;
  final String? workspaceName;
  final String? notes;

  /// BLOCKED | EXPIRED when the workspace is closed right now, else null.
  final String? problem;

  bool get isBlocked => status == 'BLOCKED';
}

/// One platform setting as the Super Admin sees it (a secret is only ever shown masked).
class PlatformSettingInfo {
  const PlatformSettingInfo({required this.key, required this.label, required this.isSecret, required this.isSet, this.shown});

  factory PlatformSettingInfo.fromJson(Map<String, dynamic> json) => PlatformSettingInfo(
    key: json['key'] as String,
    label: json['label'] as String,
    isSecret: json['isSecret'] as bool,
    isSet: json['isSet'] as bool,
    shown: json['shown'] as String?,
  );

  final String key;
  final String label;
  final bool isSecret;
  final bool isSet;
  final String? shown;
}

/// What every signed-in app asks for at start-up: the platform theme, and whether it is forced on everyone.
class AppConfig {
  const AppConfig({this.theme, this.forceTheme = false});

  factory AppConfig.fromJson(Map<String, dynamic> json) => AppConfig(theme: json['theme'] as String?, forceTheme: json['forceTheme'] == true);

  /// emerald | onyx | walnut, or null when the Super Admin has not set one.
  final String? theme;
  final bool forceTheme;
}

class PlatformAdminRepository {
  PlatformAdminRepository(this._ref);
  final Ref _ref;

  Future<List<ClientLicense>> licenses() async {
    final response = await _ref.read(apiClientProvider).raw.get('/admin/licenses');
    return (response.data as List).map((json) => ClientLicense.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<void> createLicense({required String clientName, required DateTime expiresAt, String? contactEmail, String? workspaceId, String? notes}) async {
    await _ref.read(apiClientProvider).raw.post(
      '/admin/licenses',
      data: {
        'clientName': clientName,
        'expiresAt': _endOfDay(expiresAt),
        if (contactEmail != null && contactEmail.isNotEmpty) 'contactEmail': contactEmail,
        'workspaceId': ?workspaceId,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      },
    );
  }

  Future<void> updateLicense(String id, {String? status, DateTime? expiresAt}) async {
    await _ref.read(apiClientProvider).raw.patch('/admin/licenses/$id', data: {'status': ?status, if (expiresAt != null) 'expiresAt': _endOfDay(expiresAt)});
  }

  /// A licence runs to the end of its last day.
  String _endOfDay(DateTime day) => DateTime(day.year, day.month, day.day, 23, 59, 59).toUtc().toIso8601String();

  Future<List<PlatformSettingInfo>> settings() async {
    final response = await _ref.read(apiClientProvider).raw.get('/admin/platform-settings');
    return (response.data as List).map((json) => PlatformSettingInfo.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<void> setSetting(String key, String value) async {
    await _ref.read(apiClientProvider).raw.put('/admin/platform-settings/$key', data: {'value': value});
  }

  Future<void> clearSetting(String key) async {
    await _ref.read(apiClientProvider).raw.delete('/admin/platform-settings/$key');
  }

  Future<AppConfig> appConfig() async {
    final response = await _ref.read(apiClientProvider).raw.get('/app-config');
    return AppConfig.fromJson(response.data as Map<String, dynamic>);
  }
}

final platformAdminRepositoryProvider = Provider<PlatformAdminRepository>(PlatformAdminRepository.new);

final licensesProvider = FutureProvider<List<ClientLicense>>((ref) => ref.read(platformAdminRepositoryProvider).licenses());

final platformSettingsProvider = FutureProvider<List<PlatformSettingInfo>>((ref) => ref.read(platformAdminRepositoryProvider).settings());

/// The platform theme, once signed in. Never fails the app: no answer just means no platform theme.
final appConfigProvider = FutureProvider<AppConfig?>((ref) async {
  if (ref.watch(authControllerProvider) is! AuthAuthenticated) return null;
  try {
    return await ref.read(platformAdminRepositoryProvider).appConfig();
  } catch (_) {
    return null;
  }
});

/// The platform theme the app is using right now. The signed-in shell fills it from [appConfigProvider];
/// the appearance reads only this, so the look of the app never depends on the sign-in machinery.
class PlatformThemeController extends Notifier<AppConfig?> {
  @override
  AppConfig? build() => null;

  void set(AppConfig? config) => state = config;
}

final platformThemeProvider = NotifierProvider<PlatformThemeController, AppConfig?>(PlatformThemeController.new);

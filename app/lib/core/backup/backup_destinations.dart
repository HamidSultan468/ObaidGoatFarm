import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../accounting/accounting_controller.dart';
import '../api/api_client.dart';
import '../auth/auth_controller.dart';
import '../layout/tab_layout.dart';
import '../workspace/workspace_models.dart';
import 'storage/backup_storage_provider.dart';

/// One setting a destination type needs. The form is built from these, so a
/// new destination type on the server needs no new screen code.
class BackupProviderField {
  const BackupProviderField({
    required this.key,
    required this.label,
    required this.type,
    required this.required,
    required this.secret,
    this.placeholder,
    this.defaultValue,
    this.options = const [],
    this.help,
  });

  final String key;
  final String label;

  /// text | password | number | boolean | url | select
  final String type;
  final bool required;
  final bool secret;
  final String? placeholder;
  final String? defaultValue;
  final List<String> options;
  final String? help;

  factory BackupProviderField.fromJson(Map<String, dynamic> json) => BackupProviderField(
    key: json['key'] as String,
    label: json['label'] as String,
    type: json['type'] as String,
    required: json['required'] as bool? ?? false,
    secret: json['secret'] as bool? ?? false,
    placeholder: json['placeholder'] as String?,
    defaultValue: json['defaultValue'] as String?,
    options: (json['options'] as List? ?? const []).cast<String>(),
    help: json['help'] as String?,
  );
}

/// A kind of destination the server supports (Google Drive, S3, WebDAV …).
class BackupProviderInfo {
  const BackupProviderInfo({
    required this.id,
    required this.label,
    required this.kind,
    required this.description,
    required this.oauth,
    required this.available,
    required this.fields,
    this.unavailableReason,
  });

  final String id;
  final String label;

  /// OAUTH_CLOUD | OBJECT_STORE | NETWORK | LOCAL
  final String kind;
  final String description;
  final bool oauth;
  final bool available;
  final String? unavailableReason;
  final List<BackupProviderField> fields;

  factory BackupProviderInfo.fromJson(Map<String, dynamic> json) => BackupProviderInfo(
    id: json['id'] as String,
    label: json['label'] as String,
    kind: json['kind'] as String,
    description: json['description'] as String? ?? '',
    oauth: json['oauth'] as bool? ?? false,
    available: json['available'] as bool? ?? true,
    unavailableReason: json['unavailableReason'] as String?,
    fields: (json['fields'] as List? ?? const []).map((f) => BackupProviderField.fromJson(f as Map<String, dynamic>)).toList(),
  );
}

/// A destination this workspace has set up. Secrets are never sent to the app; [secretsSet] only says which are saved.
class BackupDestination {
  const BackupDestination({
    required this.id,
    required this.providerId,
    required this.isActive,
    required this.status,
    required this.config,
    required this.secretsSet,
    this.label,
    this.accountLabel,
    this.lastTestedAt,
    this.lastTestOk,
    this.lastError,
  });

  final String id;
  final String providerId;
  final String? label;
  final bool isActive;

  /// PENDING_AUTH | NOT_TESTED | CONNECTED | ERROR
  final String status;
  final String? accountLabel;
  final DateTime? lastTestedAt;
  final bool? lastTestOk;
  final String? lastError;
  final Map<String, String> config;
  final List<String> secretsSet;

  bool get isConnected => status == 'CONNECTED';
  bool get needsSignIn => status == 'PENDING_AUTH';
  bool get hasProblem => status == 'ERROR';

  factory BackupDestination.fromJson(Map<String, dynamic> json) => BackupDestination(
    id: json['id'] as String,
    providerId: json['providerId'] as String,
    label: json['label'] as String?,
    isActive: json['isActive'] as bool? ?? true,
    status: json['status'] as String? ?? 'NOT_TESTED',
    accountLabel: json['accountLabel'] as String?,
    lastTestedAt: json['lastTestedAt'] == null ? null : DateTime.tryParse(json['lastTestedAt'] as String),
    lastTestOk: json['lastTestOk'] as bool?,
    lastError: json['lastError'] as String?,
    config: ((json['config'] as Map?) ?? const {}).map((k, v) => MapEntry(k as String, '$v')),
    secretsSet: (json['secretsSet'] as List? ?? const []).cast<String>(),
  );
}

class DestinationTestOutcome {
  const DestinationTestOutcome({required this.result, required this.destination});
  final ConnectionTestResult result;
  final BackupDestination destination;
}

class BackupDestinationRepository {
  BackupDestinationRepository(this._apiClient);
  final ApiClient _apiClient;

  String _base(String ws) => '/workspaces/$ws/backup-destinations';

  Future<List<BackupProviderInfo>> providers(String ws) async {
    final response = await _apiClient.raw.get('${_base(ws)}/providers');
    return (response.data as List).map((j) => BackupProviderInfo.fromJson(j as Map<String, dynamic>)).toList();
  }

  Future<List<BackupDestination>> list(String ws) async {
    final response = await _apiClient.raw.get(_base(ws));
    return (response.data as List).map((j) => BackupDestination.fromJson(j as Map<String, dynamic>)).toList();
  }

  Future<BackupDestination> save(String ws, String providerId, {String? label, required Map<String, String> config, bool? isActive}) async {
    final response = await _apiClient.raw.put(
      '${_base(ws)}/$providerId',
      data: {'label': ?label, 'config': config, 'isActive': ?isActive},
    );
    return BackupDestination.fromJson(response.data as Map<String, dynamic>);
  }

  Future<DestinationTestOutcome> test(String ws, String destinationId) async {
    final response = await _apiClient.raw.post('${_base(ws)}/$destinationId/test');
    final data = response.data as Map<String, dynamic>;
    return DestinationTestOutcome(
      result: ConnectionTestResult.fromJson(data['result'] as Map<String, dynamic>),
      destination: BackupDestination.fromJson(data['destination'] as Map<String, dynamic>),
    );
  }

  /// The browser address where the owner signs in to Google / Dropbox / Microsoft.
  Future<String> startOAuth(String ws, String providerId) async {
    final response = await _apiClient.raw.post('${_base(ws)}/$providerId/oauth/start');
    return (response.data as Map<String, dynamic>)['authUrl'] as String;
  }

  Future<BackupDestination> setActive(String ws, String destinationId, bool isActive) async {
    final response = await _apiClient.raw.post('${_base(ws)}/$destinationId/active', data: {'isActive': isActive});
    return BackupDestination.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> disconnect(String ws, String destinationId) => _apiClient.raw.delete('${_base(ws)}/$destinationId');

  Future<List<StoredBackup>> listRemote(String ws, String destinationId) async {
    final response = await _apiClient.raw.get('${_base(ws)}/$destinationId/backups');
    return (response.data as List).map((j) => StoredBackup.fromJson(j as Map<String, dynamic>)).toList();
  }

  Future<Uint8List> download(String ws, String destinationId, String ref) async {
    final response = await _apiClient.raw.get<List<int>>(
      '${_base(ws)}/$destinationId/download',
      queryParameters: {'ref': ref},
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(response.data!);
  }

  Future<DestinationUploadOutcome> uploadExisting(String ws, String destinationId, String backupId) async {
    final response = await _apiClient.raw.post('${_base(ws)}/$destinationId/upload/$backupId');
    return DestinationUploadOutcome.fromJson(response.data as Map<String, dynamic>);
  }

  /// Returns the NEW workspace the remote backup was restored into.
  Future<Workspace> restore(String ws, String destinationId, String ref) async {
    final response = await _apiClient.raw.post('${_base(ws)}/$destinationId/restore', data: {'ref': ref});
    return Workspace.fromJson((response.data as Map<String, dynamic>)['workspace'] as Map<String, dynamic>);
  }
}

/// A destination (cloud drive, NAS, FTP …) set up on the server, seen through the app's
/// [BackupStorageProvider] interface. The server does the work; no backup bytes pass through the phone
/// unless the owner downloads one.
class ServerDestinationProvider implements BackupStorageProvider {
  ServerDestinationProvider({required this.destination, required this.info, required this.workspaceId, required this.repository});

  final BackupDestination destination;
  final BackupProviderInfo info;
  final String workspaceId;
  final BackupDestinationRepository repository;

  @override
  String get id => destination.id;
  @override
  BackupStorageSide get side => BackupStorageSide.server;
  @override
  bool get canList => true;

  @override
  ConfigValidation validateConfig(Map<String, String> config) {
    final errors = <String, String>{};
    for (final field in info.fields) {
      final value = (config[field.key] ?? '').trim();
      final keepsSaved = field.secret && destination.secretsSet.contains(field.key);
      if (field.required && value.isEmpty && field.defaultValue == null && !keepsSaved) errors[field.key] = '${field.label} is required';
      if (field.type == 'number' && value.isNotEmpty) {
        final n = int.tryParse(value);
        if (n == null || n < 1 || n > 65535) errors[field.key] = '${field.label} must be a number between 1 and 65535';
      }
    }
    return ConfigValidation(valid: errors.isEmpty, errors: errors);
  }

  @override
  Future<ConnectionTestResult> testConnection() async => (await repository.test(workspaceId, destination.id)).result;

  @override
  Future<StoredBackup> uploadBackup({required String backupId, required String fileName, required Future<Uint8List> Function() readBytes}) async {
    final outcome = await repository.uploadExisting(workspaceId, destination.id, backupId);
    if (!outcome.ok) throw StateError(outcome.error ?? 'The upload failed');
    return StoredBackup(ref: fileName, name: fileName, sizeBytes: 0, modifiedAt: DateTime.now());
  }

  @override
  Future<List<StoredBackup>> listBackups() => repository.listRemote(workspaceId, destination.id);

  @override
  Future<Uint8List> downloadBackup(String ref) => repository.download(workspaceId, destination.id, ref);

  @override
  Future<Workspace> restoreBackup(String ref) => repository.restore(workspaceId, destination.id, ref);

  @override
  Future<void> deleteBackup(String ref) async => throw UnsupportedError('Backups at a destination are removed together with the backup on the server');
}

class DestinationUploadOutcome {
  const DestinationUploadOutcome({required this.destinationId, required this.label, required this.ok, this.error});
  final String destinationId;
  final String label;
  final bool ok;
  final String? error;

  factory DestinationUploadOutcome.fromJson(Map<String, dynamic> json) => DestinationUploadOutcome(
    destinationId: json['destinationId'] as String,
    label: json['label'] as String? ?? '',
    ok: json['ok'] as bool,
    error: json['error'] as String?,
  );
}

final backupDestinationRepositoryProvider = Provider<BackupDestinationRepository>((ref) => BackupDestinationRepository(ref.watch(apiClientProvider)));

final backupProviderCatalogProvider = FutureProvider<List<BackupProviderInfo>>((ref) {
  return ref.read(backupDestinationRepositoryProvider).providers(requireWorkspaceId(ref));
});

final backupDestinationsProvider = FutureProvider<List<BackupDestination>>((ref) {
  return ref.read(backupDestinationRepositoryProvider).list(requireWorkspaceId(ref));
});

/// Server destinations of the current workspace, as [BackupStorageProvider]s in one registry.
final backupProviderRegistryProvider = FutureProvider<BackupProviderRegistry>((ref) async {
  final workspaceId = requireWorkspaceId(ref);
  final repository = ref.read(backupDestinationRepositoryProvider);
  final catalog = await ref.watch(backupProviderCatalogProvider.future);
  final destinations = await ref.watch(backupDestinationsProvider.future);
  final byId = {for (final p in catalog) p.id: p};
  return BackupProviderRegistry([
    for (final d in destinations)
      if (byId[d.providerId] != null) ServerDestinationProvider(destination: d, info: byId[d.providerId]!, workspaceId: workspaceId, repository: repository),
  ]);
});

/// Opens an address in the system browser (the OAuth sign-in). A provider so tests can replace it.
final backupUrlOpenerProvider = Provider<Future<bool> Function(Uri)>((ref) => (uri) => launchUrl(uri, mode: LaunchMode.externalApplication));

const _deviceFolderKey = 'backup_device_folder';

/// The folder on this device the owner chose for extra copies; null when none. Kept on the device only.
final deviceBackupFolderProvider = AsyncNotifierProvider<DeviceBackupFolder, String?>(DeviceBackupFolder.new);

class DeviceBackupFolder extends AsyncNotifier<String?> {
  @override
  Future<String?> build() async {
    final saved = await readSavedSetting(ref, _deviceFolderKey);
    return saved == null || saved.isEmpty ? null : saved;
  }

  Future<void> choose(String path) async {
    await saveSetting(ref, _deviceFolderKey, path);
    state = AsyncData(path);
  }

  Future<void> clear() async {
    await saveSetting(ref, _deviceFolderKey, '');
    state = const AsyncData(null);
  }
}

void refreshBackupDestinations(WidgetRef ref) {
  ref.invalidate(backupDestinationsProvider);
  ref.invalidate(backupProviderCatalogProvider);
  ref.invalidate(backupProviderRegistryProvider);
}

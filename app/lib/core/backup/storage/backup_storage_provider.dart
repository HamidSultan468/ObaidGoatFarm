import 'dart:typed_data';

import '../../workspace/workspace_models.dart';

/// Where a copy of a backup is made: by the server (cloud drives, NAS, FTP …)
/// or by this device (a folder, an SD card, a USB drive).
enum BackupStorageSide { server, device }

/// One backup file found at a storage target. [ref] is the target's own
/// handle for it (a file id, a key, a file name).
class StoredBackup {
  const StoredBackup({required this.ref, required this.name, required this.sizeBytes, this.modifiedAt});
  final String ref;
  final String name;
  final int sizeBytes;
  final DateTime? modifiedAt;

  factory StoredBackup.fromJson(Map<String, dynamic> json) => StoredBackup(
    ref: json['ref'] as String,
    name: json['name'] as String,
    sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
    modifiedAt: json['modifiedAt'] == null ? null : DateTime.tryParse(json['modifiedAt'] as String),
  );
}

class ConnectionTestResult {
  const ConnectionTestResult({required this.ok, required this.message, this.accountLabel, this.canRead, this.canWrite});
  final bool ok;

  /// Written by the server / the device check in English; in another language the screen shows its own text.
  final String message;
  final String? accountLabel;
  final bool? canRead;
  final bool? canWrite;

  factory ConnectionTestResult.fromJson(Map<String, dynamic> json) => ConnectionTestResult(
    ok: json['ok'] as bool,
    message: json['message'] as String? ?? '',
    accountLabel: json['accountLabel'] as String?,
    canRead: json['canRead'] as bool?,
    canWrite: json['canWrite'] as bool?,
  );
}

class ConfigValidation {
  const ConfigValidation({required this.valid, this.errors = const {}});
  final bool valid;

  /// Field key → English message.
  final Map<String, String> errors;
}

/// The one interface every backup target implements in the app, mirroring the
/// server's `BackupStorageProvider`: validate the settings, test the
/// connection, upload / list / download / restore / delete. Backup files are
/// already encrypted before any target sees them.
abstract class BackupStorageProvider {
  String get id;
  BackupStorageSide get side;

  /// Whether [listBackups] can see what is stored (a system file-save dialog cannot).
  bool get canList;

  /// Pure check of the typed settings (no I/O).
  ConfigValidation validateConfig(Map<String, String> config);

  /// A real round trip: write a tiny probe, read it back, remove it.
  Future<ConnectionTestResult> testConnection();

  /// Copies one backup to this target. [readBytes] fetches the encrypted file
  /// from the server — a server-side target never calls it (the server
  /// already has the file), a device-side target needs the bytes.
  Future<StoredBackup> uploadBackup({required String backupId, required String fileName, required Future<Uint8List> Function() readBytes});

  /// Newest first.
  Future<List<StoredBackup>> listBackups();

  Future<Uint8List> downloadBackup(String ref);

  /// Verifies the stored file, then restores it into a NEW workspace (the current one is never changed).
  Future<Workspace> restoreBackup(String ref);

  Future<void> deleteBackup(String ref);
}

/// Everything that can store a backup, by id. Built per workspace from the
/// server's destinations plus this device's own targets.
class BackupProviderRegistry {
  BackupProviderRegistry([Iterable<BackupStorageProvider> providers = const []]) {
    providers.forEach(register);
  }

  final Map<String, BackupStorageProvider> _providers = {};

  void register(BackupStorageProvider provider) {
    if (_providers.containsKey(provider.id)) throw StateError('Backup provider ${provider.id} is already registered');
    _providers[provider.id] = provider;
  }

  bool has(String id) => _providers.containsKey(id);
  BackupStorageProvider? find(String id) => _providers[id];
  BackupStorageProvider get(String id) => _providers[id] ?? (throw StateError('Unknown backup provider $id'));
  List<BackupStorageProvider> get all => List.unmodifiable(_providers.values);
  List<BackupStorageProvider> bySide(BackupStorageSide side) => [for (final p in _providers.values) if (p.side == side) p];
}

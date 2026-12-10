import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import '../../workspace/workspace_models.dart';
import '../backup.dart';
import 'backup_storage_provider.dart';

/// Extension of every backup file this app writes.
const backupFileExtension = '.tsmbak';

/// First four bytes of every backup file (see the server's backup-cipher).
const _magic = [0x54, 0x53, 0x4d, 0x42]; // TSMB

bool looksLikeBackup(Uint8List bytes) => bytes.length >= 40 && bytes[0] == _magic[0] && bytes[1] == _magic[1] && bytes[2] == _magic[2] && bytes[3] == _magic[3];

/// A folder on THIS device: the internal storage, a Windows folder, or an SD
/// card / USB drive when the system lets the app write there. Whether it
/// really works is checked by [testConnection] (write, read back, delete),
/// never assumed — Android 11+ often refuses writes outside the app's own
/// folders; the owner is then pointed to [SystemPickerBackupProvider].
class DeviceFolderBackupProvider implements BackupStorageProvider {
  DeviceFolderBackupProvider(this.directory, this._repository);

  static const providerId = 'device-folder';
  final Directory directory;
  final BackupRepository _repository;

  @override
  String get id => providerId;
  @override
  BackupStorageSide get side => BackupStorageSide.device;
  @override
  bool get canList => true;

  @override
  ConfigValidation validateConfig(Map<String, String> config) {
    final path = (config['path'] ?? '').trim();
    if (path.isEmpty) return const ConfigValidation(valid: false, errors: {'path': 'Choose a folder'});
    if (path.contains('\u0000') || path.split(RegExp(r'[\\/]')).contains('..')) {
      return const ConfigValidation(valid: false, errors: {'path': 'The folder path must not contain ..'});
    }
    return const ConfigValidation(valid: true);
  }

  @override
  Future<ConnectionTestResult> testConnection() async {
    final probe = File('${directory.path}${Platform.pathSeparator}.chawli-test-${DateTime.now().microsecondsSinceEpoch}.tmp');
    final data = Uint8List.fromList(List<int>.generate(64, (i) => i));
    try {
      await directory.create(recursive: true);
    } on FileSystemException catch (e) {
      return ConnectionTestResult(ok: false, message: 'The folder cannot be created: ${e.osError?.message ?? e.message}', canRead: false, canWrite: false);
    }
    try {
      await probe.writeAsBytes(data, flush: true);
    } on FileSystemException catch (e) {
      return ConnectionTestResult(ok: false, message: 'The app cannot write to this folder: ${e.osError?.message ?? e.message}', canRead: true, canWrite: false);
    }
    try {
      final back = await probe.readAsBytes();
      if (back.length != data.length || !_same(back, data)) {
        return const ConnectionTestResult(ok: false, message: 'The file read back was different from the file written', canRead: false, canWrite: true);
      }
    } on FileSystemException catch (e) {
      return ConnectionTestResult(ok: false, message: 'The app cannot read from this folder: ${e.osError?.message ?? e.message}', canRead: false, canWrite: true);
    } finally {
      try {
        await probe.delete();
      } on FileSystemException {
        // A leftover hidden probe file is harmless.
      }
    }
    return ConnectionTestResult(ok: true, message: 'The folder works: a test file was written, read back and removed.', accountLabel: directory.path, canRead: true, canWrite: true);
  }

  @override
  Future<StoredBackup> uploadBackup({required String backupId, required String fileName, required Future<Uint8List> Function() readBytes}) async {
    final bytes = await readBytes();
    final name = _safeName(fileName);
    await directory.create(recursive: true);
    final target = File('${directory.path}${Platform.pathSeparator}$name');
    final partial = File('${target.path}.partial');
    // Write then rename: a crash never leaves a half file that looks like a backup.
    await partial.writeAsBytes(bytes, flush: true);
    await partial.rename(target.path);
    return StoredBackup(ref: name, name: name, sizeBytes: bytes.length, modifiedAt: DateTime.now());
  }

  @override
  Future<List<StoredBackup>> listBackups() async {
    if (!await directory.exists()) return const [];
    final found = <StoredBackup>[];
    await for (final entity in directory.list(followLinks: false)) {
      if (entity is! File) continue;
      final name = entity.uri.pathSegments.last;
      if (!name.endsWith(backupFileExtension)) continue;
      final stat = await entity.stat();
      found.add(StoredBackup(ref: name, name: name, sizeBytes: stat.size, modifiedAt: stat.modified));
    }
    found.sort((a, b) => (b.modifiedAt ?? DateTime(0)).compareTo(a.modifiedAt ?? DateTime(0)));
    return found;
  }

  @override
  Future<Uint8List> downloadBackup(String ref) async {
    final file = File('${directory.path}${Platform.pathSeparator}${_safeName(ref)}');
    if (!await file.exists()) throw const FileSystemException('That backup file was not found in the folder');
    return file.readAsBytes();
  }

  @override
  Future<Workspace> restoreBackup(String ref) async {
    final bytes = await downloadBackup(ref);
    if (!looksLikeBackup(bytes)) throw const FileSystemException('This is not a Chawli Smart Farms backup file');
    return _repository.restoreFromFile(bytes, _safeName(ref));
  }

  @override
  Future<void> deleteBackup(String ref) async {
    final file = File('${directory.path}${Platform.pathSeparator}${_safeName(ref)}');
    if (await file.exists()) await file.delete();
  }

  /// A bare file name only — never a path.
  static String _safeName(String name) {
    if (name.isEmpty || name.contains('/') || name.contains('\\') || name == '.' || name == '..' || name.contains('\u0000')) {
      throw const FileSystemException('That file name is not valid');
    }
    return name;
  }

  static bool _same(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// The system's own "save file" / "open file" dialogs: how a backup reaches
/// an SD card or a USB drive on Android and iOS (the system grants the app
/// access to exactly the place the owner picks). It cannot list what is
/// already there, so restoring goes through the file picker.
class SystemPickerBackupProvider implements BackupStorageProvider {
  SystemPickerBackupProvider(this._repository);

  static const providerId = 'device-picker';
  final BackupRepository _repository;

  @override
  String get id => providerId;
  @override
  BackupStorageSide get side => BackupStorageSide.device;
  @override
  bool get canList => false;

  @override
  ConfigValidation validateConfig(Map<String, String> config) => const ConfigValidation(valid: true);

  /// Nothing to connect: the system dialog is always available. The real check happens when the owner picks a place.
  @override
  Future<ConnectionTestResult> testConnection() async => const ConnectionTestResult(ok: true, message: 'Ready. You choose the place each time.', canRead: true, canWrite: true);

  @override
  Future<StoredBackup> uploadBackup({required String backupId, required String fileName, required Future<Uint8List> Function() readBytes}) async {
    final bytes = await readBytes();
    final saved = await FilePicker.saveFile(fileName: fileName, bytes: bytes, mimeType: 'application/octet-stream');
    if (saved == null) throw const FileSystemException('Saving was cancelled');
    return StoredBackup(ref: saved.toString(), name: fileName, sizeBytes: bytes.length, modifiedAt: DateTime.now());
  }

  @override
  Future<List<StoredBackup>> listBackups() async => const [];

  @override
  Future<Uint8List> downloadBackup(String ref) async {
    final picked = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: const ['tsmbak']);
    if (picked == null) throw const FileSystemException('No file was chosen');
    return picked.readAsBytes();
  }

  @override
  Future<Workspace> restoreBackup(String ref) async {
    final picked = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: const ['tsmbak']);
    if (picked == null) throw const FileSystemException('No file was chosen');
    final bytes = await picked.readAsBytes();
    if (!looksLikeBackup(bytes)) throw const FileSystemException('This is not a Chawli Smart Farms backup file');
    return _repository.restoreFromFile(bytes, picked.name);
  }

  @override
  Future<void> deleteBackup(String ref) async => throw UnsupportedError('Delete the file from the file manager');
}

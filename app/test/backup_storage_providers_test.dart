import 'dart:io';
import 'dart:typed_data';

import 'package:app/core/backup/backup.dart';
import 'package:app/core/backup/backup_destinations.dart';
import 'package:app/core/backup/storage/backup_storage_provider.dart';
import 'package:app/core/backup/storage/device_backup_providers.dart';
import 'package:app/core/workspace/workspace_models.dart';
import 'package:flutter_test/flutter_test.dart';

/// A file that looks like a backup (header TSMB + body), as the server writes them.
Uint8List _backupBytes([int size = 200]) => Uint8List.fromList([0x54, 0x53, 0x4d, 0x42, ...List<int>.filled(size, 7)]);

class _FakeBackups extends Fake implements BackupRepository {
  final restored = <String>[];
  @override
  Future<Workspace> restoreFromFile(Uint8List bytes, String fileName) async {
    restored.add(fileName);
    return const Workspace(id: 'new', name: 'Farm (restored)', slug: 'farm-restored', myRole: 'OWNER');
  }
}

class _FakeDestinations extends Fake implements BackupDestinationRepository {
  final calls = <String>[];
  @override
  Future<DestinationTestOutcome> test(String ws, String destinationId) async {
    calls.add('test $destinationId');
    return DestinationTestOutcome(
      result: const ConnectionTestResult(ok: true, message: 'ok', accountLabel: 'farm@example.com'),
      destination: const BackupDestination(id: 'd1', providerId: 'S3', isActive: true, status: 'CONNECTED', config: {}, secretsSet: []),
    );
  }

  @override
  Future<DestinationUploadOutcome> uploadExisting(String ws, String destinationId, String backupId) async {
    calls.add('upload $destinationId $backupId');
    return DestinationUploadOutcome(destinationId: destinationId, label: 'S3', ok: backupId != 'bad');
  }

  @override
  Future<List<StoredBackup>> listRemote(String ws, String destinationId) async => [StoredBackup(ref: 'k/a.tsmbak', name: 'a.tsmbak', sizeBytes: 5)];

  @override
  Future<Workspace> restore(String ws, String destinationId, String ref) async {
    calls.add('restore $ref');
    return const Workspace(id: 'new2', name: 'From cloud', slug: 'from-cloud', myRole: 'OWNER');
  }

  @override
  Future<Uint8List> download(String ws, String destinationId, String ref) async => _backupBytes(10);
}

const _s3 = BackupProviderInfo(
  id: 'S3',
  label: 'Amazon S3 / Cloudflare R2',
  kind: 'OBJECT_STORE',
  description: '',
  oauth: false,
  available: true,
  fields: [
    BackupProviderField(key: 'bucket', label: 'Bucket', type: 'text', required: true, secret: false),
    BackupProviderField(key: 'secretAccessKey', label: 'Secret', type: 'password', required: true, secret: true),
    BackupProviderField(key: 'port', label: 'Port', type: 'number', required: false, secret: false),
  ],
);

void main() {
  group('BackupProviderRegistry', () {
    test('registers, finds and groups providers by side; a duplicate id is refused', () {
      final backups = _FakeBackups();
      final registry = BackupProviderRegistry([SystemPickerBackupProvider(backups), DeviceFolderBackupProvider(Directory.systemTemp, backups)]);
      expect(registry.all.map((p) => p.id), [SystemPickerBackupProvider.providerId, DeviceFolderBackupProvider.providerId]);
      expect(registry.has('device-folder'), isTrue);
      expect(registry.find('nope'), isNull);
      expect(() => registry.get('nope'), throwsStateError);
      expect(registry.bySide(BackupStorageSide.device), hasLength(2));
      expect(registry.bySide(BackupStorageSide.server), isEmpty);
      expect(() => registry.register(SystemPickerBackupProvider(backups)), throwsStateError);
    });
  });

  group('JSON models', () {
    test('a destination keeps settings but only the NAMES of saved secrets', () {
      final d = BackupDestination.fromJson({
        'id': 'd1',
        'providerId': 'S3',
        'label': null,
        'isActive': true,
        'status': 'CONNECTED',
        'accountLabel': 'farm-bucket',
        'lastTestedAt': '2026-12-10T10:00:00.000Z',
        'lastTestOk': true,
        'lastError': null,
        'config': {'bucket': 'farm', 'port': 21},
        'secretsSet': ['secretAccessKey'],
      });
      expect(d.isConnected, isTrue);
      expect(d.config, {'bucket': 'farm', 'port': '21'});
      expect(d.secretsSet, ['secretAccessKey']);
      expect(d.config.containsKey('secretAccessKey'), isFalse);
      expect(BackupDestination.fromJson({'id': 'x', 'providerId': 'GOOGLE_DRIVE', 'status': 'PENDING_AUTH', 'config': {}, 'secretsSet': []}).needsSignIn, isTrue);
    });

    test('the catalogue reads fields, secrets and the "not set up" reason', () {
      final info = BackupProviderInfo.fromJson({
        'id': 'GOOGLE_DRIVE',
        'label': 'Google Drive',
        'kind': 'OAUTH_CLOUD',
        'description': 'd',
        'oauth': true,
        'available': false,
        'unavailableReason': 'The server administrator has not set up this sign-in yet.',
        'fields': [
          {'key': 'password', 'label': 'Password', 'type': 'password', 'required': true, 'secret': true},
        ],
      });
      expect(info.oauth, isTrue);
      expect(info.available, isFalse);
      expect(info.fields.single.secret, isTrue);
    });

    test('a backup answer lists where it was copied and what happened to each destination', () {
      final b = BackupItem.fromJson({
        'id': 'bk1',
        'trigger': 'MANUAL',
        'status': 'COMPLETED',
        'startedAt': '2026-12-10T10:00:00.000Z',
        'copies': [
          {'destinationId': 'd1', 'providerId': 'S3', 'status': 'UPLOADED', 'error': null},
          {'destinationId': 'd2', 'providerId': 'DROPBOX', 'status': 'FAILED', 'error': 'login expired'},
        ],
        'destinations': [
          {'destinationId': 'd1', 'label': 'S3', 'ok': true},
          {'destinationId': 'd2', 'label': 'Dropbox', 'ok': false, 'error': 'login expired'},
        ],
      });
      expect(b.copiesOk, 1);
      expect(b.copiesFailed, 1);
      expect(b.destinationOutcomes.where((o) => !o.ok).single.error, 'login expired');
      // Old answers without these keys still parse.
      expect(BackupItem.fromJson({'id': 'b', 'trigger': 'MANUAL', 'status': 'COMPLETED', 'startedAt': '2026-12-10T10:00:00.000Z'}).copies, isEmpty);
    });
  });

  group('ServerDestinationProvider (through the same interface)', () {
    ServerDestinationProvider make(_FakeDestinations repo, {List<String> secrets = const []}) => ServerDestinationProvider(
      destination: BackupDestination(id: 'd1', providerId: 'S3', isActive: true, status: 'CONNECTED', config: const {}, secretsSet: secrets),
      info: _s3,
      workspaceId: 'w1',
      repository: repo,
    );

    test('validates required fields, numbers, and lets a saved secret stay blank', () {
      final repo = _FakeDestinations();
      final empty = make(repo).validateConfig({});
      expect(empty.valid, isFalse);
      expect(empty.errors.keys, containsAll(['bucket', 'secretAccessKey']));
      expect(make(repo, secrets: ['secretAccessKey']).validateConfig({'bucket': 'b'}).valid, isTrue);
      expect(make(repo).validateConfig({'bucket': 'b', 'secretAccessKey': 's', 'port': '70000'}).errors.keys, ['port']);
    });

    test('test, upload, list, download and restore all go to the server — the phone never holds the backup bytes for a cloud copy', () async {
      final repo = _FakeDestinations();
      final provider = make(repo);
      expect(provider.side, BackupStorageSide.server);
      expect((await provider.testConnection()).accountLabel, 'farm@example.com');
      var bytesRead = false;
      await provider.uploadBackup(backupId: 'bk1', fileName: 'x.tsmbak', readBytes: () async {
        bytesRead = true;
        return _backupBytes();
      });
      expect(bytesRead, isFalse);
      expect(repo.calls, ['test d1', 'upload d1 bk1']);
      expect((await provider.listBackups()).single.name, 'a.tsmbak');
      expect((await provider.restoreBackup('k/a.tsmbak')).name, 'From cloud');
      expect((await provider.downloadBackup('k/a.tsmbak')).length, greaterThan(10));
      await expectLater(provider.deleteBackup('x'), throwsUnsupportedError);
    });

    test('a failed upload is an error, never a silent success', () async {
      final provider = make(_FakeDestinations());
      await expectLater(provider.uploadBackup(backupId: 'bad', fileName: 'x', readBytes: () async => _backupBytes()), throwsStateError);
    });
  });

  group('DeviceFolderBackupProvider (real folder)', () {
    late Directory root;
    late _FakeBackups backups;
    setUp(() async {
      root = await Directory.systemTemp.createTemp('chawli-device-');
      backups = _FakeBackups();
    });
    tearDown(() async => root.delete(recursive: true));

    test('the connection test really writes, reads back and removes a probe file', () async {
      final folder = Directory('${root.path}${Platform.pathSeparator}nested');
      final result = await DeviceFolderBackupProvider(folder, backups).testConnection();
      expect(result.ok, isTrue);
      expect(result.canRead, isTrue);
      expect(result.canWrite, isTrue);
      expect(await folder.list().toList(), isEmpty);
    });

    test('a path that is a FILE (or cannot be written) fails the test with an explanation', () async {
      final blocker = File('${root.path}${Platform.pathSeparator}blocker')..writeAsStringSync('x');
      final result = await DeviceFolderBackupProvider(Directory('${blocker.path}${Platform.pathSeparator}inside'), backups).testConnection();
      expect(result.ok, isFalse);
      expect(result.message, isNotEmpty);
    });

    test('uploads atomically, lists newest first, downloads identical bytes, deletes', () async {
      final provider = DeviceFolderBackupProvider(root, backups);
      final first = _backupBytes(300);
      await provider.uploadBackup(backupId: 'b1', fileName: 'old.tsmbak', readBytes: () async => first);
      await Future<void>.delayed(const Duration(milliseconds: 30));
      await provider.uploadBackup(backupId: 'b2', fileName: 'new.tsmbak', readBytes: () async => _backupBytes(400));
      File('${root.path}${Platform.pathSeparator}notes.txt').writeAsStringSync('ignored');
      final list = await provider.listBackups();
      expect(list.map((b) => b.name), ['new.tsmbak', 'old.tsmbak']);
      expect(await provider.downloadBackup('old.tsmbak'), first);
      expect(root.listSync().any((e) => e.path.endsWith('.partial')), isFalse);
      await provider.deleteBackup('old.tsmbak');
      expect((await provider.listBackups()).map((b) => b.name), ['new.tsmbak']);
    });

    test('only bare file names are accepted — no path tricks', () async {
      final provider = DeviceFolderBackupProvider(root, backups);
      for (final name in ['../escape.tsmbak', 'a/b.tsmbak', r'a\b.tsmbak', '..', '']) {
        await expectLater(provider.uploadBackup(backupId: 'b', fileName: name, readBytes: () async => _backupBytes()), throwsA(isA<FileSystemException>()), reason: name);
        await expectLater(provider.downloadBackup(name), throwsA(isA<FileSystemException>()), reason: name);
      }
    });

    test('restore sends a real backup to the server and refuses a file that is not a backup', () async {
      final provider = DeviceFolderBackupProvider(root, backups);
      await provider.uploadBackup(backupId: 'b', fileName: 'good.tsmbak', readBytes: () async => _backupBytes());
      await provider.uploadBackup(backupId: 'b', fileName: 'junk.tsmbak', readBytes: () async => Uint8List.fromList(List<int>.filled(100, 1)));
      expect((await provider.restoreBackup('good.tsmbak')).name, 'Farm (restored)');
      expect(backups.restored, ['good.tsmbak']);
      await expectLater(provider.restoreBackup('junk.tsmbak'), throwsA(isA<FileSystemException>()));
      expect(backups.restored, ['good.tsmbak']);
      await expectLater(provider.restoreBackup('missing.tsmbak'), throwsA(isA<FileSystemException>()));
    });

    test('validateConfig checks the typed path', () {
      final provider = DeviceFolderBackupProvider(root, backups);
      expect(provider.validateConfig({}).valid, isFalse);
      expect(provider.validateConfig({'path': '/a/../b'}).valid, isFalse);
      expect(provider.validateConfig({'path': root.path}).valid, isTrue);
    });
  });

  group('SystemPickerBackupProvider', () {
    test('cannot list (the system dialog hides what is on the card) and always reports ready', () async {
      final provider = SystemPickerBackupProvider(_FakeBackups());
      expect(provider.canList, isFalse);
      expect(await provider.listBackups(), isEmpty);
      expect((await provider.testConnection()).ok, isTrue);
      expect(provider.side, BackupStorageSide.device);
      await expectLater(provider.deleteBackup('x'), throwsUnsupportedError);
    });
  });

  test('looksLikeBackup checks the TSMB header and a minimum size', () {
    expect(looksLikeBackup(_backupBytes()), isTrue);
    expect(looksLikeBackup(Uint8List.fromList([0x25, 0x50, 0x44, 0x46, ...List<int>.filled(100, 0)])), isFalse);
    expect(looksLikeBackup(Uint8List.fromList([0x54, 0x53, 0x4d, 0x42])), isFalse);
  });
}

import 'package:app/core/api/secure_storage_provider.dart';
import 'package:app/core/backup/backup.dart';
import 'package:app/core/backup/backup_destinations.dart';
import 'package:app/core/backup/storage/backup_storage_provider.dart';
import 'package:app/core/l10n/active_locale.dart';
import 'package:app/core/l10n/generated/app_localizations.dart';
import 'package:app/core/theme/chawli_theme.dart';
import 'package:app/core/workspace/workspace_controller.dart';
import 'package:app/core/workspace/workspace_models.dart';
import 'package:app/features/settings/presentation/widgets/backup_destinations_section.dart';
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

const _s3 = BackupProviderInfo(
  id: 'S3',
  label: 'Amazon S3 / Cloudflare R2',
  kind: 'OBJECT_STORE',
  description: 'Any S3-compatible bucket.',
  oauth: false,
  available: true,
  fields: [
    BackupProviderField(key: 'endpoint', label: 'Endpoint URL', type: 'url', required: false, secret: false),
    BackupProviderField(key: 'bucket', label: 'Bucket', type: 'text', required: true, secret: false),
    BackupProviderField(key: 'accessKeyId', label: 'Access key ID', type: 'text', required: true, secret: false),
    BackupProviderField(key: 'secretAccessKey', label: 'Secret access key', type: 'password', required: true, secret: true),
    BackupProviderField(key: 'forcePathStyle', label: 'Path-style', type: 'boolean', required: false, secret: false, defaultValue: 'true'),
  ],
);
const _google = BackupProviderInfo(id: 'GOOGLE_DRIVE', label: 'Google Drive', kind: 'OAUTH_CLOUD', description: '', oauth: true, available: true, fields: []);
const _onedrive = BackupProviderInfo(
  id: 'ONEDRIVE',
  label: 'Microsoft OneDrive',
  kind: 'OAUTH_CLOUD',
  description: '',
  oauth: true,
  available: false,
  unavailableReason: 'The server administrator has not set up this sign-in yet.',
  fields: [],
);

BackupDestination _dest(String id, String providerId, String status, {String? account, String? error, bool active = true}) =>
    BackupDestination(id: id, providerId: providerId, isActive: active, status: status, accountLabel: account, lastError: error, config: const {}, secretsSet: const []);

/// Stand-in for the server's destinations API.
class _FakeRepo extends Fake implements BackupDestinationRepository {
  _FakeRepo([List<BackupDestination>? initial]) : destinations = initial ?? [];
  final List<BackupDestination> destinations;
  final calls = <String>[];
  final saved = <Map<String, String>>[];
  bool testOk = true;
  String testMessage = 'bucket access denied';

  @override
  Future<List<BackupProviderInfo>> providers(String ws) async => [_google, _onedrive, _s3];

  @override
  Future<List<BackupDestination>> list(String ws) async => List.of(destinations);

  @override
  Future<BackupDestination> save(String ws, String providerId, {String? label, required Map<String, String> config, bool? isActive}) async {
    saved.add(config);
    final d = _dest('d${destinations.length + 1}', providerId, 'NOT_TESTED');
    destinations.add(d);
    return d;
  }

  @override
  Future<DestinationTestOutcome> test(String ws, String destinationId) async {
    calls.add('test $destinationId');
    final index = destinations.indexWhere((d) => d.id == destinationId);
    final updated = _dest(destinationId, destinations[index].providerId, testOk ? 'CONNECTED' : 'ERROR', account: testOk ? 'farm@example.com' : null, error: testOk ? null : testMessage);
    destinations[index] = updated;
    return DestinationTestOutcome(result: ConnectionTestResult(ok: testOk, message: testOk ? 'ok' : testMessage), destination: updated);
  }

  @override
  Future<String> startOAuth(String ws, String providerId) async {
    calls.add('oauth $providerId');
    return 'https://accounts.example.com/auth?state=abc';
  }

  @override
  Future<BackupDestination> setActive(String ws, String destinationId, bool isActive) async {
    calls.add('active $destinationId $isActive');
    final index = destinations.indexWhere((d) => d.id == destinationId);
    destinations[index] = _dest(destinationId, destinations[index].providerId, destinations[index].status, active: isActive);
    return destinations[index];
  }

  @override
  Future<void> disconnect(String ws, String destinationId) async {
    calls.add('disconnect $destinationId');
    destinations.removeWhere((d) => d.id == destinationId);
  }

  @override
  Future<DestinationUploadOutcome> uploadExisting(String ws, String destinationId, String backupId) async {
    calls.add('upload $destinationId $backupId');
    return DestinationUploadOutcome(destinationId: destinationId, label: 'x', ok: true);
  }

  @override
  Future<List<StoredBackup>> listRemote(String ws, String destinationId) async => [
    StoredBackup(ref: 'k/chawli-1.tsmbak', name: 'chawli-1.tsmbak', sizeBytes: 2048, modifiedAt: DateTime(2026, 12, 9)),
  ];
}

BackupStatus _status() => BackupStatus(
  autoBackupEnabled: true,
  retention: 7,
  backupCount: 1,
  backupBytes: 100,
  documentBytes: 0,
  lastSuccessfulBackup: BackupItem(id: 'bk-12345678', trigger: 'MANUAL', status: 'COMPLETED', startedAt: DateTime(2026, 12, 10)),
);

Future<(_FakeRepo, List<Uri>)> _open(
  WidgetTester tester,
  _FakeRepo repo, {
  bool isOwner = true,
  String language = 'en',
  Size size = const Size(360, 800),
}) async {
  activeLanguageCode = language;
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final opened = <Uri>[];
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        secureStorageProvider.overrideWithValue(InMemoryTokenStorage()),
        workspaceControllerProvider.overrideWith(_Workspace.new),
        backupDestinationRepositoryProvider.overrideWithValue(repo),
        backupStatusProvider.overrideWith((ref) async => _status()),
        backupUrlOpenerProvider.overrideWithValue((uri) async {
          opened.add(uri);
          return true;
        }),
      ],
      child: MaterialApp(
        theme: ChawliTheme.build(),
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SingleChildScrollView(child: BackupDestinationsSection(isOwner: isOwner))),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (repo, opened);
}

/// A snackbar queues an animation and a 4 s timer; let both finish so the test ends cleanly.
Future<void> _flushSnack(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pump(const Duration(seconds: 5));
}

/// A few frames, not "settle": while an action is running the section shows a spinner that never stops animating.
Future<void> _pumpFrames(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _menu(WidgetTester tester, int tile, String item, {bool settle = true}) async {
  await tester.tap(find.byTooltip(activeLanguageCode == 'en' ? 'Backup actions' : 'بیک اپ کے اقدامات').at(tile));
  await tester.pumpAndSettle();
  await tester.tap(find.text(item).last);
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await _pumpFrames(tester);
  }
}

void main() {
  tearDown(() => activeLanguageCode = 'en');

  testWidgets('no destinations yet: says so, offers Add, and fits a 360 px phone', (tester) async {
    await _open(tester, _FakeRepo());
    expect(find.text('Backup destinations'), findsOneWidget);
    expect(find.text('No extra destination yet.'), findsOneWidget);
    expect(find.text('Add destination'), findsOneWidget);
    expect(find.text('No folder chosen.'), findsOneWidget);
    expect(find.text('Choose folder'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('lists each destination with its status and account, long text stays inside the card', (tester) async {
    await _open(
      tester,
      _FakeRepo([
        _dest('d1', 'GOOGLE_DRIVE', 'CONNECTED', account: 'a.very.long.farm.owner.address.for.testing@example-farm-company.com'),
        _dest('d2', 'ONEDRIVE', 'PENDING_AUTH'),
        _dest('d3', 'S3', 'ERROR', error: 'S3 storage: access was denied — The request signature we calculated does not match the signature you provided'),
        _dest('d4', 'S3', 'CONNECTED', active: false),
      ]),
    );
    expect(find.text('Google Drive'), findsOneWidget);
    expect(find.text('Connected'), findsOneWidget);
    expect(find.text('Needs sign-in'), findsOneWidget);
    expect(find.text('Problem'), findsOneWidget);
    expect(find.text('Paused'), findsOneWidget);
    expect(find.textContaining('a.very.long.farm.owner'), findsOneWidget);
    expect(find.textContaining('access was denied'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Urdu: Urdu names and statuses, no English server text, no overflow', (tester) async {
    await _open(
      tester,
      _FakeRepo([_dest('d1', 'GOOGLE_DRIVE', 'CONNECTED'), _dest('d3', 'S3', 'ERROR', error: 'access was denied')]),
      language: 'ur',
    );
    expect(find.text('گوگل ڈرائیو'), findsOneWidget);
    expect(find.text('جڑا ہوا'), findsOneWidget);
    expect(find.text('مسئلہ'), findsOneWidget);
    expect(find.textContaining('access was denied'), findsNothing);
    expect(find.text('منزل شامل کریں'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a sign-in type the administrator has not set up is listed but cannot be chosen, with the reason', (tester) async {
    await _open(tester, _FakeRepo());
    await tester.tap(find.text('Add destination'));
    await tester.pumpAndSettle();
    expect(find.text('Choose where to copy backups'), findsOneWidget);
    expect(find.text('Google Drive'), findsOneWidget);
    expect(find.text('Microsoft OneDrive'), findsOneWidget);
    expect(find.text('The server administrator has not set up this sign-in yet.'), findsOneWidget);
    await tester.tap(find.text('Microsoft OneDrive'));
    await tester.pumpAndSettle();
    expect(find.text('Choose where to copy backups'), findsOneWidget, reason: 'a disabled choice does nothing');
    final usable = tester.getTopLeft(find.text('Amazon S3 / Cloudflare R2')).dy;
    final unavailable = tester.getTopLeft(find.text('Microsoft OneDrive')).dy;
    expect(usable, lessThan(unavailable), reason: 'usable types are listed before the ones the server has not set up');
  });

  testWidgets('adding S3: required fields are checked first, then it saves, tests and shows the new destination', (tester) async {
    final (repo, _) = await _open(tester, _FakeRepo());
    await tester.tap(find.text('Add destination'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Amazon S3 / Cloudflare R2'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save and test'));
    await tester.pumpAndSettle();
    expect(repo.saved, isEmpty, reason: 'nothing is sent while required fields are empty');
    expect(find.text('This is required'), findsNWidgets(3));

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(1), 'farm-backups');
    await tester.enterText(fields.at(2), 'AKIAEXAMPLE1234');
    await tester.enterText(fields.at(3), 'super-secret-value');
    await tester.tap(find.text('Save and test'));
    await tester.pumpAndSettle();

    expect(repo.saved.single['bucket'], 'farm-backups');
    expect(repo.saved.single['secretAccessKey'], 'super-secret-value');
    expect(repo.saved.single['forcePathStyle'], 'true');
    expect(repo.calls, ['test d1']);
    expect(find.text('Saved. The connection works.'), findsOneWidget);
    expect(find.text('Connected'), findsOneWidget);
    expect(find.text('super-secret-value'), findsNothing, reason: 'the secret is never shown back');
    await _flushSnack(tester);
  });

  testWidgets('the secret field is hidden while typing', (tester) async {
    await _open(tester, _FakeRepo());
    await tester.tap(find.text('Add destination'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Amazon S3 / Cloudflare R2'));
    await tester.pumpAndSettle();
    final secret = tester.widget<TextField>(find.byType(TextField).at(3));
    expect(secret.obscureText, isTrue);
    expect(secret.textDirection, TextDirection.ltr, reason: 'keys and addresses are always left to right, even in Urdu');
  });

  testWidgets('Google Drive: Add opens the browser sign-in, then Done refreshes the status', (tester) async {
    final repo = _FakeRepo();
    final (_, opened) = await _open(tester, repo);
    await tester.tap(find.text('Add destination'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Google Drive'));
    await _pumpFrames(tester); // the busy spinner animates while the dialog waits, so settle would never end
    expect(repo.calls, ['oauth GOOGLE_DRIVE']);
    expect(opened.single.host, 'accounts.example.com');
    expect(find.text('Finish signing in'), findsOneWidget);
    // The server finishes the sign-in in the background; the app only refreshes.
    repo.destinations.add(_dest('d1', 'GOOGLE_DRIVE', 'CONNECTED', account: 'farm@example.com'));
    await tester.tap(find.text('Done'));
    await _pumpFrames(tester);
    expect(find.text('The connection works.'), findsOneWidget);
    expect(find.text('farm@example.com'), findsOneWidget);
    await _flushSnack(tester);
  });

  testWidgets('Test connection: success says so; a failure shows the reason in English and a plain sentence in Urdu', (tester) async {
    final repo = _FakeRepo([_dest('d1', 'S3', 'NOT_TESTED')]);
    await _open(tester, repo);
    await _menu(tester, 0, 'Test connection');
    expect(find.text('The connection works.'), findsOneWidget);
    await _flushSnack(tester);

    repo.testOk = false;
    await _menu(tester, 0, 'Test connection');
    expect(find.text('The connection failed: bucket access denied'), findsOneWidget);
    expect(find.text('Problem'), findsOneWidget);
    await _flushSnack(tester);
  });

  testWidgets('Urdu failure message has no English text', (tester) async {
    final repo = _FakeRepo([_dest('d1', 'S3', 'NOT_TESTED')])..testOk = false;
    await _open(tester, repo, language: 'ur');
    await _menu(tester, 0, 'کنکشن جانچیں');
    expect(find.text('کنکشن ناکام رہا۔'), findsOneWidget);
    expect(find.textContaining('bucket access denied'), findsNothing);
    await _flushSnack(tester);
  });

  testWidgets('Send latest backup, Pause and Disconnect (with confirmation) all reach the server', (tester) async {
    final repo = _FakeRepo([_dest('d1', 'S3', 'CONNECTED')]);
    await _open(tester, repo);
    await _menu(tester, 0, 'Send latest backup here');
    expect(repo.calls.last, 'upload d1 bk-12345678');
    expect(find.text('Backup sent.'), findsOneWidget);
    await _flushSnack(tester);

    await _menu(tester, 0, 'Pause copies');
    expect(repo.calls.last, 'active d1 false');
    expect(find.text('Paused'), findsOneWidget);

    await _menu(tester, 0, 'Disconnect');
    expect(find.text('Disconnect this destination?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repo.destinations, hasLength(1));
    await _menu(tester, 0, 'Disconnect');
    await tester.tap(find.widgetWithText(FilledButton, 'Disconnect'));
    await tester.pumpAndSettle();
    expect(repo.calls.last, 'disconnect d1');
    expect(find.text('No extra destination yet.'), findsOneWidget);
    await _flushSnack(tester);
  });

  testWidgets('Browse lists the backups at the destination', (tester) async {
    await _open(tester, _FakeRepo([_dest('d1', 'S3', 'CONNECTED')]));
    await _menu(tester, 0, 'Browse and restore');
    expect(find.text('Backups at this destination'), findsNothing, reason: 'the title is the destination name');
    expect(find.text('chawli-1.tsmbak'), findsOneWidget);
    expect(find.text('Restoring always creates a NEW workspace. Your current one is not changed.'), findsOneWidget);
    expect(find.byTooltip('Restore'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('an admin (not the owner) can look and test but not add, edit or disconnect', (tester) async {
    await _open(tester, _FakeRepo([_dest('d1', 'S3', 'CONNECTED')]), isOwner: false);
    expect(find.text('Add destination'), findsNothing);
    await tester.tap(find.byTooltip('Backup actions').first);
    await tester.pumpAndSettle();
    expect(find.text('Test connection'), findsOneWidget);
    expect(find.text('Disconnect'), findsNothing);
    expect(find.text('Edit settings'), findsNothing);
    expect(find.text('Pause copies'), findsNothing);
  });

  testWidgets('a sign-in that expired offers "Sign in again"', (tester) async {
    final repo = _FakeRepo([_dest('d1', 'GOOGLE_DRIVE', 'ERROR', error: 'The sign-in expired')]);
    final (_, opened) = await _open(tester, repo);
    await _menu(tester, 0, 'Sign in again', settle: false);
    expect(repo.calls, ['oauth GOOGLE_DRIVE']);
    expect(opened, hasLength(1));
    await tester.tap(find.text('Done'));
    await _pumpFrames(tester);
    await _flushSnack(tester);
  });

  testWidgets('a server error while loading shows the server reason, not a crash', (tester) async {
    await _open(tester, _BrokenRepo());
    expect(find.text('The backup destination could not be reached'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an unexpected failure while loading falls back to a plain sentence', (tester) async {
    await _open(tester, _BrokenRepo(plain: true));
    expect(find.text('Could not load destinations.'), findsOneWidget);
  });

  testWidgets('Urdu: a server failure while loading is described in Urdu only', (tester) async {
    await _open(tester, _BrokenRepo(), language: 'ur');
    expect(find.textContaining('could not be reached'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

class _BrokenRepo extends _FakeRepo {
  _BrokenRepo({this.plain = false});
  final bool plain;

  @override
  Future<List<BackupDestination>> list(String ws) async => plain ? throw StateError('boom') : throw DioException(
    requestOptions: RequestOptions(path: '/x'),
    response: Response(requestOptions: RequestOptions(path: '/x'), statusCode: 503, data: {'message': 'The backup destination could not be reached'}),
  );
}

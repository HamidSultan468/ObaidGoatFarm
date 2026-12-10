import 'package:app/core/api/secure_storage_provider.dart';
import 'package:app/core/farm/farm_controller.dart';
import 'package:app/core/farm/farm_models.dart';
import 'package:app/core/l10n/generated/app_localizations.dart';
import 'package:app/core/milk_records/milk_records.dart';
import 'package:app/core/theme/chawli_theme.dart';
import 'package:app/core/workspace/workspace_controller.dart';
import 'package:app/core/workspace/workspace_models.dart';
import 'package:app/features/milk_records/presentation/milk_records_screen.dart';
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

/// In-memory stand-in for the server: add, edit and delete change one list, exactly as the API would.
class _FakeMilkRepository implements MilkRecordsRepository {
  final records = <MilkRecord>[];
  final calls = <String>[];
  var _next = 1;

  @override
  Future<List<MilkRecord>> list(String workspaceId, {String? animalId}) async => List.of(records);

  @override
  Future<MilkSummary> summary(String workspaceId, {int days = 30}) async {
    var cents = 0;
    for (final record in records) {
      cents += (double.parse(record.quantityL) * 100).round();
    }
    final total = (cents / 100).toStringAsFixed(2);
    return MilkSummary(totalLiters: total, averagePerDay: total, recordCount: records.length, dayCount: records.isEmpty ? 0 : 1);
  }

  @override
  Future<MilkRecord> create(String workspaceId, {required String animalId, required DateTime recordDate, required String quantityL, String? notes}) async {
    calls.add('create $quantityL');
    final record = MilkRecord(id: 'm${_next++}', animalId: animalId, animalLabel: 'G-001 · Rani', recordDate: recordDate, quantityL: quantityL, notes: notes);
    records.add(record);
    return record;
  }

  @override
  Future<MilkRecord> update(String workspaceId, String recordId, {required String animalId, required DateTime recordDate, required String quantityL, String notes = ''}) async {
    calls.add('update $recordId $quantityL "$notes"');
    final index = records.indexWhere((r) => r.id == recordId);
    final record = MilkRecord(id: recordId, animalId: animalId, animalLabel: 'G-001 · Rani', recordDate: recordDate, quantityL: quantityL, notes: notes.isEmpty ? null : notes);
    records[index] = record;
    return record;
  }

  @override
  Future<void> delete(String workspaceId, String recordId) async {
    calls.add('delete $recordId');
    records.removeWhere((r) => r.id == recordId);
  }
}

const _rani = Animal(id: 'a1', tagNumber: 'G-001', name: 'Rani', sex: 'FEMALE', species: 'GOAT', status: 'ACTIVE', healthStatus: 'HEALTHY', acquisition: 'BORN');

Future<void> _open(WidgetTester tester, _FakeMilkRepository fake) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        secureStorageProvider.overrideWithValue(InMemoryTokenStorage()),
        workspaceControllerProvider.overrideWith(_Workspace.new),
        milkRecordsRepositoryProvider.overrideWithValue(fake),
        herdProvider.overrideWith((ref) async => [_rani]),
      ],
      child: MaterialApp(
        theme: ChawliTheme.build(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: MilkRecordsScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('add, edit and delete a milk record, with the list and the summary following each step', (tester) async {
    final fake = _FakeMilkRepository();
    await _open(tester, fake);
    expect(find.text('No milk records yet.'), findsOneWidget);

    // ADD
    await tester.tap(find.text('Add record'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('G-001 · Rani').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Quantity (liters)'), '2.50');
    await tester.tap(find.widgetWithText(FilledButton, 'Add').last);
    await tester.pumpAndSettle();
    expect(fake.calls, ['create 2.50']);
    expect(find.text('2.50 L — G-001 · Rani'), findsOneWidget);
    expect(find.text('No milk records yet.'), findsNothing);

    // EDIT: the dialog opens filled with the saved values and the corrected quantity replaces the old one.
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit milk record'), findsOneWidget);
    expect(find.widgetWithText(TextField, '2.50'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, '2.50'), '3.40');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(fake.calls.last, 'update m1 3.40 ""');
    expect(find.text('3.40 L — G-001 · Rani'), findsOneWidget);
    expect(find.text('2.50 L — G-001 · Rani'), findsNothing);
    expect(fake.records, hasLength(1));

    // DELETE
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(fake.calls.last, 'delete m1');
    expect(find.text('No milk records yet.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('edit: an empty quantity is refused before anything is sent', (tester) async {
    final fake = _FakeMilkRepository();
    fake.records.add(MilkRecord(id: 'm9', animalId: 'a1', animalLabel: 'G-001 · Rani', recordDate: DateTime(2026, 12, 10), quantityL: '1.00', notes: 'morning'));
    await _open(tester, fake);

    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'morning'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, '1.00'), '');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(fake.calls, isEmpty);
    expect(find.text('Edit milk record'), findsOneWidget);
  });
}

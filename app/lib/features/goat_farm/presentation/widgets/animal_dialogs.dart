import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/accounting/accounting_controller.dart';
import '../../../../core/api/api_error.dart';
import '../../../../core/farm/farm_controller.dart';
import '../../../../core/farm/farm_format.dart';
import '../../../../core/farm/farm_models.dart';
import '../../../../core/l10n/domain_labels.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/farm/farm_repository.dart';
import '../../../../core/offline/outbox_controller.dart';
import '../../../../core/offline/outbox_models.dart';
import '../../../../core/widgets/date_field.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../../../../core/l10n/l10n_context.dart';

final _tagPattern = RegExp(r'^[A-Za-z0-9][A-Za-z0-9\-/.]{0,39}$');
final _weightPattern = RegExp(r'^\d{1,4}(\.\d{1,3})?$');

String? _optional(TextEditingController controller) {
  final text = controller.text.trim();
  return text.isEmpty ? null : text;
}

/// Dropdown of animals filtered by sex, with a "None" entry.
Widget animalPicker({
  required BuildContext context,
  required String label,
  required String? value,
  required List<Animal> animals,
  required ValueChanged<String?> onChanged,
}) {
  return DropdownButtonFormField<String?>(
    initialValue: value,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      DropdownMenuItem<String?>(value: null, child: Text(context.l10n.commonNone)),
      for (final animal in animals)
        DropdownMenuItem<String?>(value: animal.id, child: Text(animal.ref.label, overflow: TextOverflow.ellipsis)),
    ],
    onChanged: onChanged,
  );
}

Widget enumDropdown({
  required BuildContext context,
  required String label,
  required String value,
  required List<String> values,
  required ValueChanged<String> onChanged,
}) {
  return DropdownButtonFormField<String>(
    initialValue: value,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [for (final v in values) DropdownMenuItem(value: v, child: Text(enumLabel(context.l10n, v)))],
    onChanged: (v) => onChanged(v ?? value),
  );
}

class AddAnimalDialog extends ConsumerStatefulWidget {
  const AddAnimalDialog({super.key});

  @override
  ConsumerState<AddAnimalDialog> createState() => _AddAnimalDialogState();
}

class _AddAnimalDialogState extends ConsumerState<AddAnimalDialog> {
  final _tag = TextEditingController();
  final _name = TextEditingController();
  final _breed = TextEditingController();
  final _color = TextEditingController();
  final _ownership = TextEditingController();
  final _diet = TextEditingController();
  final _notes = TextEditingController();
  String _sex = 'FEMALE';
  String _acquisition = 'PURCHASED';
  DateTime? _dateOfBirth;
  DateTime? _acquisitionDate;
  String? _sireId;
  String? _damId;

  @override
  void dispose() {
    for (final c in [_tag, _name, _breed, _color, _ownership, _diet, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final animals = ref.watch(allAnimalsProvider).value ?? const <Animal>[];
    return FormDialog(
      title: context.l10n.adAddTitle,
      submitLabel: context.l10n.commonAdd,
      fallbackError: context.l10n.adAddFallback,
      validate: () => _tagPattern.hasMatch(_tag.text.trim()) ? null : context.l10n.adTagInvalid,
      onSubmit: () async {
        await ref.read(farmRepositoryProvider).createAnimal(requireWorkspaceIdFromWidget(ref), {
          'tagNumber': _tag.text.trim(),
          'sex': _sex,
          'acquisition': _acquisition,
          'name': ?_optional(_name),
          'breed': ?_optional(_breed),
          'color': ?_optional(_color),
          'ownership': ?_optional(_ownership),
          'dietaryRestrictions': ?_optional(_diet),
          'notes': ?_optional(_notes),
          if (_dateOfBirth != null) 'dateOfBirth': apiDate(_dateOfBirth!),
          if (_acquisitionDate != null) 'acquisitionDate': apiDate(_acquisitionDate!),
          'sireId': ?_sireId,
          'damId': ?_damId,
        });
        invalidateFarm(ref);
      },
      children: [
        TextField(controller: _tag, decoration: InputDecoration(labelText: context.l10n.adTagField)),
        TextField(controller: _name, decoration: InputDecoration(labelText: context.l10n.commonName)),
        enumDropdown(context: context, label: context.l10n.adSexField, value: _sex, values: const ['FEMALE', 'MALE'], onChanged: (v) => setState(() => _sex = v)),
        TextField(controller: _breed, decoration: InputDecoration(labelText: context.l10n.adBreedField, hintText: context.l10n.adBreedHint)),
        DateField(
          label: context.l10n.adDobField,
          value: _dateOfBirth,
          lastDate: DateTime.now(),
          onChanged: (d) => setState(() => _dateOfBirth = d),
          onCleared: () => setState(() => _dateOfBirth = null),
        ),
        enumDropdown(
          context: context,
          label: context.l10n.adAcquiredBy,
          value: _acquisition,
          values: const ['PURCHASED', 'BORN_ON_FARM', 'GIFTED', 'OTHER'],
          onChanged: (v) => setState(() => _acquisition = v),
        ),
        DateField(
          label: context.l10n.adAcquisitionDate,
          value: _acquisitionDate,
          lastDate: DateTime.now(),
          onChanged: (d) => setState(() => _acquisitionDate = d),
          onCleared: () => setState(() => _acquisitionDate = null),
        ),
        animalPicker(
          context: context,
          label: context.l10n.adSire,
          value: _sireId,
          animals: animals.where((a) => a.sex == 'MALE').toList(),
          onChanged: (v) => setState(() => _sireId = v),
        ),
        animalPicker(
          context: context,
          label: context.l10n.adDam,
          value: _damId,
          animals: animals.where((a) => a.sex == 'FEMALE').toList(),
          onChanged: (v) => setState(() => _damId = v),
        ),
        TextField(controller: _color, decoration: InputDecoration(labelText: context.l10n.adColor)),
        TextField(controller: _ownership, decoration: InputDecoration(labelText: context.l10n.adOwner)),
        TextField(controller: _diet, decoration: InputDecoration(labelText: context.l10n.adDiet)),
        TextField(controller: _notes, maxLines: 3, decoration: InputDecoration(labelText: context.l10n.commonNotes)),
      ],
    );
  }
}

/// Edits every profile field the detail screen doesn't already expose a
/// dedicated control for (health status has its own chip/menu; lifecycle
/// exit has its own dialog). Uses `If-Match` so a concurrent edit is
/// refused and reloaded rather than silently overwritten (DECISIONS.md D038).
class EditAnimalDialog extends ConsumerStatefulWidget {
  const EditAnimalDialog({super.key, required this.animal});
  final Animal animal;

  @override
  ConsumerState<EditAnimalDialog> createState() => _EditAnimalDialogState();
}

class _EditAnimalDialogState extends ConsumerState<EditAnimalDialog> {
  late final _tag = TextEditingController(text: widget.animal.tagNumber);
  late final _name = TextEditingController(text: widget.animal.name ?? '');
  late final _breed = TextEditingController(text: widget.animal.breed ?? '');
  late final _color = TextEditingController(text: widget.animal.color ?? '');
  late final _ownership = TextEditingController(text: widget.animal.ownership ?? '');
  late final _diet = TextEditingController(text: widget.animal.dietaryRestrictions ?? '');
  late final _notes = TextEditingController(text: widget.animal.notes ?? '');
  late String _sex = widget.animal.sex;
  late String _acquisition = widget.animal.acquisition;
  late DateTime? _dateOfBirth = widget.animal.dateOfBirth;
  late DateTime? _acquisitionDate = widget.animal.acquisitionDate;
  late String? _sireId = widget.animal.sire?.id;
  late String? _damId = widget.animal.dam?.id;

  @override
  void dispose() {
    for (final c in [_tag, _name, _breed, _color, _ownership, _diet, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final animals = ref.watch(allAnimalsProvider).value?.where((a) => a.id != widget.animal.id).toList() ?? const <Animal>[];
    return FormDialog(
      title: l10n.adEditTitle(widget.animal.tagNumber),
      fallbackError: l10n.adEditFallback,
      validate: () => _tagPattern.hasMatch(_tag.text.trim()) ? null : l10n.adTagInvalid,
      onSubmit: () async {
        try {
          await ref
              .read(farmRepositoryProvider)
              .updateAnimal(
                requireWorkspaceIdFromWidget(ref),
                widget.animal.id,
                {
                  'tagNumber': _tag.text.trim(),
                  'sex': _sex,
                  'acquisition': _acquisition,
                  'name': ?_optional(_name),
                  'breed': ?_optional(_breed),
                  'color': ?_optional(_color),
                  'ownership': ?_optional(_ownership),
                  'dietaryRestrictions': ?_optional(_diet),
                  'notes': ?_optional(_notes),
                  if (_dateOfBirth != null) 'dateOfBirth': apiDate(_dateOfBirth!),
                  if (_acquisitionDate != null) 'acquisitionDate': apiDate(_acquisitionDate!),
                  'sireId': ?_sireId,
                  'damId': ?_damId,
                },
                ifMatch: widget.animal.updatedAt,
              );
          invalidateFarm(ref, animalId: widget.animal.id);
        } on DioException catch (error) {
          invalidateFarm(ref, animalId: widget.animal.id);
          if (error.response?.statusCode == 412) {
            throw AppMessageException(l10n.adConflict);
          }
          rethrow;
        }
      },
      children: [
        TextField(controller: _tag, decoration: InputDecoration(labelText: l10n.adTagField)),
        TextField(controller: _name, decoration: InputDecoration(labelText: l10n.commonName)),
        enumDropdown(context: context, label: l10n.adSexField, value: _sex, values: const ['FEMALE', 'MALE'], onChanged: (v) => setState(() => _sex = v)),
        TextField(controller: _breed, decoration: InputDecoration(labelText: l10n.adBreedField, hintText: l10n.adBreedHint)),
        DateField(
          label: l10n.adDobField,
          value: _dateOfBirth,
          lastDate: DateTime.now(),
          onChanged: (d) => setState(() => _dateOfBirth = d),
          onCleared: () => setState(() => _dateOfBirth = null),
        ),
        enumDropdown(
          context: context,
          label: l10n.adAcquiredBy,
          value: _acquisition,
          values: const ['PURCHASED', 'BORN_ON_FARM', 'GIFTED', 'OTHER'],
          onChanged: (v) => setState(() => _acquisition = v),
        ),
        DateField(
          label: l10n.adAcquisitionDate,
          value: _acquisitionDate,
          lastDate: DateTime.now(),
          onChanged: (d) => setState(() => _acquisitionDate = d),
          onCleared: () => setState(() => _acquisitionDate = null),
        ),
        animalPicker(
          context: context,
          label: l10n.adSire,
          value: _sireId,
          animals: animals.where((a) => a.sex == 'MALE').toList(),
          onChanged: (v) => setState(() => _sireId = v),
        ),
        animalPicker(
          context: context,
          label: l10n.adDam,
          value: _damId,
          animals: animals.where((a) => a.sex == 'FEMALE').toList(),
          onChanged: (v) => setState(() => _damId = v),
        ),
        TextField(controller: _color, decoration: InputDecoration(labelText: l10n.adColor)),
        TextField(controller: _ownership, decoration: InputDecoration(labelText: l10n.adOwner)),
        TextField(controller: _diet, decoration: InputDecoration(labelText: l10n.adDiet)),
        TextField(controller: _notes, maxLines: 3, decoration: InputDecoration(labelText: l10n.commonNotes)),
      ],
    );
  }
}

class _HealthTemplate {
  const _HealthTemplate({required this.label, required this.type, required this.description, this.medication, this.nextDueInDays});
  final String label;
  final String type;
  final String description;
  final String? medication;
  final int? nextDueInDays;
}

/// Ready presets so a common visit doesn't need every field typed by hand —
/// tapping one fills type/description/medicine/next-due (in the active
/// language); everything stays editable afterward.
List<_HealthTemplate> _healthTemplates(AppLocalizations l) => [
  _HealthTemplate(label: l.adTplCdt, type: 'VACCINATION', description: l.adTplCdtDesc, medication: l.adTplCdtMed, nextDueInDays: 365),
  _HealthTemplate(label: l.adTplDeworm, type: 'DEWORMING', description: l.adTplDewormDesc, medication: l.adTplDewormMed, nextDueInDays: 90),
  _HealthTemplate(label: l.adTplCheckup, type: 'CHECKUP', description: l.adTplCheckupDesc, nextDueInDays: 180),
  _HealthTemplate(label: l.adTplHoof, type: 'TREATMENT', description: l.adTplHoofDesc, nextDueInDays: 120),
];

class AddHealthRecordDialog extends ConsumerStatefulWidget {
  /// [animalId] is fixed when opened from one animal's own detail screen.
  /// Leave it null when opened from a farm-wide category view (e.g.
  /// Vaccinations) — the dialog then asks which animal the record is for.
  /// [initialType] preselects the type for that category instead of the
  /// default `VACCINATION`.
  const AddHealthRecordDialog({super.key, this.animalId, this.initialType});
  final String? animalId;
  final String? initialType;

  @override
  ConsumerState<AddHealthRecordDialog> createState() => _AddHealthRecordDialogState();
}

class _AddHealthRecordDialogState extends ConsumerState<AddHealthRecordDialog> {
  final _description = TextEditingController();
  final _medication = TextEditingController();
  final _dosage = TextEditingController();
  final _vet = TextEditingController();
  late String _type = widget.initialType ?? 'VACCINATION';
  DateTime _recordDate = DateTime.now().toUtc();
  DateTime? _nextDue;
  String? _selectedAnimalId;

  @override
  void dispose() {
    for (final c in [_description, _medication, _dosage, _vet]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final needsAnimalPicker = widget.animalId == null;
    final animals = needsAnimalPicker ? (ref.watch(allAnimalsProvider).value ?? const <Animal>[]) : const <Animal>[];
    return FormDialog(
      title: l10n.adHealthTitle,
      fallbackError: l10n.adHealthFallback,
      validate: () {
        if (needsAnimalPicker && _selectedAnimalId == null) return l10n.adSelectAnimal;
        if (_description.text.trim().isEmpty) return l10n.adEnterDescription;
        if (_nextDue != null && daysUntil(_nextDue!, _recordDate) < 0) return l10n.adNextDueBefore;
        return null;
      },
      onSubmit: () async {
        final messenger = ScaffoldMessenger.of(context);
        final targetAnimalId = widget.animalId ?? _selectedAnimalId!;
        final result = await ref
            .read(outboxControllerProvider.notifier)
            .submit(
              workspaceId: requireWorkspaceIdFromWidget(ref),
              kind: OutboxKind.animalHealth,
              summary: l10n.adHealthSummary(healthTypeLabel(l10n, _type)),
              animalId: targetAnimalId,
              payload: {
                'type': _type,
                'recordDate': apiDate(_recordDate),
                'description': _description.text.trim(),
                'medication': ?_optional(_medication),
                'dosage': ?_optional(_dosage),
                'veterinarian': ?_optional(_vet),
                if (_nextDue != null) 'nextDueDate': apiDate(_nextDue!),
              },
            );
        switch (result) {
          case OutboxSubmitSynced():
            invalidateFarm(ref, animalId: targetAnimalId);
          case OutboxSubmitQueued():
            messenger.showSnackBar(
              SnackBar(content: Text(l10n.adQueued)),
            );
          case OutboxSubmitRejected(:final message):
            throw AppMessageException(message);
        }
      },
      children: [
        if (needsAnimalPicker) ...[
          animalPicker(context: context, label: l10n.adAnimalField, value: _selectedAnimalId, animals: animals, onChanged: (v) => setState(() => _selectedAnimalId = v)),
          const SizedBox(height: 8),
        ],
        Text(l10n.adQuickTemplates, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final template in _healthTemplates(l10n))
              ActionChip(
                label: Text(template.label),
                onPressed: () => setState(() {
                  _type = template.type;
                  _medication.text = template.medication ?? '';
                  _description.text = template.description;
                  _nextDue = template.nextDueInDays == null ? null : _recordDate.add(Duration(days: template.nextDueInDays!));
                }),
              ),
          ],
        ),
        const SizedBox(height: 8),
        enumDropdown(
          context: context,
          label: l10n.commonType,
          value: _type,
          values: const ['VACCINATION', 'DEWORMING', 'CHECKUP', 'ILLNESS', 'TREATMENT', 'MEDICATION', 'INJURY', 'OTHER'],
          onChanged: (v) => setState(() => _type = v),
        ),
        DateField(label: l10n.commonDate, value: _recordDate, lastDate: DateTime.now(), onChanged: (d) => setState(() => _recordDate = d)),
        TextField(controller: _description, maxLines: 2, decoration: InputDecoration(labelText: l10n.adDescriptionField)),
        TextField(controller: _medication, decoration: InputDecoration(labelText: l10n.adMedicineField)),
        TextField(controller: _dosage, decoration: InputDecoration(labelText: l10n.adDosageField)),
        TextField(controller: _vet, decoration: InputDecoration(labelText: l10n.adVetField)),
        DateField(
          label: l10n.adNextDueField,
          value: _nextDue,
          onChanged: (d) => setState(() => _nextDue = d),
          onCleared: () => setState(() => _nextDue = null),
        ),
      ],
    );
  }
}

class AddWeightDialog extends ConsumerStatefulWidget {
  const AddWeightDialog({super.key, required this.animalId});
  final String animalId;

  @override
  ConsumerState<AddWeightDialog> createState() => _AddWeightDialogState();
}

class _AddWeightDialogState extends ConsumerState<AddWeightDialog> {
  final _weight = TextEditingController();
  DateTime _date = DateTime.now().toUtc();

  @override
  void dispose() {
    _weight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FormDialog(
      title: l10n.adWeightTitle,
      fallbackError: l10n.adWeightFallback,
      validate: () {
        final text = _weight.text.trim();
        if (!_weightPattern.hasMatch(text) || RegExp(r'^0+(\.0+)?$').hasMatch(text)) {
          return l10n.adWeightInvalid;
        }
        return null;
      },
      onSubmit: () async {
        final messenger = ScaffoldMessenger.of(context);
        final result = await ref
            .read(outboxControllerProvider.notifier)
            .submit(
              workspaceId: requireWorkspaceIdFromWidget(ref),
              kind: OutboxKind.animalWeight,
              summary: l10n.adWeightSummary(_weight.text.trim()),
              animalId: widget.animalId,
              payload: {'recordDate': apiDate(_date), 'weightKg': _weight.text.trim()},
            );
        switch (result) {
          case OutboxSubmitSynced():
            invalidateFarm(ref, animalId: widget.animalId);
          case OutboxSubmitQueued():
            messenger.showSnackBar(
              SnackBar(content: Text(l10n.adQueued)),
            );
          case OutboxSubmitRejected(:final message):
            throw AppMessageException(message);
        }
      },
      children: [
        DateField(label: l10n.commonDate, value: _date, lastDate: DateTime.now(), onChanged: (d) => setState(() => _date = d)),
        TextField(
          controller: _weight,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: l10n.adWeightField, suffixText: l10n.adKg),
        ),
      ],
    );
  }
}

class RecordExitDialog extends ConsumerStatefulWidget {
  const RecordExitDialog({super.key, required this.animal});
  final Animal animal;

  @override
  ConsumerState<RecordExitDialog> createState() => _RecordExitDialogState();
}

class _RecordExitDialogState extends ConsumerState<RecordExitDialog> {
  final _reason = TextEditingController();
  String _status = 'SOLD';
  DateTime _date = DateTime.now().toUtc();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FormDialog(
      title: context.l10n.adExitTitle(widget.animal.tagNumber),
      submitLabel: context.l10n.commonConfirm,
      fallbackError: context.l10n.adExitFallback,
      onSubmit: () async {
        await ref.read(farmRepositoryProvider).recordExit(
          requireWorkspaceIdFromWidget(ref),
          widget.animal.id,
          status: _status,
          exitDate: _date,
          reason: _reason.text.trim(),
        );
        invalidateFarm(ref, animalId: widget.animal.id);
      },
      children: [
        Text(context.l10n.adExitWarning),
        enumDropdown(context: context, label: context.l10n.commonStatus, value: _status, values: const ['SOLD', 'DECEASED'], onChanged: (v) => setState(() => _status = v)),
        DateField(label: context.l10n.commonDate, value: _date, lastDate: DateTime.now(), onChanged: (d) => setState(() => _date = d)),
        TextField(controller: _reason, decoration: InputDecoration(labelText: context.l10n.adReasonField)),
      ],
    );
  }
}

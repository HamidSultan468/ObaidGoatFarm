import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/accounting/accounting_controller.dart';
import '../../../../core/api/api_error.dart';
import '../../../../core/farm/farm_repository.dart';
import '../../../../core/land/land.dart';
import '../../../../core/widgets/date_field.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../../../goat_farm/presentation/widgets/animal_dialogs.dart' show enumDropdown;
import '../../../../core/l10n/l10n_context.dart';

final _areaPattern = RegExp(r'^\d{1,12}(\.\d{1,4})?$');

class AddParcelDialog extends ConsumerStatefulWidget {
  const AddParcelDialog({super.key});

  @override
  ConsumerState<AddParcelDialog> createState() => _AddParcelDialogState();
}

class _AddParcelDialogState extends ConsumerState<AddParcelDialog> {
  final _name = TextEditingController();
  final _location = TextEditingController();
  final _survey = TextEditingController();
  final _owner = TextEditingController();
  final _area = TextEditingController();
  final _use = TextEditingController();
  final _leaseTerms = TextEditingController();
  final _notes = TextEditingController();
  String _unit = 'KANAL';
  String _tenure = 'OWNED';
  String? _contactId;
  DateTime? _acquired;
  DateTime? _leaseStart;
  DateTime? _leaseEnd;

  @override
  void dispose() {
    for (final c in [_name, _location, _survey, _owner, _area, _use, _leaseTerms, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _optional(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();

  String? _validate(BuildContext context) {
    if (_name.text.trim().isEmpty) return context.l10n.lnNameRequired;
    final area = _area.text.trim();
    if (!_areaPattern.hasMatch(area) || RegExp(r'^0+(\.0+)?$').hasMatch(area)) return context.l10n.lnAreaInvalid;
    if (_leaseStart != null && _leaseEnd != null && _leaseEnd!.isBefore(_leaseStart!)) return context.l10n.lnLeaseEndBefore;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final contacts = ref.watch(contactsControllerProvider).value ?? const [];
    final leased = _tenure != 'OWNED';
    return FormDialog(
      title: context.l10n.lnAdd,
      submitLabel: context.l10n.commonAdd,
      fallbackError: context.l10n.lnAddFallback,
      validate: () => _validate(context),
      onSubmit: () async {
        await ref.read(landRepositoryProvider).create(requireWorkspaceIdFromWidget(ref), {
          'name': _name.text.trim(),
          'areaValue': _area.text.trim(),
          'areaUnit': _unit,
          'tenure': _tenure,
          'location': ?_optional(_location),
          'surveyNumber': ?_optional(_survey),
          'ownerName': ?_optional(_owner),
          'landUse': ?_optional(_use),
          'notes': ?_optional(_notes),
          if (_acquired != null) 'acquisitionDate': apiDate(_acquired!),
          if (leased) ...{
            'counterpartyContactId': ?_contactId,
            if (_leaseStart != null) 'leaseStartDate': apiDate(_leaseStart!),
            if (_leaseEnd != null) 'leaseEndDate': apiDate(_leaseEnd!),
            'leaseTerms': ?_optional(_leaseTerms),
          },
        });
        invalidateLand(ref);
      },
      children: [
        TextField(controller: _name, decoration: InputDecoration(labelText: context.l10n.lnNameField, hintText: context.l10n.lnNameHint)),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: TextField(
                controller: _area,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: context.l10n.lnAreaField),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(flex: 2, child: enumDropdown(context: context, label: context.l10n.lnUnitField, value: _unit, values: areaUnits, onChanged: (v) => setState(() => _unit = v))),
          ],
        ),
        Text(context.l10n.lnUnitHint, style: Theme.of(context).textTheme.bodySmall),
        TextField(controller: _location, decoration: InputDecoration(labelText: context.l10n.lnLocationField)),
        TextField(controller: _survey, decoration: InputDecoration(labelText: context.l10n.lnSurveyField)),
        enumDropdown(
          context: context,
          label: context.l10n.lnTenureField,
          value: _tenure,
          values: const ['OWNED', 'LEASED_IN', 'LEASED_OUT', 'RENTED_OUT'],
          onChanged: (v) => setState(() => _tenure = v),
        ),
        TextField(controller: _owner, decoration: InputDecoration(labelText: context.l10n.lnOwnerField)),
        TextField(controller: _use, decoration: InputDecoration(labelText: context.l10n.lnUseField, hintText: context.l10n.lnUseHint)),
        DateField(
          label: context.l10n.adAcquisitionDate,
          value: _acquired,
          lastDate: DateTime.now(),
          onChanged: (d) => setState(() => _acquired = d),
          onCleared: () => setState(() => _acquired = null),
        ),
        if (leased) ...[
          DropdownButtonFormField<String?>(
            initialValue: _contactId,
            isExpanded: true,
            decoration: InputDecoration(labelText: _tenure == 'LEASED_IN' ? context.l10n.lnLandlord : context.l10n.lnTenant),
            items: [
              DropdownMenuItem<String?>(value: null, child: Text(context.l10n.commonNone)),
              for (final c in contacts) DropdownMenuItem<String?>(value: c.id, child: Text(c.name, overflow: TextOverflow.ellipsis)),
            ],
            onChanged: (v) => setState(() => _contactId = v),
          ),
          DateField(label: context.l10n.lnLeaseStart, value: _leaseStart, onChanged: (d) => setState(() => _leaseStart = d), onCleared: () => setState(() => _leaseStart = null)),
          DateField(label: context.l10n.lnLeaseEnd, value: _leaseEnd, onChanged: (d) => setState(() => _leaseEnd = d), onCleared: () => setState(() => _leaseEnd = null)),
          TextField(controller: _leaseTerms, maxLines: 2, decoration: InputDecoration(labelText: context.l10n.lnLeaseTerms)),
        ],
        TextField(controller: _notes, maxLines: 2, decoration: InputDecoration(labelText: context.l10n.commonNotes)),
      ],
    );
  }
}

/// Edits every parcel field the detail screen doesn't already expose a
/// dedicated control for (lifecycle status has its own menu). The
/// counterparty contact can't be pre-selected (the parcel only carries its
/// resolved name, not an id) — it defaults to context.l10n.commonNone and is only sent (and
/// so only changed) if the user explicitly picks one; leaving it alone
/// omits the field, so the current counterparty is preserved, never
/// silently cleared. Uses `If-Match` (DECISIONS.md D038) like the status menu.
class EditParcelDialog extends ConsumerStatefulWidget {
  const EditParcelDialog({super.key, required this.parcel});
  final LandParcel parcel;

  @override
  ConsumerState<EditParcelDialog> createState() => _EditParcelDialogState();
}

class _EditParcelDialogState extends ConsumerState<EditParcelDialog> {
  late final _name = TextEditingController(text: widget.parcel.name);
  late final _location = TextEditingController(text: widget.parcel.location ?? '');
  late final _survey = TextEditingController(text: widget.parcel.surveyNumber ?? '');
  late final _owner = TextEditingController(text: widget.parcel.ownerName ?? '');
  late final _area = TextEditingController(text: widget.parcel.areaValue);
  late final _use = TextEditingController(text: widget.parcel.landUse ?? '');
  late final _leaseTerms = TextEditingController(text: widget.parcel.leaseTerms ?? '');
  late final _notes = TextEditingController(text: widget.parcel.notes ?? '');
  late String _unit = widget.parcel.areaUnit;
  late String _tenure = widget.parcel.tenure;
  String? _contactId;
  late DateTime? _acquired = widget.parcel.acquisitionDate;
  late DateTime? _leaseStart = widget.parcel.leaseStartDate;
  late DateTime? _leaseEnd = widget.parcel.leaseEndDate;

  @override
  void dispose() {
    for (final c in [_name, _location, _survey, _owner, _area, _use, _leaseTerms, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _optional(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();

  String? _validate(BuildContext context) {
    if (_name.text.trim().isEmpty) return context.l10n.lnNameRequired;
    final area = _area.text.trim();
    if (!_areaPattern.hasMatch(area) || RegExp(r'^0+(\.0+)?$').hasMatch(area)) return context.l10n.lnAreaInvalid;
    if (_leaseStart != null && _leaseEnd != null && _leaseEnd!.isBefore(_leaseStart!)) return context.l10n.lnLeaseEndBefore;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final contacts = ref.watch(contactsControllerProvider).value ?? const [];
    final leased = _tenure != 'OWNED';
    return FormDialog(
      title: l10n.lnEditTitle(widget.parcel.name),
      fallbackError: l10n.lnEditFallback,
      validate: () => _validate(context),
      onSubmit: () async {
        try {
          await ref.read(landRepositoryProvider).update(
            requireWorkspaceIdFromWidget(ref),
            widget.parcel.id,
            {
              'name': _name.text.trim(),
              'areaValue': _area.text.trim(),
              'areaUnit': _unit,
              'tenure': _tenure,
              'location': ?_optional(_location),
              'surveyNumber': ?_optional(_survey),
              'ownerName': ?_optional(_owner),
              'landUse': ?_optional(_use),
              'notes': ?_optional(_notes),
              if (_acquired != null) 'acquisitionDate': apiDate(_acquired!),
              if (leased) ...{
                'counterpartyContactId': ?_contactId,
                if (_leaseStart != null) 'leaseStartDate': apiDate(_leaseStart!),
                if (_leaseEnd != null) 'leaseEndDate': apiDate(_leaseEnd!),
                'leaseTerms': ?_optional(_leaseTerms),
              },
            },
            ifMatch: widget.parcel.updatedAt,
          );
          invalidateLand(ref, parcelId: widget.parcel.id);
        } on DioException catch (error) {
          invalidateLand(ref, parcelId: widget.parcel.id);
          if (error.response?.statusCode == 412) {
            throw AppMessageException(l10n.lnConflict);
          }
          rethrow;
        }
      },
      children: [
        TextField(controller: _name, decoration: InputDecoration(labelText: l10n.lnNameField, hintText: l10n.lnNameHint)),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: TextField(
                controller: _area,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: l10n.lnAreaField),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(flex: 2, child: enumDropdown(context: context, label: l10n.lnUnitField, value: _unit, values: areaUnits, onChanged: (v) => setState(() => _unit = v))),
          ],
        ),
        TextField(controller: _location, decoration: InputDecoration(labelText: l10n.lnLocationField)),
        TextField(controller: _survey, decoration: InputDecoration(labelText: l10n.lnSurveyField)),
        enumDropdown(
          context: context,
          label: l10n.lnTenureField,
          value: _tenure,
          values: const ['OWNED', 'LEASED_IN', 'LEASED_OUT', 'RENTED_OUT'],
          onChanged: (v) => setState(() => _tenure = v),
        ),
        TextField(controller: _owner, decoration: InputDecoration(labelText: l10n.lnOwnerField)),
        TextField(controller: _use, decoration: InputDecoration(labelText: l10n.lnUseField, hintText: l10n.lnUseHint)),
        DateField(
          label: l10n.adAcquisitionDate,
          value: _acquired,
          lastDate: DateTime.now(),
          onChanged: (d) => setState(() => _acquired = d),
          onCleared: () => setState(() => _acquired = null),
        ),
        if (leased) ...[
          DropdownButtonFormField<String?>(
            initialValue: _contactId,
            isExpanded: true,
            decoration: InputDecoration(labelText: (_tenure == 'LEASED_IN' ? l10n.lnLandlordCurrent : l10n.lnTenantCurrent)(widget.parcel.counterpartyName ?? l10n.lnNoneName)),
            items: [
              DropdownMenuItem<String?>(value: null, child: Text(l10n.lnLeaveUnchanged)),
              for (final c in contacts) DropdownMenuItem<String?>(value: c.id, child: Text(c.name, overflow: TextOverflow.ellipsis)),
            ],
            onChanged: (v) => setState(() => _contactId = v),
          ),
          DateField(label: l10n.lnLeaseStart, value: _leaseStart, onChanged: (d) => setState(() => _leaseStart = d), onCleared: () => setState(() => _leaseStart = null)),
          DateField(label: l10n.lnLeaseEnd, value: _leaseEnd, onChanged: (d) => setState(() => _leaseEnd = d), onCleared: () => setState(() => _leaseEnd = null)),
          TextField(controller: _leaseTerms, maxLines: 2, decoration: InputDecoration(labelText: l10n.lnLeaseTerms)),
        ],
        TextField(controller: _notes, maxLines: 2, decoration: InputDecoration(labelText: l10n.commonNotes)),
      ],
    );
  }
}

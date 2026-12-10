import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/accounting/accounting_controller.dart';
import '../../../../core/accounting/accounting_models.dart';
import '../../../../core/documents/documents.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/land/land.dart';
import '../../../../core/theme/chawli_theme.dart';
import '../../../../core/widgets/chawli_3d.dart';
import '../../../../core/widgets/chawli_page.dart';
import '../../../../core/widgets/date_field.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../../../goat_farm/presentation/widgets/animal_dialogs.dart' show enumDropdown;

final _moneyPattern = RegExp(r'^\d{1,14}(\.\d{1,2})?$');
final _areaPattern = RegExp(r'^\d{1,12}(\.\d{1,4})?$');

/// An amount (at most 2 decimals) as whole paisa, for exact comparisons.
int amountInPaisa(String amount) {
  final parts = amount.split('.');
  final fraction = parts.length > 1 ? parts[1].padRight(2, '0') : '00';
  return int.parse(parts[0]) * 100 + int.parse(fraction);
}

/// Land a deal can sell or lease out: active and not itself leased in.
bool _ownLand(LandParcel p) => p.status == 'ACTIVE' && p.tenure != 'LEASED_IN';

/// Opens the chooser of the three land templates (DECISIONS.md D075).
Future<void> showLandTemplates(BuildContext context) async {
  final l10n = context.l10n;
  final kind = await showModalBottomSheet<LandDealKind>(
    context: context,
    // Above the bottom navigation and the Back / Forward strip, not inside the page.
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Text(l10n.ldChooseTitle, style: chawliSectionTitleStyle(Theme.of(sheetContext))),
          const SizedBox(height: 8),
          for (final (kind, icon, title, subtitle) in [
            (LandDealKind.buy, Icons.add_home_work_rounded, l10n.ldBuy, l10n.ldBuySub),
            (LandDealKind.sell, Icons.sell_rounded, l10n.ldSell, l10n.ldSellSub),
            (LandDealKind.lease, Icons.handshake_rounded, l10n.ldLease, l10n.ldLeaseSub),
          ])
            ListTile(
              leading: Chawli3DIcon(icon, size: 28),
              title: Text(title),
              subtitle: Text(subtitle),
              onTap: () => Navigator.pop(sheetContext, kind),
            ),
        ],
      ),
    ),
  );
  if (kind == null || !context.mounted) return;
  await showDialog<bool>(context: context, builder: (_) => LandDealDialog(kind: kind));
}

class _PickedDocument {
  const _PickedDocument(this.name, this.bytes);
  final String name;
  final Uint8List bytes;
}

/// One land template: buy, sell or lease. Saves the parcel and its ledger
/// entry on the server in one step, then uploads the chosen papers to the parcel.
class LandDealDialog extends ConsumerStatefulWidget {
  const LandDealDialog({super.key, required this.kind});
  final LandDealKind kind;

  @override
  ConsumerState<LandDealDialog> createState() => _LandDealDialogState();
}

class _LandDealDialogState extends ConsumerState<LandDealDialog> {
  final _price = TextEditingController();
  final _party = TextEditingController();
  final _paidNow = TextEditingController();
  final _docNumber = TextEditingController();
  final _notes = TextEditingController();
  final _name = TextEditingController();
  final _khasra = TextEditingController();
  final _areaValue = TextEditingController();
  final _location = TextEditingController();
  final _terms = TextEditingController();
  DateTime _date = DateTime.now();
  DateTime _leaseStart = DateTime.now();
  DateTime _leaseEnd = DateTime.now().add(const Duration(days: 364));
  String _unit = 'KANAL';
  String? _accountId;
  String? _parcelId;
  bool _leaseOut = true;
  final _documents = <_PickedDocument>[];

  bool get _isBuy => widget.kind == LandDealKind.buy;
  bool get _isSell => widget.kind == LandDealKind.sell;
  bool get _isLease => widget.kind == LandDealKind.lease;

  /// Buying, or taking new land on lease, creates a parcel.
  bool get _newParcel => _isBuy || (_isLease && !_leaseOut && _parcelId == null);

  /// Money comes in when selling or giving land on lease.
  bool get _moneyIn => _isSell || (_isLease && _leaseOut);

  @override
  void dispose() {
    for (final c in [_price, _party, _paidNow, _docNumber, _notes, _name, _khasra, _areaValue, _location, _terms]) {
      c.dispose();
    }
    super.dispose();
  }

  String _iso(DateTime d) => DateTime.utc(d.year, d.month, d.day, 12).toIso8601String();

  Future<void> _pickDocument() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final picked = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: allowedDocumentExtensions);
    if (picked == null) return;
    final size = await picked.length();
    if (size != null && size > maxUploadBytes) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.dcTooBig)));
      return;
    }
    final bytes = await picked.readAsBytes();
    setState(() => _documents.add(_PickedDocument(picked.name, bytes)));
  }

  String? _validate() {
    final l10n = context.l10n;
    if ((_isSell || (_isLease && _leaseOut)) && _parcelId == null) return l10n.ldNeedParcel;
    if (_newParcel) {
      if (_name.text.trim().isEmpty) return l10n.ldNeedName;
      if (_khasra.text.trim().isEmpty) return l10n.ldNeedKhasra;
      final area = _areaValue.text.trim();
      if (!_areaPattern.hasMatch(area) || RegExp(r'^0+(\.0+)?$').hasMatch(area)) return l10n.ldNeedArea;
    }
    final price = _price.text.trim();
    if (!_moneyPattern.hasMatch(price) || amountInPaisa(price) == 0) return l10n.ldNeedPrice;
    if (_party.text.trim().isEmpty) return l10n.ldNeedParty;
    if (_accountId == null) return l10n.ldNeedAccount;
    final paid = _paidNow.text.trim();
    if (paid.isNotEmpty) {
      if (!_moneyPattern.hasMatch(paid)) return l10n.ldNeedPrice;
      if (amountInPaisa(paid) > amountInPaisa(price)) return l10n.ldPaidTooMuch;
    }
    if (_isLease && _leaseEnd.isBefore(_leaseStart)) return l10n.ldEndBeforeStart;
    return null;
  }

  Map<String, dynamic> _body() {
    String? text(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    return {
      'dealDate': _iso(_date),
      'price': _price.text.trim(),
      'partyName': _party.text.trim(),
      'paymentAccountId': _accountId,
      'paidNow': text(_paidNow),
      'documentNumber': text(_docNumber),
      'notes': text(_notes),
      if (_isSell || (_isLease && _parcelId != null)) 'parcelId': _parcelId,
      if (_newParcel) ...{
        'name': _name.text.trim(),
        'surveyNumber': _khasra.text.trim(),
        'areaValue': _areaValue.text.trim(),
        'areaUnit': _unit,
        'location': text(_location),
      },
      if (_isLease) ...{
        'direction': _leaseOut ? 'OUT' : 'IN',
        'leaseStartDate': _iso(_leaseStart),
        'leaseEndDate': _iso(_leaseEnd),
        'leaseTerms': text(_terms),
      },
    }..removeWhere((_, value) => value == null);
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    final result = await ref.read(landRepositoryProvider).deal(workspaceId, widget.kind, _body());
    var failedUploads = 0;
    for (final document in _documents) {
      try {
        await ref.read(documentsRepositoryProvider).upload(workspaceId, module: 'LAND', recordId: result.parcelId, fileName: document.name, bytes: document.bytes);
      } catch (_) {
        failedUploads++;
      }
    }
    ref.invalidate(landParcelsProvider);
    ref.invalidate(allLandParcelsProvider);
    ref.invalidate(landParcelProvider(result.parcelId));
    ref.invalidate(landLedgerProvider(result.parcelId));
    ref.invalidate(recordAttachmentsProvider);
    ref.invalidate(accountsControllerProvider);
    ref.invalidate(contactsControllerProvider);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          failedUploads > 0
              ? l10n.ldDocUploadFailed('$failedUploads')
              : result.entryStatus == 'POSTED'
              ? l10n.ldSaved
              : l10n.ldSavedPending,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accounts = (ref.watch(accountsControllerProvider).value ?? const <Account>[])
        .where((a) => a.isActive && (a.kind == 'CASH' || a.kind == 'BANK'))
        .toList();
    final allParcels = ref.watch(allLandParcelsProvider).value ?? const <LandParcel>[];
    final ownParcels = allParcels.where(_ownLand).toList();
    final leaseInChoices = allParcels.where((p) => p.status == 'ACTIVE').toList();
    final title = switch (widget.kind) {
      LandDealKind.buy => l10n.ldBuy,
      LandDealKind.sell => l10n.ldSell,
      LandDealKind.lease => l10n.ldLease,
    };
    final partyLabel = switch (widget.kind) {
      LandDealKind.buy => l10n.ldSeller,
      LandDealKind.sell => l10n.ldBuyer,
      LandDealKind.lease => _leaseOut ? l10n.ldLessee : l10n.ldLessor,
    };
    final needsOwnParcel = _isSell || (_isLease && _leaseOut);

    return FormDialog(
      title: title,
      submitLabel: l10n.commonSave,
      fallbackError: l10n.ldSaveFailed,
      validate: _validate,
      onSubmit: _submit,
      children: [
        if (_isLease) ...[
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: true, label: Text(l10n.ldLeaseOut)),
              ButtonSegment(value: false, label: Text(l10n.ldLeaseIn)),
            ],
            selected: {_leaseOut},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() {
              _leaseOut = s.first;
              _parcelId = null;
            }),
          ),
          const SizedBox(height: 12),
        ],
        if (_isSell || _isLease) ...[
          if (needsOwnParcel && ownParcels.isEmpty)
            Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(l10n.ldNoOwnedParcels, style: TextStyle(color: ChawliColors.warn)))
          else
            DropdownButtonFormField<String?>(
              key: ValueKey('parcel-$_leaseOut'),
              initialValue: _parcelId,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.ldParcel),
              items: [
                if (!needsOwnParcel) DropdownMenuItem<String?>(value: null, child: Text(l10n.ldNewLand)),
                for (final p in needsOwnParcel ? ownParcels : leaseInChoices)
                  DropdownMenuItem<String?>(value: p.id, child: Text(p.name, overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (value) => setState(() => _parcelId = value),
            ),
          const SizedBox(height: 8),
        ],
        if (_newParcel) ...[
          TextField(controller: _name, decoration: InputDecoration(labelText: l10n.ldLandName, hintText: l10n.lnNameHint)),
          TextField(controller: _khasra, decoration: InputDecoration(labelText: l10n.ldKhasra)),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _areaValue,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: l10n.lnAreaField),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: enumDropdown(context: context, label: l10n.lnUnitField, value: _unit, values: areaUnits, onChanged: (v) => setState(() => _unit = v))),
            ],
          ),
          TextField(controller: _location, decoration: InputDecoration(labelText: l10n.lnLocationField)),
          const SizedBox(height: 8),
        ],
        DateField(label: l10n.commonDate, value: _date, onChanged: (d) => setState(() => _date = d), lastDate: DateTime.now()),
        if (_isLease) ...[
          DateField(label: l10n.ldStart, value: _leaseStart, onChanged: (d) => setState(() => _leaseStart = d)),
          DateField(label: l10n.ldEnd, value: _leaseEnd, onChanged: (d) => setState(() => _leaseEnd = d), lastDate: DateTime(2100)),
        ],
        TextField(
          controller: _price,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: _isLease ? l10n.ldRent : l10n.ldPrice),
        ),
        TextField(controller: _party, decoration: InputDecoration(labelText: partyLabel)),
        DropdownButtonFormField<String>(
          initialValue: _accountId,
          isExpanded: true,
          decoration: InputDecoration(labelText: _moneyIn ? l10n.ldReceivedAccount : l10n.ldPaymentAccount),
          items: [for (final a in accounts) DropdownMenuItem(value: a.id, child: Text(a.name, overflow: TextOverflow.ellipsis))],
          onChanged: (value) => setState(() => _accountId = value),
        ),
        TextField(
          controller: _paidNow,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: _moneyIn ? l10n.ldReceivedNow : l10n.ldPaidNow, hintText: l10n.ldPaidNowHint),
        ),
        TextField(controller: _docNumber, decoration: InputDecoration(labelText: l10n.ldDocNumber)),
        if (_isLease) TextField(controller: _terms, decoration: InputDecoration(labelText: l10n.ldTerms), maxLines: 2),
        TextField(controller: _notes, decoration: InputDecoration(labelText: l10n.flNotes), maxLines: 2),
        const SizedBox(height: 12),
        Text(l10n.ldDocuments, style: chawliSectionTitleStyle(Theme.of(context))),
        const SizedBox(height: 4),
        if (_documents.isEmpty)
          Text(l10n.ldNoDocuments, style: Theme.of(context).textTheme.bodySmall)
        else
          for (final (index, document) in _documents.indexed)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.description_rounded),
              title: Text(document.name, overflow: TextOverflow.ellipsis),
              trailing: IconButton(
                tooltip: l10n.commonDelete,
                icon: const Icon(Icons.close_rounded),
                onPressed: () => setState(() => _documents.removeAt(index)),
              ),
            ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(onPressed: _pickDocument, icon: const Icon(Icons.attach_file_rounded), label: Text(l10n.ldAddDocument)),
        ),
      ],
    );
  }
}

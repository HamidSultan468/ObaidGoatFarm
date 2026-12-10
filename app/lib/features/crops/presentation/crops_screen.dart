import '../../../core/branding/branding.dart';
import '../../../core/widgets/brand_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/accounting/accounting_controller.dart';
import '../../../core/api/api_error.dart';
import '../../../core/crops/crops.dart';
import '../../../core/l10n/domain_labels.dart';
import '../../../core/land/land.dart';
import '../../../core/widgets/form_dialog.dart';
import '../../goat_farm/presentation/widgets/animal_dialogs.dart' show enumDropdown;
import '../../../core/l10n/l10n_context.dart';
import '../../../core/widgets/error_retry_view.dart';
import '../../../core/theme/chawli_theme.dart';
import '../../../core/widgets/chawli_page.dart';

Map<String, Color> get _statusColors => {
  'PLANTED': ChawliColors.cream,
  'GROWING': ChawliColors.ok,
  'HARVESTED': ChawliColors.goldHi,
  'FAILED': ChawliColors.fail,
};

class CropsScreen extends ConsumerStatefulWidget {
  const CropsScreen({super.key});

  @override
  ConsumerState<CropsScreen> createState() => _CropsScreenState();
}

class _CropsScreenState extends ConsumerState<CropsScreen> {
  String? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final cropsAsync = ref.watch(cropsProvider(_statusFilter));

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ChawliPageHeader(
            title: context.l10n.crTitle,
            subtitle: context.l10n.crSubtitle,
            actions: [
              FilledButton.icon(
                onPressed: () => showDialog<bool>(context: context, builder: (_) => const AddCropDialog()),
                icon: const Icon(Icons.add_rounded),
                label: Text(context.l10n.crAdd),
              ),
            ],
          ),
          // The crops picture from Settings -> Logo & pictures (nothing until one is uploaded).
          const BrandBanner(slot: BrandSlot.crops, height: 110),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(label: Text(context.l10n.commonAll), selected: _statusFilter == null, onSelected: (_) => setState(() => _statusFilter = null)),
              for (final status in cropStatuses)
                ChoiceChip(label: Text(enumLabel(context.l10n, status)), selected: _statusFilter == status, onSelected: (_) => setState(() => _statusFilter = status)),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: cropsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, context.l10n.crLoadFailed), onRetry: () => ref.invalidate(cropsProvider(_statusFilter)), busy: cropsAsync.isLoading),
              data: (crops) {
                if (crops.isEmpty) return ChawliEmptyState(icon: Icons.grass_rounded, message: context.l10n.crEmpty);
                return ChawliListPanel(child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: crops.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) => _CropRow(crop: crops[index]),
                ));
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CropRow extends ConsumerWidget {
  const _CropRow({required this.crop});
  final Crop crop;

  Future<void> _harvest(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final controller = TextEditingController();
    final unitController = TextEditingController(text: l10n.adKg);
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.crHarvestTitle(crop.name)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: controller, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: l10n.crYieldQty)),
            TextField(controller: unitController, decoration: InputDecoration(labelText: l10n.crYieldUnit)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(l10n.commonSave)),
        ],
      ),
    );
    if (result != true || !context.mounted) return;
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(cropsRepositoryProvider).update(
        workspaceId,
        crop.id,
        status: 'HARVESTED',
        harvestedDate: DateTime.now(),
        yieldQuantity: controller.text.trim().isEmpty ? null : controller.text.trim(),
        yieldUnit: unitController.text.trim().isEmpty ? null : unitController.text.trim(),
      );
      ref.invalidate(cropsProvider);
      ref.invalidate(cropsSummaryProvider);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.crUpdateFailed))));
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(cropsRepositoryProvider).delete(workspaceId, crop.id);
      ref.invalidate(cropsProvider);
      ref.invalidate(cropsSummaryProvider);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.crDeleteFailed))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = _statusColors[crop.status] ?? Theme.of(context).colorScheme.primary;
    final subtitleParts = [
      '${crop.areaValue} ${areaUnitLabel(context.l10n, crop.areaUnit)}',
      if (crop.landParcelName != null) crop.landParcelName!,
      if (crop.status == 'HARVESTED' && crop.yieldQuantity != null) context.l10n.crYield(crop.yieldQuantity!, crop.yieldUnit ?? ''),
    ];
    return ListTile(
      leading: CircleAvatar(backgroundColor: color.withValues(alpha: 0.15), child: Icon(Icons.agriculture_rounded, color: color)),
      title: Text(crop.name),
      subtitle: Text(subtitleParts.join(' · ')),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), border: Border.all(color: color.withValues(alpha: 0.55)), borderRadius: BorderRadius.circular(20)),
            child: Text(enumLabel(context.l10n, crop.status), style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12)),
          ),
          if (crop.status == 'PLANTED' || crop.status == 'GROWING')
            IconButton(tooltip: context.l10n.crMarkHarvested, icon: const Icon(Icons.agriculture_outlined), onPressed: () => _harvest(context, ref)),
          IconButton(tooltip: context.l10n.commonDelete, icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _delete(context, ref)),
        ],
      ),
    );
  }
}

class AddCropDialog extends ConsumerStatefulWidget {
  const AddCropDialog({super.key});

  @override
  ConsumerState<AddCropDialog> createState() => AddCropDialogState();
}

class AddCropDialogState extends ConsumerState<AddCropDialog> {
  final _name = TextEditingController();
  final _areaValue = TextEditingController();
  String _unit = 'ACRE';
  String? _landParcelId;

  @override
  void dispose() {
    _name.dispose();
    _areaValue.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    final parcelsAsync = ref.watch(landParcelsProvider);

    return FormDialog(
      title: context.l10n.crAdd,
      submitLabel: context.l10n.commonAdd,
      validate: () {
        if (_name.text.trim().isEmpty) return context.l10n.crNeedName;
        if (_areaValue.text.trim().isEmpty) return context.l10n.crNeedArea;
        return null;
      },
      onSubmit: () async {
        await ref.read(cropsRepositoryProvider).create(
          workspaceId,
          name: _name.text.trim(),
          landParcelId: _landParcelId,
          areaValue: _areaValue.text.trim(),
          areaUnit: _unit,
          status: 'PLANTED',
          plantedDate: DateTime.now(),
        );
        ref.invalidate(cropsProvider);
        ref.invalidate(cropsSummaryProvider);
      },
      children: [
        TextField(controller: _name, decoration: InputDecoration(labelText: context.l10n.crNameField, hintText: context.l10n.crNameHint)),
        Row(
          children: [
            Expanded(child: TextField(controller: _areaValue, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: context.l10n.crAreaField))),
            const SizedBox(width: 12),
            Expanded(child: enumDropdown(context: context, label: context.l10n.lnUnitField, value: _unit, values: areaUnits, onChanged: (v) => setState(() => _unit = v))),
          ],
        ),
        parcelsAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
          data: (parcels) => DropdownButtonFormField<String?>(
            initialValue: _landParcelId,
            decoration: InputDecoration(labelText: context.l10n.crParcelField),
            items: [
              DropdownMenuItem<String?>(child: Text(context.l10n.commonNone)),
              for (final parcel in parcels) DropdownMenuItem<String?>(value: parcel.id, child: Text(parcel.name)),
            ],
            onChanged: (value) => setState(() => _landParcelId = value),
          ),
        ),
      ],
    );
  }
}

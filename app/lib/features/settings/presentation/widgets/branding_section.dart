import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/api/api_error.dart';
import '../../../../core/branding/branding.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/widgets/brand_image.dart';
import '../../../../core/workspace/workspace_controller.dart';
import '../../../../core/workspace/workspace_models.dart';
import '../../../../core/widgets/chawli_page.dart';

String _slotLabel(AppLocalizations l, BrandSlot slot) => switch (slot) {
  BrandSlot.logo => l.brSlotLogo,
  BrandSlot.hero => l.brSlotHero,
  BrandSlot.goat => l.brSlotGoat,
  BrandSlot.crops => l.brSlotCrops,
};

/// Settings -> Logo & pictures: the owner picks a picture for each spot and
/// types a monogram; both appear everywhere at once, with no code or rebuild.
class BrandingSection extends ConsumerStatefulWidget {
  const BrandingSection({super.key});

  @override
  ConsumerState<BrandingSection> createState() => _BrandingSectionState();
}

class _BrandingSectionState extends ConsumerState<BrandingSection> {
  final _monogram = TextEditingController();
  bool _monogramSeeded = false;

  @override
  void dispose() {
    _monogram.dispose();
    super.dispose();
  }

  void _say(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  String get _workspaceId => (ref.read(workspaceControllerProvider) as WorkspaceSelected).workspace.id;

  Future<void> _choose(BrandSlot slot) async {
    final l10n = context.l10n;
    final picked = await FilePicker.pickFile(type: FileType.image);
    if (picked == null) return;
    try {
      final bytes = await picked.readAsBytes();
      final png = await shrinkPicture(bytes, slot.maxWidth);
      await ref.read(brandingRepositoryProvider).upload(_workspaceId, slot, png);
      refreshBranding(ref);
      if (mounted) _say(l10n.brSaved);
    } on UnreadablePictureException {
      if (mounted) _say(l10n.brBadImage);
    } catch (error) {
      if (mounted) _say(apiErrorMessage(error, l10n.brUploadFailed));
    }
  }

  Future<void> _remove(BrandSlot slot) async {
    final l10n = context.l10n;
    try {
      await ref.read(brandingRepositoryProvider).remove(_workspaceId, slot);
      refreshBranding(ref);
      if (mounted) _say(l10n.brRemoved);
    } catch (error) {
      if (mounted) _say(apiErrorMessage(error, l10n.brUploadFailed));
    }
  }

  Future<void> _saveMonogram() async {
    final l10n = context.l10n;
    try {
      await ref.read(brandingRepositoryProvider).setMonogram(_workspaceId, _monogram.text.trim());
      refreshBranding(ref);
      if (mounted) _say(l10n.brSaved);
    } catch (error) {
      if (mounted) _say(apiErrorMessage(error, l10n.brUploadFailed));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final workspaceState = ref.watch(workspaceControllerProvider);
    final canEdit = workspaceState is WorkspaceSelected && const ['OWNER', 'ADMIN'].contains(workspaceState.workspace.myRole);
    final info = ref.watch(brandingProvider).value ?? const BrandingInfo();
    if (!_monogramSeeded && info.monogram != null) {
      _monogram.text = info.monogram!;
      _monogramSeeded = true;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.image_outlined, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(child: Text(l10n.seBranding, style: chawliSectionTitleStyle(theme))),
              ],
            ),
            const SizedBox(height: 4),
            Text(l10n.seBrandingHelp, style: theme.textTheme.bodySmall),
            if (!canEdit) ...[const SizedBox(height: 8), Text(l10n.brOwnerOnly, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error))],
            const SizedBox(height: 16),
            for (final slot in BrandSlot.values) ...[
              _SlotRow(
                label: _slotLabel(l10n, slot),
                slot: slot,
                custom: info.has(slot),
                canEdit: canEdit,
                onChoose: () => _choose(slot),
                onRemove: () => _remove(slot),
              ),
              const Divider(height: 24),
            ],
            Text(l10n.brMonogram, style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(l10n.brMonogramHelp, style: theme.textTheme.bodySmall),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 120,
                  child: TextField(
                    controller: _monogram,
                    enabled: canEdit,
                    maxLength: 3,
                    textCapitalization: TextCapitalization.characters,
                    textDirection: TextDirection.ltr,
                    decoration: InputDecoration(labelText: l10n.brMonogram, counterText: ''),
                  ),
                ),
                FilledButton(onPressed: canEdit ? _saveMonogram : null, child: Text(l10n.brMonogramSave)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SlotRow extends StatelessWidget {
  const _SlotRow({required this.label, required this.slot, required this.custom, required this.canEdit, required this.onChoose, required this.onRemove});
  final String label;
  final BrandSlot slot;
  final bool custom;
  final bool canEdit;
  final VoidCallback onChoose;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final wide = slot == BrandSlot.hero;
    return Wrap(
      spacing: 16,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: wide ? 160 : 72,
            height: 72,
            child: BrandImage(
              slot.assetFile,
              fit: slot == BrandSlot.logo ? BoxFit.contain : BoxFit.cover,
              fallback: ColoredBox(color: theme.colorScheme.surfaceContainerHighest, child: Icon(Icons.image_outlined, color: theme.colorScheme.outline)),
            ),
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 140, maxWidth: 260),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.titleSmall),
              Text(custom ? l10n.brUsingCustom : l10n.brUsingDefault, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton.icon(onPressed: canEdit ? onChoose : null, icon: const Icon(Icons.upload_rounded), label: Text(custom ? l10n.brReplace : l10n.brChoose)),
            if (custom) TextButton(onPressed: canEdit ? onRemove : null, child: Text(l10n.brRemove)),
          ],
        ),
      ],
    );
  }
}

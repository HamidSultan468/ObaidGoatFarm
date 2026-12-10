import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/accounting/accounting_controller.dart';
import '../../../../core/api/api_error.dart';
import '../../../../core/l10n/domain_labels.dart';
import '../../../../core/farming_tips/farming_tips.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/widgets/chawli_page.dart';

/// OWNER/ADMIN management of the dashboard's "Top 3 Businesses" tips —
/// add/edit/delete per category, deactivate without deleting.
class FarmingTipsSection extends ConsumerWidget {
  const FarmingTipsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tipsAsync = ref.watch(farmingTipsManagementProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.public_rounded, size: 20, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(child: Text(context.l10n.seTipsTitle, style: chawliSectionTitleStyle(Theme.of(context)))),
                TextButton.icon(
                  onPressed: () => showDialog<bool>(context: context, builder: (_) => const _TipDialog()),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(context.l10n.seTipsAdd),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(context.l10n.seTipsHelp, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            tipsAsync.when(
              loading: () => const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
              error: (error, _) => Text(apiErrorMessage(error, context.l10n.seTipsFailed)),
              data: (tips) {
                if (tips.isEmpty) return Text(context.l10n.seTipsEmpty);
                return Column(children: [for (final tip in tips) _TipRow(tip: tip)]);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TipRow extends ConsumerWidget {
  const _TipRow({required this.tip});
  final FarmingTip tip;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.seTipDeleteTitle),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(l10n.commonDelete)),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(farmingTipsRepositoryProvider).delete(workspaceId, tip.id);
      invalidateFarmingTips(ref);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.seTipDeleteFailed))));
    }
  }

  Future<void> _toggleActive(BuildContext context, WidgetRef ref, bool value) async {
    final l10n = context.l10n;
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(farmingTipsRepositoryProvider).update(workspaceId, tip.id, isActive: value);
      invalidateFarmingTips(ref);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.seTipUpdateFailed))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(Icons.article_outlined, color: tip.isActive ? null : Theme.of(context).disabledColor),
      title: Text(tip.title),
      subtitle: Text(context.l10n.seTipRow(enumLabel(context.l10n, tip.category), tip.isActive ? context.l10n.ctActive : context.l10n.ctInactive)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Switch(value: tip.isActive, onChanged: (v) => _toggleActive(context, ref, v)),
          IconButton(tooltip: context.l10n.commonDelete, icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _delete(context, ref)),
        ],
      ),
    );
  }
}

class _TipDialog extends ConsumerStatefulWidget {
  const _TipDialog();

  @override
  ConsumerState<_TipDialog> createState() => _TipDialogState();
}

class _TipDialogState extends ConsumerState<_TipDialog> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _imageUrl = TextEditingController();
  final _readMoreUrl = TextEditingController();
  String _category = tipCategories.first;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _imageUrl.dispose();
    _readMoreUrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    return FormDialog(
      title: context.l10n.seTipAddTitle,
      submitLabel: context.l10n.commonAdd,
      validate: () {
        if (_title.text.trim().isEmpty) return context.l10n.seTipNeedTitle;
        if (_body.text.trim().isEmpty) return context.l10n.seTipNeedBody;
        return null;
      },
      onSubmit: () async {
        await ref.read(farmingTipsRepositoryProvider).create(
          workspaceId,
          category: _category,
          title: _title.text.trim(),
          body: _body.text.trim(),
          imageUrl: _imageUrl.text.trim().isEmpty ? null : _imageUrl.text.trim(),
          readMoreUrl: _readMoreUrl.text.trim().isEmpty ? null : _readMoreUrl.text.trim(),
        );
        invalidateFarmingTips(ref);
      },
      children: [
        DropdownButtonFormField<String>(
          initialValue: _category,
          decoration: InputDecoration(labelText: context.l10n.ivCategoryField),
          items: [for (final c in tipCategories) DropdownMenuItem(value: c, child: Text(enumLabel(context.l10n, c)))],
          onChanged: (v) => setState(() => _category = v ?? _category),
        ),
        TextField(controller: _title, decoration: InputDecoration(labelText: context.l10n.dcTitleField)),
        TextField(controller: _body, maxLines: 3, decoration: InputDecoration(labelText: context.l10n.seTipBodyField)),
        TextField(controller: _imageUrl, decoration: InputDecoration(labelText: context.l10n.seTipImageUrl)),
        TextField(controller: _readMoreUrl, decoration: InputDecoration(labelText: context.l10n.seTipReadMore)),
      ],
    );
  }
}

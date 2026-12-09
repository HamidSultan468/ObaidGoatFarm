import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/api/api_error.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/l10n/role_label.dart';
import '../../../../core/workspace/workspace_controller.dart';
import '../../../../core/workspace/workspace_models.dart';
import '../../../../core/widgets/chawli_3d.dart';
import '../../../../core/widgets/chawli_icons.dart';

/// The current workspace's name, always shown in the top bar's center
/// (even with only one workspace — a single real business still wants to
/// see its own name there). With 2+ workspaces, tapping switches between
/// them; OWNER/ADMIN also gets a "Rename" action.
class WorkspaceSwitcher extends ConsumerWidget {
  const WorkspaceSwitcher({super.key, this.compact = false});

  /// Icon only, for narrow (phone) layouts.
  final bool compact;

  Future<void> _rename(BuildContext context, WidgetRef ref, Workspace workspace) async {
    final controller = TextEditingController(text: workspace.name);
    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.renameWorkspace),
        content: TextField(controller: controller, autofocus: true, decoration: InputDecoration(labelText: dialogContext.l10n.nameLabel)),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(dialogContext.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(controller.text.trim()), child: Text(dialogContext.l10n.save)),
        ],
      ),
    );
    if (newName == null || newName.isEmpty || newName == workspace.name || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final failureMessage = context.l10n.couldNotRenameWorkspace;
    try {
      await ref.read(workspaceControllerProvider.notifier).rename(workspace.id, newName);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, failureMessage))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(workspaceControllerProvider);
    if (state is! WorkspaceSelected) return const SizedBox.shrink();
    final workspace = state.workspace;
    final canMultiSwitch = state.all.length > 1;

    final chip = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 220),
      child: Chip(
        avatar: Icon(canMultiSwitch ? Icons.swap_horiz_rounded : Icons.business_rounded, size: 18),
        label: Text(workspace.name, overflow: TextOverflow.ellipsis),
      ),
    );

    return PopupMenuButton<String>(
      tooltip: canMultiSwitch ? l10n.switchWorkspace : workspace.name,
      onSelected: (value) {
        if (value == 'rename') {
          _rename(context, ref, workspace);
        } else {
          ref.read(workspaceControllerProvider.notifier).select(state.all.firstWhere((w) => w.id == value));
          context.go('/dashboard');
        }
      },
      itemBuilder: (_) => [
        for (final w in state.all)
          PopupMenuItem(
            value: w.id,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(w.id == workspace.id ? Icons.check_rounded : Icons.business_rounded),
              title: Text(w.name, overflow: TextOverflow.ellipsis),
              subtitle: w.myRole == null ? null : Text(roleLabel(l10n, w.myRole!)),
            ),
          ),
        if (workspace.canManage) ...[
          const PopupMenuDivider(),
          PopupMenuItem(value: 'rename', child: ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.edit_rounded), title: Text(l10n.renameWorkspace))),
        ],
      ],
      child: compact ? const Padding(padding: EdgeInsets.all(8), child: Chawli3DIcon.custom(ChawliGlyphs.bank, size: 24)) : chip,
    );
  }
}

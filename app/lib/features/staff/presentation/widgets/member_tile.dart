import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/auth/account_tier.dart';
import '../../../../core/l10n/date_l10n.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/l10n/role_label.dart';
import '../../../../core/l10n/tier_label.dart';
import '../../../../core/workspace/feature_permissions.dart';
import '../../../../core/workspace/workspace_controller.dart';
import '../../../../core/workspace/workspace_models.dart';
import 'invite_member_dialog.dart';

/// One workspace member: name, e-mail, dates, role (changeable by a manager
/// of the workspace, except their own and the owner's) and remove. Used by
/// Staff -> Members and the Admin Panel.
class WorkspaceMemberTile extends ConsumerWidget {
  const WorkspaceMemberTile({super.key, required this.workspaceId, required this.member, required this.canManage, this.showTier = false});

  final String workspaceId;
  final WorkspaceMember member;
  final bool canManage;

  /// Shows each role with its account tier ("Managerial Staff · Manager").
  final bool showTier;

  String _roleText(AppLocalizations l10n, String role) => showTier ? '${tierLabel(l10n, tierOfWorkspaceRole(role))} · ${roleLabel(l10n, role)}' : roleLabel(l10n, role);

  Future<void> _changeRole(BuildContext context, WidgetRef ref, String role) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(workspaceRepositoryProvider).setMemberRole(workspaceId: workspaceId, membershipId: member.id, role: role);
      ref.invalidate(workspaceMembersProvider(workspaceId));
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.stRoleChangeFailed))));
    }
  }

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.stRemoveTitle),
        content: Text(l10n.stRemoveBody(member.displayName)),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(l10n.commonRemove)),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(workspaceRepositoryProvider).removeMember(workspaceId: workspaceId, membershipId: member.id);
      ref.invalidate(workspaceMembersProvider(workspaceId));
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.stRemoveFailed))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final joined = member.acceptedAt ?? member.invitedAt;
    final roleChip = canManage
        ? PopupMenuButton<String>(
            tooltip: l10n.stChangeRole,
            onSelected: (role) => _changeRole(context, ref, role),
            itemBuilder: (_) => [for (final r in assignableWorkspaceRoles) PopupMenuItem(value: r, child: Text(_roleText(l10n, r)))],
            child: Chip(avatar: const Icon(Icons.edit_rounded, size: 16), label: Text(_roleText(l10n, member.role))),
          )
        : Chip(label: Text(_roleText(l10n, member.role)));

    // Two parts, so the name never gets squeezed to a few letters on a phone:
    // who they are, then their role and the actions (which wrap if needed).
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(child: Text(member.displayName.isNotEmpty ? member.displayName[0].toUpperCase() : '?')),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(member.displayName, style: Theme.of(context).textTheme.titleMedium),
                    // The e-mail is always left-to-right and on its own line, so it is not
                    // reordered or broken inside Urdu (right-to-left) text.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(member.email, textDirection: TextDirection.ltr, maxLines: 1),
                    ),
                    Text(
                      [
                        l10n.stJoined(formatDateL10n(l10n.localeName, joined)),
                        if (member.lastLoginAt != null) l10n.stLastActive(formatDateL10n(l10n.localeName, member.lastLoginAt!)),
                      ].join(' · '),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 52, top: 4),
            child: Wrap(
              spacing: 4,
              runSpacing: 0,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                roleChip,
                if (canManage && member.role != 'ADMIN')
                  IconButton(
                    tooltip: l10n.pmPermissions,
                    icon: Icon(member.deniedFeatures.isEmpty ? Icons.lock_open_rounded : Icons.lock_person_rounded),
                    onPressed: () => showDialog<void>(context: context, builder: (_) => _MemberPermissionsDialog(workspaceId: workspaceId, member: member)),
                  ),
                if (canManage)
                  IconButton(tooltip: l10n.stRemoveFromWs, icon: const Icon(Icons.person_remove_rounded), onPressed: () => _remove(context, ref)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Per-member feature switches (D079): every feature on unless switched off here.
class _MemberPermissionsDialog extends ConsumerStatefulWidget {
  const _MemberPermissionsDialog({required this.workspaceId, required this.member});
  final String workspaceId;
  final WorkspaceMember member;

  @override
  ConsumerState<_MemberPermissionsDialog> createState() => _MemberPermissionsDialogState();
}

class _MemberPermissionsDialogState extends ConsumerState<_MemberPermissionsDialog> {
  late final _denied = {...widget.member.deniedFeatures};
  bool _saving = false;

  Future<void> _save() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      await ref.read(workspaceRepositoryProvider).setMemberPermissions(
        workspaceId: widget.workspaceId,
        membershipId: widget.member.id,
        deniedFeatures: [for (final f in appFeatures) if (_denied.contains(f)) f],
      );
      ref.invalidate(workspaceMembersProvider(widget.workspaceId));
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(l10n.pmSaved)));
    } catch (error) {
      if (mounted) setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.pmSaveFailed))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.pmDialogTitle(widget.member.displayName)),
      content: SizedBox(
        width: 420,
        child: ListView(
          shrinkWrap: true,
          children: [
            Text(l10n.pmDialogHelp, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            for (final feature in appFeatures)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(featureLabel(l10n, feature)),
                value: !_denied.contains(feature),
                onChanged: _saving ? null : (on) => setState(() => on ? _denied.remove(feature) : _denied.add(feature)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.of(context).pop(), child: Text(l10n.commonCancel)),
        FilledButton(onPressed: _saving ? null : _save, child: Text(l10n.commonSave)),
      ],
    );
  }
}

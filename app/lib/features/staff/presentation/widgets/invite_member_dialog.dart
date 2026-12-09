import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/api/api_error.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/l10n/role_label.dart';
import '../../../../core/workspace/workspace_controller.dart';

const assignableWorkspaceRoles = ['ADMIN', 'MANAGER', 'ACCOUNTANT', 'STAFF', 'VIEWER'];

/// Shared "Invite a member" dialog — used by the Staff tab, the dashboard's
/// Quick Actions tile, and the universal "+ Add New" menu, so there is one
/// invite flow instead of three copies.
Future<void> showInviteMemberDialog(BuildContext context, WidgetRef ref, String workspaceId) async {
  final emailController = TextEditingController();
  var role = 'STAFF';
  String? errorMessage;
  var isSubmitting = false;

  await showDialog<void>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setState) => AlertDialog(
        title: Text(dialogContext.l10n.stInviteTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (errorMessage != null) ...[
              Text(errorMessage!, style: TextStyle(color: Theme.of(dialogContext).colorScheme.error)),
              const SizedBox(height: 8),
            ],
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: dialogContext.l10n.commonEmail),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: role,
              decoration: InputDecoration(labelText: dialogContext.l10n.stRoleField),
              items: [for (final r in assignableWorkspaceRoles) DropdownMenuItem(value: r, child: Text(roleLabel(dialogContext.l10n, r)))],
              onChanged: (value) => setState(() => role = value ?? role),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(dialogContext.l10n.commonCancel)),
          FilledButton(
            onPressed: isSubmitting
                ? null
                : () async {
                    setState(() => isSubmitting = true);
                    try {
                      await ref
                          .read(workspaceRepositoryProvider)
                          .inviteMember(workspaceId: workspaceId, email: emailController.text.trim(), role: role);
                      ref.invalidate(workspaceMembersProvider(workspaceId));
                      if (dialogContext.mounted) Navigator.of(dialogContext).pop();
                    } catch (error) {
                      setState(() {
                        isSubmitting = false;
                        errorMessage = apiErrorMessage(error, dialogContext.l10n.stInviteFailed);
                      });
                    }
                  },
            child: isSubmitting
                ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(dialogContext.l10n.stInviteSend),
          ),
        ],
      ),
    ),
  );
}

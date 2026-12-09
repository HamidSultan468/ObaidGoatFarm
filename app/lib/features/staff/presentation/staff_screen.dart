import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_error.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_models.dart';
import '../../../core/l10n/date_l10n.dart';
import '../../../core/l10n/domain_labels.dart';
import '../../../core/l10n/role_label.dart';
import '../../../core/staff_tasks/staff_task_models.dart';
import '../../../core/staff_tasks/staff_tasks_controller.dart';
import '../../../core/workspace/workspace_controller.dart';
import '../../../core/workspace/workspace_models.dart';
import 'widgets/invite_member_dialog.dart';
import 'widgets/task_dialogs.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/widgets/error_retry_view.dart';
import '../../../core/theme/chawli_theme.dart';

/// Staff tab: who has access (Members) and what's assigned to them (Tasks).
class StaffScreen extends StatefulWidget {
  const StaffScreen({super.key});

  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen> with SingleTickerProviderStateMixin {
  late final _tabController = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.l10n.stTitle, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          TabBar(controller: _tabController, isScrollable: true, tabs: [Tab(text: context.l10n.stTabMembers), Tab(text: context.l10n.stTabTasks)]),
          Expanded(
            child: TabBarView(controller: _tabController, children: const [_MembersTab(), _TasksTab()]),
          ),
        ],
      ),
    );
  }
}

class _MembersTab extends ConsumerWidget {
  const _MembersTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workspaceState = ref.watch(workspaceControllerProvider);
    if (workspaceState is! WorkspaceSelected) {
      return const Center(child: CircularProgressIndicator());
    }
    final workspace = workspaceState.workspace;
    final members = ref.watch(workspaceMembersProvider(workspace.id));
    final authState = ref.watch(authControllerProvider);
    final myUserId = authState is AuthAuthenticated ? authState.profile.id : null;

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Help text above the action (not squeezed beside it on a phone).
          Text(
            context.l10n.stMembersHelp(workspace.name),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (workspace.canManage) ...[
            const SizedBox(height: 10),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.icon(
                onPressed: () => showInviteMemberDialog(context, ref, workspace.id),
                icon: const Icon(Icons.person_add_alt_rounded),
                label: Text(context.l10n.stInvite),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Expanded(
            child: members.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, context.l10n.stLoadFailed), onRetry: () => ref.invalidate(workspaceMembersProvider(workspace.id)), busy: members.isLoading),
              data: (list) => ListView.separated(
                itemCount: list.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final member = list[index];
                  final isSelf = member.userId == myUserId;
                  final isOwner = member.role == 'OWNER';
                  return _MemberTile(
                    workspaceId: workspace.id,
                    member: member,
                    canManage: workspace.canManage && !isSelf && !isOwner,
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const _taskFilters = ['ALL', 'PENDING', 'IN_PROGRESS', 'DONE', 'OVERDUE'];
const _taskFilterValues = {'ALL': null, 'PENDING': 'PENDING', 'IN_PROGRESS': 'IN_PROGRESS', 'DONE': 'DONE', 'OVERDUE': 'OVERDUE'};

class _TasksTab extends ConsumerStatefulWidget {
  const _TasksTab();

  @override
  ConsumerState<_TasksTab> createState() => _TasksTabState();
}

class _TasksTabState extends ConsumerState<_TasksTab> {
  String _filter = 'ALL';
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final workspaceState = ref.watch(workspaceControllerProvider);
    if (workspaceState is! WorkspaceSelected) {
      return const Center(child: CircularProgressIndicator());
    }
    final workspace = workspaceState.workspace;
    final membersAsync = ref.watch(workspaceMembersProvider(workspace.id));
    final tasksAsync = ref.watch(staffTasksProvider((status: _taskFilterValues[_filter], search: _search.text)));

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 600;
              final searchField = TextField(
                controller: _search,
                decoration: InputDecoration(labelText: context.l10n.stSearchHint, isDense: true, prefixIcon: const Icon(Icons.search_rounded)),
                onSubmitted: (_) => setState(() {}),
              );
              final filter = DropdownButton<String>(
                value: _filter,
                items: [for (final f in _taskFilters) DropdownMenuItem(value: f, child: Text(switch (f) { 'ALL' => context.l10n.commonAll, 'OVERDUE' => context.l10n.stFilterOverdue, _ => enumLabel(context.l10n, f) }))],
                onChanged: (v) => setState(() => _filter = v ?? _filter),
              );
              final assign = workspace.canAssignTasks
                  ? membersAsync.maybeWhen(
                      data: (members) => FilledButton.icon(
                        onPressed: () => showDialog<bool>(
                          context: context,
                          builder: (_) => TaskDialog(members: [for (final m in members) (id: m.userId, label: m.displayName)]),
                        ),
                        icon: const Icon(Icons.add_task_rounded),
                        label: Text(context.l10n.stAssignTask),
                      ),
                      orElse: () => const SizedBox.shrink(),
                    )
                  : const SizedBox.shrink();
              if (narrow) {
                // Phone: the search field gets its own full-width line.
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    searchField,
                    const SizedBox(height: 8),
                    Row(children: [filter, const Spacer(), assign]),
                  ],
                );
              }
              return Row(children: [Expanded(child: searchField), const SizedBox(width: 12), filter, const SizedBox(width: 12), assign]);
            },
          ),
          const SizedBox(height: 12),
          Expanded(
            child: tasksAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, context.l10n.stTasksFailed), onRetry: () => ref.invalidate(staffTasksProvider((status: _taskFilterValues[_filter], search: _search.text))), busy: tasksAsync.isLoading),
              data: (tasks) {
                if (tasks.isEmpty) return Center(child: Text(context.l10n.stNoTasks));
                return ListView.separated(
                  itemCount: tasks.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) => _TaskRow(task: tasks[index], workspace: workspace),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskRow extends ConsumerWidget {
  const _TaskRow({required this.task, required this.workspace});
  final StaffTask task;
  final Workspace workspace;

  Color _priorityColor(BuildContext context) => switch (task.priority) {
    'HIGH' => ChawliColors.fail,
    'MEDIUM' => ChawliColors.warn,
    _ => Theme.of(context).colorScheme.onSurfaceVariant,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final myUserId = authState is AuthAuthenticated ? authState.profile.id : null;
    final isAssignee = task.assignedTo.id == myUserId;
    return ListTile(
      onTap: () => showDialog<void>(
        context: context,
        builder: (_) => TaskDetailDialog(task: task, canUpdateStatus: isAssignee && workspace.canUpdateOwnTaskStatus, canManage: workspace.canAssignTasks),
      ),
      leading: CircleAvatar(
        backgroundColor: task.isOverdue ? ChawliColors.fail : (task.isDueToday ? ChawliColors.warn : Theme.of(context).colorScheme.primaryContainer),
        child: Icon(task.isOverdue ? Icons.priority_high_rounded : Icons.task_alt_rounded, size: 18, color: task.isOverdue || task.isDueToday ? ChawliColors.onGold : null),
      ),
      title: Text(task.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.stDueLine(task.assignedTo.fullName, formatDateL10n(context.l10n.localeName, task.dueAt))),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              Chip(
                visualDensity: VisualDensity.compact,
                label: Text(taskPriorityLabel(context.l10n, task.priority)),
                backgroundColor: _priorityColor(context).withValues(alpha: 0.15),
                labelStyle: TextStyle(color: _priorityColor(context)),
              ),
              Chip(visualDensity: VisualDensity.compact, label: Text(taskStatusLabel(context.l10n, task.status))),
            ],
          ),
        ],
      ),
      isThreeLine: true,
      trailing: workspace.canAssignTasks
          ? IconButton(
              tooltip: context.l10n.commonEdit,
              icon: const Icon(Icons.edit_rounded, size: 18),
              onPressed: () async {
                final membersAsync = await ref.read(workspaceMembersProvider(workspace.id).future);
                if (!context.mounted) return;
                showDialog<bool>(
                  context: context,
                  builder: (_) => TaskDialog(members: [for (final m in membersAsync) (id: m.userId, label: m.displayName)], existing: task),
                );
              },
            )
          : null,
    );
  }
}

class _MemberTile extends ConsumerWidget {
  const _MemberTile({required this.workspaceId, required this.member, required this.canManage});

  final String workspaceId;
  final WorkspaceMember member;
  final bool canManage;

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
    final joined = member.acceptedAt ?? member.invitedAt;
    return ListTile(
      leading: CircleAvatar(child: Text(member.displayName.isNotEmpty ? member.displayName[0].toUpperCase() : '?')),
      title: Text(member.displayName),
      // The e-mail is always left-to-right and on its own line, so it is not
      // reordered or broken inside Urdu (right-to-left) text.
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(member.email, textDirection: TextDirection.ltr, maxLines: 1),
          ),
          Text([
            context.l10n.stJoined(formatDateL10n(context.l10n.localeName, joined)),
            if (member.lastLoginAt != null) context.l10n.stLastActive(formatDateL10n(context.l10n.localeName, member.lastLoginAt!)),
          ].join(' · ')),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (canManage)
            PopupMenuButton<String>(
              tooltip: context.l10n.stChangeRole,
              onSelected: (role) => _changeRole(context, ref, role),
              itemBuilder: (_) => [for (final r in assignableWorkspaceRoles) PopupMenuItem(value: r, child: Text(roleLabel(context.l10n, r)))],
              child: Chip(avatar: const Icon(Icons.edit_rounded, size: 16), label: Text(roleLabel(context.l10n, member.role))),
            )
          else
            Chip(label: Text(roleLabel(context.l10n, member.role))),
          if (canManage)
            IconButton(
              tooltip: context.l10n.stRemoveFromWs,
              icon: const Icon(Icons.person_remove_rounded),
              onPressed: () => _remove(context, ref),
            ),
        ],
      ),
    );
  }
}

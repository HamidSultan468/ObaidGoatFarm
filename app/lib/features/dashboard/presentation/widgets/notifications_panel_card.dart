import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/auth/auth_controller.dart';
import '../../../../core/auth/auth_models.dart';
import '../../../../core/l10n/date_l10n.dart';
import '../../../../core/l10n/domain_labels.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/notifications/notification_texts.dart';
import '../../../../core/notifications/notifications.dart';
import '../../../../core/staff_tasks/staff_tasks_controller.dart';
import '../../../../core/workspace/workspace_models.dart';
import '../../../notifications/presentation/widgets/notification_bell.dart';
import '../../../staff/presentation/widgets/task_dialogs.dart';

const _allTasks = (status: null, search: '');
enum _Tab { all, tasks, customers }

/// The dashboard's ONE notifications panel. Unread alerts, open staff tasks
/// and customer / supplier activity used to be three separate cards; they now
/// live behind the tabs of this single card (All · Tasks · Customers), with
/// the same real data and actions as before.
class NotificationsPanelCard extends ConsumerStatefulWidget {
  const NotificationsPanelCard({super.key, required this.workspace});
  final Workspace workspace;

  @override
  ConsumerState<NotificationsPanelCard> createState() => _NotificationsPanelCardState();
}

class _NotificationsPanelCardState extends ConsumerState<NotificationsPanelCard> {
  _Tab _tab = _Tab.all;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.notifications_rounded, size: 20, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(child: Text(l10n.navNotifications, style: Theme.of(context).textTheme.titleMedium)),
                TextButton(onPressed: () => context.go('/notifications'), child: Text(l10n.viewAll)),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final (tab, label) in [(_Tab.all, l10n.commonAll), (_Tab.tasks, l10n.ncTabTasks), (_Tab.customers, l10n.ncTabCustomers)])
                  ChoiceChip(label: Text(label), selected: _tab == tab, onSelected: (_) => setState(() => _tab = tab)),
              ],
            ),
            const SizedBox(height: 8),
            switch (_tab) {
              _Tab.all => _AlertList(contacts: false, emptyText: l10n.noUnreadNotifications),
              _Tab.customers => _AlertList(contacts: true, emptyText: l10n.noContactActivity),
              _Tab.tasks => _TaskList(workspace: widget.workspace),
            },
          ],
        ),
      ),
    );
  }
}

class _AlertList extends ConsumerWidget {
  const _AlertList({required this.contacts, required this.emptyText});
  final bool contacts;
  final String emptyText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final value = contacts ? ref.watch(contactNotificationsProvider) : ref.watch(notificationListProvider(true));
    return value.when(
      loading: () => const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
      error: (error, _) => Text(l10n.couldNotLoadNotifications, style: TextStyle(color: scheme.error)),
      data: (items) {
        if (items.isEmpty) return Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(emptyText));
        return Column(
          children: [
            for (final n in items.take(5))
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: severityIcon(n.severity, scheme),
                title: Text(notificationText(l10n, n).title, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text('${notificationText(l10n, n).body}\n${timeAgoL10n(l10n, n.createdAt, now)}', maxLines: 2, overflow: TextOverflow.ellipsis),
                isThreeLine: true,
                onTap: () => openNotification(context, ref, n),
              ),
          ],
        );
      },
    );
  }
}

class _TaskList extends ConsumerWidget {
  const _TaskList({required this.workspace});
  final Workspace workspace;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final authState = ref.watch(authControllerProvider);
    final myUserId = authState is AuthAuthenticated ? authState.profile.id : null;
    return ref.watch(staffTasksProvider(_allTasks)).when(
      loading: () => const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
      error: (error, _) => Text(l10n.couldNotLoadTasks, style: TextStyle(color: scheme.error)),
      data: (tasks) {
        final open = tasks.where((t) => t.status != 'DONE').toList()..sort((a, b) => a.dueAt.compareTo(b.dueAt));
        if (open.isEmpty) return Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(l10n.noOpenTasks));
        return Column(
          children: [
            for (final task in open.take(5))
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: CircleAvatar(radius: 6, backgroundColor: task.isOverdue ? Colors.red : (task.isDueToday ? Colors.amber : Colors.transparent)),
                title: Text('${task.assignedTo.fullName} · ${task.title}', maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(l10n.staffDueStatus(formatDateL10n(l10n.localeName, task.dueAt), taskStatusLabel(l10n, task.status))),
                trailing: Chip(label: Text(taskPriorityLabel(l10n, task.priority)), visualDensity: VisualDensity.compact),
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (_) => TaskDetailDialog(
                    task: task,
                    canUpdateStatus: task.assignedTo.id == myUserId && workspace.canUpdateOwnTaskStatus,
                    canManage: workspace.canAssignTasks,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

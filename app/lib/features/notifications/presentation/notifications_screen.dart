import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/accounting/accounting_controller.dart';
import '../../../core/api/api_error.dart';
import '../../../core/l10n/active_locale.dart';
import '../../../core/l10n/domain_labels.dart';
import '../../../core/l10n/role_label.dart';
import '../../../core/notifications/notification_texts.dart';
import '../../../core/notifications/notifications.dart';
import '../../../core/widgets/form_dialog.dart';
import '../../../core/workspace/workspace_controller.dart';
import '../../../core/workspace/workspace_models.dart';
import 'widgets/notification_bell.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/widgets/error_retry_view.dart';

const _assignableRoles = ['OWNER', 'ADMIN', 'MANAGER', 'ACCOUNTANT', 'STAFF', 'VIEWER'];

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(workspaceControllerProvider);
    final canManage = state is WorkspaceSelected && state.workspace.canManage;
    final l10n = context.l10n;
    final tabs = [Tab(text: l10n.nsTabInbox), if (canManage) ...[Tab(text: l10n.nsTabRules), Tab(text: l10n.nsTabDelivery)]];
    return DefaultTabController(
      length: tabs.length,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(context.l10n.nsTitle, style: Theme.of(context).textTheme.headlineSmall),
                if (canManage)
                  FilledButton.icon(
                    onPressed: () => showDialog<bool>(context: context, builder: (_) => const _SendDialog()),
                    icon: const Icon(Icons.campaign_rounded),
                    label: Text(context.l10n.nsSendButton),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TabBar(isScrollable: true, tabAlignment: TabAlignment.start, tabs: tabs),
            Expanded(
              child: TabBarView(children: [const _InboxTab(), if (canManage) ...[const _RulesTab(), const _DeliveryTab()]]),
            ),
          ],
        ),
      ),
    );
  }
}

class _InboxTab extends ConsumerStatefulWidget {
  const _InboxTab();

  @override
  ConsumerState<_InboxTab> createState() => _InboxTabState();
}

class _InboxTabState extends ConsumerState<_InboxTab> {
  bool _unreadOnly = false;

  @override
  Widget build(BuildContext context) {
    final list = ref.watch(notificationListProvider(_unreadOnly));
    final scheme = Theme.of(context).colorScheme;
    final now = DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [ButtonSegment(value: false, label: Text(context.l10n.commonAll)), ButtonSegment(value: true, label: Text(context.l10n.nsUnread))],
              selected: {_unreadOnly},
              onSelectionChanged: (s) => setState(() => _unreadOnly = s.first),
            ),
            TextButton.icon(
              onPressed: () async {
                await ref.read(notificationsRepositoryProvider).markAllRead(requireWorkspaceIdFromWidget(ref));
                refreshNotifications(ref);
              },
              icon: const Icon(Icons.done_all_rounded),
              label: Text(context.l10n.nsMarkAllRead),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: list.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, context.l10n.nsCouldNotLoad), onRetry: () => refreshNotifications(ref), busy: list.isLoading),
            data: (items) => items.isEmpty
                ? Center(child: Text(_unreadOnly ? context.l10n.nsNoUnread : context.l10n.nsNoneYet))
                : ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final n = items[index];
                      final text = notificationText(context.l10n, n);
                      return ListTile(
                        leading: severityIcon(n.severity, scheme),
                        title: Text(text.title, style: TextStyle(fontWeight: n.isRead ? FontWeight.normal : FontWeight.w600)),
                        subtitle: Text('${text.body}\n${notificationCategoryLabel(context.l10n, n.category)} · ${timeAgoL10n(context.l10n, n.createdAt, now)}'),
                        isThreeLine: true,
                        trailing: n.isRead ? null : Icon(Icons.circle, size: 10, color: scheme.primary),
                        onTap: () => openNotification(context, ref, n),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}

class _RulesTab extends ConsumerStatefulWidget {
  const _RulesTab();

  @override
  ConsumerState<_RulesTab> createState() => _RulesTabState();
}

class _RulesTabState extends ConsumerState<_RulesTab> {
  List<NotificationRule>? _draft;
  bool _saving = false;

  Future<void> _save() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await ref.read(notificationsRepositoryProvider).saveRules(requireWorkspaceIdFromWidget(ref), _draft!);
      ref.invalidate(notificationRulesProvider);
      setState(() => _draft = null);
      messenger.showSnackBar(SnackBar(content: Text(l10n.nsRulesSaved)));
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.nsCouldNotSaveRules))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _runNow() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final created = await ref.read(notificationsRepositoryProvider).runRules(requireWorkspaceIdFromWidget(ref));
      refreshNotifications(ref);
      messenger.showSnackBar(SnackBar(content: Text(created == 0 ? l10n.nsNoNewReminders : l10n.nsSentReminders(created))));
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.nsCouldNotRun))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final rules = ref.watch(notificationRulesProvider);
    return rules.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, context.l10n.nsCouldNotLoadRules), onRetry: () => ref.invalidate(notificationRulesProvider), busy: rules.isLoading),
      data: (saved) {
        final current = _draft ?? saved;
        return ListView(
          padding: const EdgeInsets.only(top: 12, bottom: 24),
          children: [
            Text(
              context.l10n.nsRulesHelp,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            for (final (index, rule) in current.indexed)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(notificationCategoryLabel(context.l10n, rule.category)),
                        value: rule.isEnabled,
                        onChanged: (v) => setState(() => _draft = [...current]..[index] = rule.copyWith(isEnabled: v)),
                      ),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final role in _assignableRoles)
                            FilterChip(
                              label: Text(roleLabel(context.l10n, role)),
                              selected: rule.recipientRoles.contains(role),
                              onSelected: rule.isEnabled
                                  ? (on) => setState(() {
                                      final roles = on ? [...rule.recipientRoles, role] : rule.recipientRoles.where((r) => r != role).toList();
                                      _draft = [...current]..[index] = rule.copyWith(recipientRoles: roles);
                                    })
                                  : null,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            Wrap(
              spacing: 8,
              children: [
                FilledButton(onPressed: _draft == null || _saving ? null : _save, child: Text(context.l10n.nsSaveRules)),
                OutlinedButton.icon(onPressed: _runNow, icon: const Icon(Icons.play_arrow_rounded), label: Text(context.l10n.nsCheckNow)),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _DeliveryTab extends ConsumerWidget {
  const _DeliveryTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final log = ref.watch(deliveryLogProvider);
    final now = DateTime.now();
    return RefreshIndicator(
      onRefresh: () => ref.refresh(deliveryLogProvider.future),
      child: log.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, context.l10n.nsCouldNotLoadLog), onRetry: () => ref.invalidate(deliveryLogProvider), busy: log.isLoading),
        data: (entries) => entries.isEmpty
            ? ListView(children: [Padding(padding: const EdgeInsets.all(24), child: Text(context.l10n.nsNoEmails))])
            : ListView.separated(
                itemCount: entries.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final e = entries[index];
                  final l10n = context.l10n;
                  final deliveryTitle = notificationText(
                    l10n,
                    AppNotification(id: '', category: '', severity: 'INFO', title: e.title, body: e.body, createdAt: e.createdAt, templateKey: e.templateKey, templateParams: e.templateParams),
                  ).title;
                  return ListTile(
                    leading: Icon(switch (e.status) {
                      'SENT' => Icons.mark_email_read_rounded,
                      'FAILED' => Icons.error_outline_rounded,
                      'SKIPPED' => Icons.block_rounded,
                      _ => Icons.schedule_send_rounded,
                    }),
                    title: Text(deliveryTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text([
                      l10n.nsEmailTo(e.recipient),
                      l10n.nsAttempts(enumLabel(l10n, e.status), e.attempts, timeAgoL10n(l10n, e.createdAt, now)),
                      if (e.lastError != null) l10n.nsLastError(activeLanguageCode == 'en' ? e.lastError! : l10n.errServer),
                    ].join('\n')),
                    isThreeLine: true,
                  );
                },
              ),
      ),
    );
  }
}

class _SendDialog extends ConsumerStatefulWidget {
  const _SendDialog();

  @override
  ConsumerState<_SendDialog> createState() => _SendDialogState();
}

class _SendDialogState extends ConsumerState<_SendDialog> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  final Set<String> _roles = {'OWNER', 'ADMIN', 'MANAGER', 'STAFF'};
  String _severity = 'INFO';

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FormDialog(
      title: l10n.nsSendTitle,
      submitLabel: l10n.commonSend,
      fallbackError: l10n.nsSendFallback,
      validate: () {
        if (_title.text.trim().isEmpty || _body.text.trim().isEmpty) return l10n.nsEnterTitleMessage;
        if (_roles.isEmpty) return l10n.nsChooseRole;
        return null;
      },
      onSubmit: () async {
        final messenger = ScaffoldMessenger.of(context);
        final count = await ref.read(notificationsRepositoryProvider).send(
          requireWorkspaceIdFromWidget(ref),
          title: _title.text.trim(),
          body: _body.text.trim(),
          severity: _severity,
          roles: _roles.toList(),
        );
        refreshNotifications(ref);
        messenger.showSnackBar(SnackBar(content: Text(l10n.nsSentTo(count))));
      },
      children: [
        TextField(controller: _title, maxLength: 120, decoration: InputDecoration(labelText: l10n.nsFieldTitle)),
        TextField(controller: _body, maxLines: 4, maxLength: 1000, decoration: InputDecoration(labelText: l10n.nsFieldMessage)),
        DropdownButtonFormField<String>(
          initialValue: _severity,
          decoration: InputDecoration(labelText: l10n.nsImportance),
          items: [
            DropdownMenuItem(value: 'INFO', child: Text(l10n.nsImpNormal)),
            DropdownMenuItem(value: 'WARNING', child: Text(l10n.nsImpImportant)),
            DropdownMenuItem(value: 'CRITICAL', child: Text(l10n.nsImpUrgent)),
          ],
          onChanged: (v) => setState(() => _severity = v ?? _severity),
        ),
        Text(l10n.nsSendTo, style: Theme.of(context).textTheme.titleSmall),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final role in _assignableRoles)
              FilterChip(
                label: Text(roleLabel(l10n, role)),
                selected: _roles.contains(role),
                onSelected: (on) => setState(() => on ? _roles.add(role) : _roles.remove(role)),
              ),
          ],
        ),
      ],
    );
  }
}

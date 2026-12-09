import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/admin/admin_controller.dart';
import '../../../core/api/api_error.dart';
import '../../../core/l10n/date_l10n.dart';
import '../../../core/l10n/domain_labels.dart';
import '../../../core/l10n/role_label.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/widgets/error_retry_view.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.amTitle, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            context.l10n.amSubtitle,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          TabBar(
            controller: _tabController,
            isScrollable: true,
            tabs: [Tab(text: context.l10n.amTabWorkspaces), Tab(text: context.l10n.amTabUsers), Tab(text: context.l10n.amTabLogs)],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [_WorkspacesTab(), _UsersTab(), _SystemLogsTab()],
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkspacesTab extends ConsumerWidget {
  const _WorkspacesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workspacesAsync = ref.watch(adminWorkspacesControllerProvider);

    return workspacesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, context.l10n.amWsFailed), onRetry: () => ref.invalidate(adminWorkspacesControllerProvider), busy: workspacesAsync.isLoading),
      data: (workspaces) {
        if (workspaces.isEmpty) {
          return Center(child: Text(context.l10n.amNoWs));
        }
        return ListView.separated(
          itemCount: workspaces.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final workspace = workspaces[index];
            final roles = workspace.roleBreakdown.entries.map((e) => context.l10n.amRoleCount(e.value, roleLabel(context.l10n, e.key))).join(', ');
            return ListTile(
              leading: const Icon(Icons.business_rounded),
              title: Text(workspace.name),
              subtitle: Text(
                [
                  context.l10n.amWsLine1(workspace.slug, workspace.memberCount, roles.isNotEmpty ? ' ($roles)' : ''),
                  if (workspace.ownerEmail != null) context.l10n.amWsOwner(workspace.ownerName ?? workspace.ownerEmail!),
                  context.l10n.amWsLine3(formatDateL10n(context.l10n.localeName, workspace.createdAt), workspace.animalCount, workspace.landParcelCount, workspace.transactionCount),
                ].join('\n'),
              ),
              isThreeLine: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: context.l10n.amFeatureFlags,
                    icon: const Icon(Icons.toggle_on_outlined),
                    onPressed: () => showDialog<void>(context: context, builder: (_) => _FeatureFlagsDialog(workspaceId: workspace.id, workspaceName: workspace.name)),
                  ),
                  Switch(
                    value: workspace.isActive,
                    onChanged: (value) async {
                      try {
                        await ref.read(adminWorkspacesControllerProvider.notifier).setActive(workspace.id, value);
                      } on DioException catch (error) {
                        if (context.mounted) _showError(context, error);
                      }
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _UsersTab extends ConsumerWidget {
  const _UsersTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(adminUsersControllerProvider);

    return usersAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, context.l10n.amUsersFailed), onRetry: () => ref.invalidate(adminUsersControllerProvider), busy: usersAsync.isLoading),
      data: (users) {
        return ListView.separated(
          itemCount: users.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final user = users[index];
            final workspaceList = user.workspaces.isEmpty
                ? context.l10n.amNoWorkspaces
                : user.workspaces.map((w) => '${w.name} (${roleLabel(context.l10n, w.role)})').join(', ');
            return ListTile(
              leading: CircleAvatar(child: Text(user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : '?')),
              title: Text(user.fullName),
              subtitle: Text(
                [
                  context.l10n.amUserLine1(user.email, enumLabel(context.l10n, user.globalRole), user.mfaEnabled ? context.l10n.amMfaOn : '', user.preferredLanguage == 'ur' ? context.l10n.amLangUr : context.l10n.amLangEn),
                  context.l10n.amJoined(formatDateL10n(context.l10n.localeName, user.createdAt)) +
                      (user.lastLoginAt != null ? context.l10n.amLastLogin(formatDateL10n(context.l10n.localeName, user.lastLoginAt!)) : context.l10n.amNeverLogged),
                  workspaceList,
                ].join('\n'),
              ),
              isThreeLine: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: context.l10n.amResetCodeTip,
                    icon: const Icon(Icons.lock_reset_rounded),
                    onPressed: () => _generateResetCode(context, ref, user.id, user.email),
                  ),
                  if (user.globalRole == 'SUPER_ADMIN_OWNER')
                    Tooltip(message: context.l10n.amOwnerLocked, child: const Icon(Icons.lock_outline))
                  else
                    Switch(
                      value: user.isActive,
                      onChanged: (value) async {
                        try {
                          await ref.read(adminUsersControllerProvider.notifier).setActive(user.id, value);
                        } on DioException catch (error) {
                          if (context.mounted) _showError(context, error);
                        }
                      },
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _SystemLogsTab extends ConsumerStatefulWidget {
  const _SystemLogsTab();

  @override
  ConsumerState<_SystemLogsTab> createState() => _SystemLogsTabState();
}

class _SystemLogsTabState extends ConsumerState<_SystemLogsTab> {
  final _actionController = TextEditingController();

  @override
  void dispose() {
    _actionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final logsAsync = ref.watch(systemLogsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _actionController,
                  decoration: InputDecoration(labelText: context.l10n.amFilterHint, isDense: true),
                  onSubmitted: (value) => ref.read(systemLogActionFilterProvider.notifier).set(value),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: context.l10n.amApplyFilter,
                icon: const Icon(Icons.search_rounded),
                onPressed: () => ref.read(systemLogActionFilterProvider.notifier).set(_actionController.text),
              ),
              IconButton(
                tooltip: context.l10n.amRefresh,
                icon: const Icon(Icons.refresh_rounded),
                onPressed: () => ref.invalidate(systemLogsProvider),
              ),
            ],
          ),
        ),
        Expanded(
          child: logsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, context.l10n.amLogsFailed), onRetry: () => ref.invalidate(systemLogsProvider), busy: logsAsync.isLoading),
            data: (logs) {
              if (logs.isEmpty) {
                return Center(child: Text(context.l10n.amNoLogs));
              }
              return ListView.separated(
                itemCount: logs.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final log = logs[index];
                  return ListTile(
                    dense: true,
                    leading: const Icon(Icons.receipt_long_rounded, size: 20),
                    title: Text(log.action, style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()])),
                    subtitle: Text(
                      '${log.entityType}${log.entityId != null ? ' · ${log.entityId}' : ''} · '
                      '${log.workspaceName ?? context.l10n.amPlatformLevel} · ${log.actorEmail ?? context.l10n.amSystem}',
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Text('${formatDateL10n(context.l10n.localeName, log.createdAt)} ${DateFormat('HH:mm').format(log.createdAt)}', style: Theme.of(context).textTheme.bodySmall),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

Future<void> _generateResetCode(BuildContext context, WidgetRef ref, String userId, String email) async {
  try {
    final result = await ref.read(adminRepositoryProvider).generatePasswordResetCode(userId);
    if (!context.mounted) return;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.amResetTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(dialogContext.l10n.amResetBody(email)),
            const SizedBox(height: 12),
            SelectableText(result.code, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: 6)),
            const SizedBox(height: 8),
            Text(dialogContext.l10n.amExpires(timeLabelL10n(dialogContext.l10n, result.expiresAt.toLocal().hour, result.expiresAt.toLocal().minute)), style: Theme.of(dialogContext).textTheme.bodySmall),
          ],
        ),
        actions: [FilledButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(dialogContext.l10n.commonDone))],
      ),
    );
  } on DioException catch (error) {
    if (context.mounted) _showError(context, error);
  }
}

class _FeatureFlagsDialog extends ConsumerWidget {
  const _FeatureFlagsDialog({required this.workspaceId, required this.workspaceName});
  final String workspaceId;
  final String workspaceName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flagsAsync = ref.watch(adminFeatureFlagsProvider(workspaceId));
    return AlertDialog(
      title: Text(context.l10n.amFlagsTitle(workspaceName)),
      content: SizedBox(
        width: 360,
        child: flagsAsync.when(
          loading: () => const SizedBox(height: 120, child: Center(child: CircularProgressIndicator())),
          error: (error, _) => Text(apiErrorMessage(error, context.l10n.amFlagsFailed)),
          data: (flags) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final flag in flags)
                SwitchListTile(
                  title: Text(_flagLabel(context, flag.key)),
                  value: flag.enabled,
                  onChanged: (value) async {
                    try {
                      await ref.read(adminRepositoryProvider).setFeatureFlag(workspaceId, flag.key, value);
                      ref.invalidate(adminFeatureFlagsProvider(workspaceId));
                    } on DioException catch (error) {
                      if (context.mounted) _showError(context, error);
                    }
                  },
                ),
            ],
          ),
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.l10n.commonClose))],
    );
  }
}

/// The real module name shown elsewhere in the app (sidebar, screen titles)
/// for each flag key, in the user's language.
String _flagLabel(BuildContext context, String key) {
  final l = context.l10n;
  return switch (key) {
    'crops' => l.navCrops,
    'milk_records' => l.navMilkRecords,
    'household_accounts' => l.navHouseholdAccounts,
    'ai_assistant' => l.navAiAssistant,
    _ => key[0].toUpperCase() + key.substring(1).replaceAll('_', ' '),
  };
}

void _showError(BuildContext context, DioException error) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiErrorMessage(error, context.l10n.amActionFailed))));
}

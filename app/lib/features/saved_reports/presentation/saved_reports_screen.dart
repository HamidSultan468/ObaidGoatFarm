import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/accounting/accounting_controller.dart';
import '../../../core/analytics/analytics_controller.dart';
import '../../../core/analytics/report_texts.dart';
import '../../../core/l10n/date_l10n.dart';
import '../../../core/api/api_error.dart';
import '../../../core/saved_reports/saved_reports.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/widgets/error_retry_view.dart';

/// Each entry is just a name + report type + the query params that were on
/// screen — opening one re-runs the real, already role-gated report, never
/// a stored snapshot of its figures.
class SavedReportsScreen extends ConsumerWidget {
  const SavedReportsScreen({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref, SavedReport report) async {
    final l10n = context.l10n;
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(savedReportsRepositoryProvider).delete(workspaceId, report.id);
      ref.invalidate(savedReportsProvider);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.srDeleteFailed))));
    }
  }

  void _open(BuildContext context, WidgetRef ref, SavedReport report) {
    ref.read(reportSelectionProvider.notifier).loadSelection(report.reportType, report.params);
    context.go('/reports');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedAsync = ref.watch(savedReportsProvider);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.l10n.srTitle, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(context.l10n.srSubtitle, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 16),
          Expanded(
            child: savedAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, context.l10n.srLoadFailed), onRetry: () => ref.invalidate(savedReportsProvider), busy: savedAsync.isLoading),
              data: (reports) {
                if (reports.isEmpty) {
                  return Center(child: Text(context.l10n.srEmpty));
                }
                return ListView.separated(
                  itemCount: reports.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final report = reports[index];
                    return ListTile(
                      leading: const Icon(Icons.bookmark_rounded),
                      title: Text(report.name),
                      subtitle: Text(context.l10n.srSubtitleRow(reportNameLabel(context.l10n, report.reportType), formatDateL10n(context.l10n.localeName, report.createdAt))),
                      onTap: () => _open(context, ref, report),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton(onPressed: () => _open(context, ref, report), child: Text(context.l10n.srOpen)),
                          IconButton(tooltip: context.l10n.commonDelete, icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _delete(context, ref, report)),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

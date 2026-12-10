import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/accounting/accounting_controller.dart' show requireWorkspaceIdFromWidget;
import '../../../../core/analytics/analytics_controller.dart';
import '../../../../core/analytics/report_automation.dart';
import '../../../../core/analytics/report_texts.dart';
import '../../../../core/api/api_error.dart';
import '../../../../core/l10n/date_l10n.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/chawli_theme.dart';
import '../../../../core/widgets/chawli_page.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../../../reports/presentation/widgets/report_extras.dart' show formatName;

String frequencyName(BuildContext context, String frequency) => switch (frequency) {
  'WEEKLY' => context.l10n.raWeekly,
  'MONTHLY' => context.l10n.raMonthly,
  _ => context.l10n.raDaily,
};

String _size(int bytes) => bytes < 1024 ? '$bytes B' : bytes < 1024 * 1024 ? '${(bytes / 1024).toStringAsFixed(1)} KB' : '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';

/// Scheduled reports (D077): each makes its report file by itself; the files
/// appear in [GeneratedFilesSection] below.
class ReportSchedulesSection extends ConsumerWidget {
  const ReportSchedulesSection({super.key});

  Future<void> _act(BuildContext context, WidgetRef ref, Future<void> Function(ReportAutomationRepository repo, String workspaceId) action, {String? done}) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action(ref.read(reportAutomationRepositoryProvider), requireWorkspaceIdFromWidget(ref));
      ref.invalidate(reportSchedulesProvider);
      ref.invalidate(generatedReportsProvider);
      if (done != null) messenger.showSnackBar(SnackBar(content: Text(done)));
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.raActionFailed))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final schedulesAsync = ref.watch(reportSchedulesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChawliSectionTitle(l10n.raSchedules),
        const SizedBox(height: 4),
        Text(l10n.raSchedulesHelp, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.icon(
            onPressed: () => showDialog<void>(context: context, builder: (_) => const AddReportScheduleDialog()),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.raAddSchedule),
          ),
        ),
        const SizedBox(height: 8),
        schedulesAsync.when(
          loading: () => const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
          error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, l10n.raLoadFailed), onRetry: () => ref.invalidate(reportSchedulesProvider), busy: schedulesAsync.isLoading),
          data: (schedules) => schedules.isEmpty
              ? Text(l10n.raNoSchedules, style: Theme.of(context).textTheme.bodySmall)
              : Column(
                  children: [
                    for (final s in schedules)
                      Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(child: Text(reportNameLabel(l10n, s.reportType), style: Theme.of(context).textTheme.titleMedium)),
                                  Switch(value: s.isActive, onChanged: (value) => _act(context, ref, (repo, w) => repo.setScheduleActive(w, s.id, value))),
                                ],
                              ),
                              Text(l10n.raScheduleRow(frequencyName(context, s.frequency), s.timeOfDay, formatName(context, s.format))),
                              if (s.isActive) Text(l10n.raNextRun('${formatDateL10n(l10n.localeName, s.nextRunAt)} ${s.timeOfDay}'), style: Theme.of(context).textTheme.bodySmall),
                              if (s.lastError != null) Text(l10n.raLastFailed, style: TextStyle(color: ChawliColors.warn)),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: () => _act(context, ref, (repo, w) => repo.runScheduleNow(w, s.id), done: l10n.raMadeNow),
                                    icon: const Icon(Icons.play_arrow_rounded),
                                    label: Text(l10n.raMakeNow),
                                  ),
                                  IconButton(
                                    tooltip: l10n.commonDelete,
                                    icon: const Icon(Icons.delete_outline_rounded),
                                    onPressed: () => _act(context, ref, (repo, w) => repo.deleteSchedule(w, s.id)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// The files the schedules made, newest first, with download.
class GeneratedFilesSection extends ConsumerWidget {
  const GeneratedFilesSection({super.key});

  Future<void> _download(BuildContext context, WidgetRef ref, GeneratedReportFile file) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final bytes = await ref.read(reportAutomationRepositoryProvider).downloadFile(requireWorkspaceIdFromWidget(ref), file.id);
      await FilePicker.saveFile(fileName: file.fileName, bytes: bytes, mimeType: reportFormatMimeTypes[file.format]!);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.rpExportFailed))));
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, GeneratedReportFile file) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(reportAutomationRepositoryProvider).deleteFile(requireWorkspaceIdFromWidget(ref), file.id);
      ref.invalidate(generatedReportsProvider);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.raActionFailed))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filesAsync = ref.watch(generatedReportsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChawliSectionTitle(l10n.raFiles),
        const SizedBox(height: 8),
        filesAsync.when(
          loading: () => const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
          error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, l10n.raLoadFailed), onRetry: () => ref.invalidate(generatedReportsProvider), busy: filesAsync.isLoading),
          data: (files) => files.isEmpty
              ? Text(l10n.raNoFiles, style: Theme.of(context).textTheme.bodySmall)
              : ChawliListPanel(
                  child: Column(
                    children: [
                      for (var i = 0; i < files.length; i++) ...[
                        if (i > 0) const Divider(height: 1),
                        ListTile(
                          leading: Icon(files[i].format == 'pdf' ? Icons.picture_as_pdf_rounded : Icons.table_chart_rounded),
                          title: Text(reportNameLabel(l10n, files[i].reportType)),
                          subtitle: Text(
                            [
                              if (files[i].periodTo != null)
                                files[i].periodFrom == null || files[i].periodFrom == files[i].periodTo
                                    ? files[i].periodTo!
                                    : l10n.raPeriod(files[i].periodFrom!, files[i].periodTo!),
                              '${formatName(context, files[i].format)} · ${_size(files[i].sizeBytes)}',
                            ].join('\n'),
                          ),
                          isThreeLine: files[i].periodTo != null,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(tooltip: l10n.commonDownload, icon: const Icon(Icons.download_rounded), onPressed: () => _download(context, ref, files[i])),
                              IconButton(tooltip: l10n.commonDelete, icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _delete(context, ref, files[i])),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

/// Choose the report, how often, the time and the file type.
class AddReportScheduleDialog extends ConsumerStatefulWidget {
  const AddReportScheduleDialog({super.key});

  @override
  ConsumerState<AddReportScheduleDialog> createState() => _AddReportScheduleDialogState();
}

class _AddReportScheduleDialogState extends ConsumerState<AddReportScheduleDialog> {
  String? _report;
  String _frequency = 'DAILY';
  TimeOfDay _time = const TimeOfDay(hour: 21, minute: 0);
  String _format = 'pdf';

  String get _timeText => '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final available = ref.watch(availableReportsProvider).value ?? const <String>[];
    final report = _report ?? (available.isEmpty ? null : available.first);
    return FormDialog(
      title: l10n.raAddSchedule,
      submitLabel: l10n.commonSave,
      fallbackError: l10n.raScheduleFailed,
      validate: () => report == null ? l10n.raActionFailed : null,
      onSubmit: () async {
        await ref.read(reportAutomationRepositoryProvider).createSchedule(
          requireWorkspaceIdFromWidget(ref),
          reportType: report!,
          frequency: _frequency,
          timeOfDay: _timeText,
          format: _format,
        );
        ref.invalidate(reportSchedulesProvider);
      },
      children: [
        DropdownButtonFormField<String>(
          initialValue: report,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.rpReportField),
          items: [for (final id in available) DropdownMenuItem(value: id, child: Text(reportNameLabel(l10n, id), overflow: TextOverflow.ellipsis))],
          onChanged: (value) => setState(() => _report = value),
        ),
        const SizedBox(height: 12),
        Text(l10n.raFrequency, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 6),
        SegmentedButton<String>(
          segments: [for (final f in const ['DAILY', 'WEEKLY', 'MONTHLY']) ButtonSegment(value: f, label: FittedBox(fit: BoxFit.scaleDown, child: Text(frequencyName(context, f), maxLines: 1)))],
          selected: {_frequency},
          showSelectedIcon: false,
          onSelectionChanged: (s) => setState(() => _frequency = s.first),
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: () async {
            final picked = await showTimePicker(context: context, initialTime: _time);
            if (picked != null) setState(() => _time = picked);
          },
          child: InputDecorator(decoration: InputDecoration(labelText: l10n.raTime, suffixIcon: const Icon(Icons.schedule_rounded)), child: Text(_timeText)),
        ),
        const SizedBox(height: 12),
        Text(l10n.raFormat, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 6),
        SegmentedButton<String>(
          segments: [for (final f in const ['csv', 'xlsx', 'pdf']) ButtonSegment(value: f, label: FittedBox(fit: BoxFit.scaleDown, child: Text(formatName(context, f), maxLines: 1)))],
          selected: {_format},
          showSelectedIcon: false,
          onSelectionChanged: (s) => setState(() => _format = s.first),
        ),
      ],
    );
  }
}

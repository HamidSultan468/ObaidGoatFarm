import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/accounting/accounting_controller.dart' show requireWorkspaceIdFromWidget;
import '../../../core/analytics/analytics_controller.dart';
import '../../../core/analytics/analytics_format.dart';
import '../../../core/analytics/analytics_models.dart';
import '../../../core/analytics/report_texts.dart';
import '../../../core/l10n/active_locale.dart';
import '../../../core/api/api_error.dart';
import '../../../core/saved_reports/saved_reports.dart';
import '../../../core/theme/app_brand_colors.dart';
import '../../../core/widgets/date_field.dart';
import '../../../core/widgets/monthly_trend_chart.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/widgets/error_retry_view.dart';
import '../../../core/widgets/chawli_page.dart';
import 'widgets/report_extras.dart';

const _exportFormats = ['csv', 'xlsx', 'pdf'];
const _exportMimeTypes = {
  'csv': 'text/csv',
  'xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  'pdf': 'application/pdf',
};

/// Report picker + date filters + CSV/Excel/PDF export, rendering any
/// report the backend returns (`analytics_models.dart`'s generic
/// section/column/row shape) with one table renderer — a report added
/// later needs no new screen, only a `reportLabels` entry.
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  String? _exportingFormat;

  Future<void> _export(String format) async {
    final l10n = context.l10n;
    final selection = ref.read(reportSelectionProvider);
    final query = selection.toQuery();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _exportingFormat = format);
    try {
      final bytes = await ref
          .read(analyticsRepositoryProvider)
          .export(requireWorkspaceIdFromWidget(ref), selection.report, format, from: query['from'], to: query['to'], asOf: query['asOf']);
      final stamp = DateTime.now().toIso8601String().substring(0, 10);
      await FilePicker.saveFile(fileName: '${selection.report}-$stamp.$format', bytes: bytes, mimeType: _exportMimeTypes[format]!);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.rpExportFailed))));
    } finally {
      if (mounted) setState(() => _exportingFormat = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final availableAsync = ref.watch(availableReportsProvider);
    final selection = ref.watch(reportSelectionProvider);

    // The report menu is role-driven server-side; if the signed-in member
    // can't open the currently selected report (e.g. switching to a STAFF
    // workspace), fall back to the first one they can.
    ref.listen(availableReportsProvider, (previous, next) {
      next.whenData((available) {
        if (available.isNotEmpty && !available.contains(ref.read(reportSelectionProvider).report)) {
          ref.read(reportSelectionProvider.notifier).selectReport(available.first);
        }
      });
    });

    final header = ChawliPageHeader(
      title: context.l10n.rpScreenTitle,
      actions: [
        OutlinedButton.icon(
          onPressed: () => context.go('/saved-reports'),
          icon: const Icon(Icons.event_repeat_rounded),
          label: Text(context.l10n.raSavedReportsLink),
        ),
      ],
    );

    // One scrolling page: header, filters and the report, so a phone never
    // runs out of room (D077 added buttons above the report).
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        header,
        const SizedBox(height: 16),
        availableAsync.when(
          loading: () => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
          error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, context.l10n.rpListFailed), onRetry: () => ref.invalidate(availableReportsProvider), busy: availableAsync.isLoading),
          data: (available) {
            if (available.isEmpty) {
              return ChawliEmptyState(icon: Icons.insights_rounded, message: context.l10n.rpNoneAvailable);
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _FilterBar(available: available, selection: selection, exportingFormat: _exportingFormat, onExport: _export),
                const SizedBox(height: 16),
                _ReportBody(reportId: selection.report),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _FilterBar extends ConsumerWidget {
  const _FilterBar({required this.available, required this.selection, required this.exportingFormat, required this.onExport});

  final List<String> available;
  final ReportSelection selection;
  final String? exportingFormat;
  final Future<void> Function(String format) onExport;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(reportSelectionProvider.notifier);
    final showAsOf = reportsWithAsOf.contains(selection.report);
    final showRange = !showAsOf && !reportsWithNoDateParam.contains(selection.report);

    return LayoutBuilder(builder: (context, constraints) {
    // On a phone each field takes the full width instead of a fixed 200-260.
    double fieldWidth(double wide) => constraints.maxWidth < 600 ? constraints.maxWidth : wide;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 12,
          children: [
            SizedBox(
              width: fieldWidth(260),
              child: DropdownButtonFormField<String>(
                initialValue: selection.report,
                isExpanded: true,
                decoration: InputDecoration(labelText: context.l10n.rpReportField),
                items: [
                  for (final id in available)
                    DropdownMenuItem(value: id, child: Text(reportNameLabel(context.l10n, id), overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (value) {
                  if (value != null) controller.selectReport(value);
                },
              ),
            ),
            if (showAsOf)
              SizedBox(width: fieldWidth(200), child: DateField(label: context.l10n.rpAsOf, value: selection.asOf, onChanged: controller.setAsOf)),
            if (showRange) ...[
              SizedBox(
                width: fieldWidth(200),
                child: DateField(label: context.l10n.rpFrom, value: selection.from, onChanged: controller.setFrom, onCleared: () => controller.setFrom(null)),
              ),
              SizedBox(
                width: fieldWidth(200),
                child: DateField(label: context.l10n.rpTo, value: selection.to, onChanged: controller.setTo, onCleared: () => controller.setTo(null)),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final format in _exportFormats)
              OutlinedButton.icon(
                onPressed: exportingFormat == null ? () => onExport(format) : null,
                icon: const Icon(Icons.download_rounded, size: 18),
                label: Text(switch (format) {
                  'xlsx' => context.l10n.rpFormatExcel,
                  'csv' => context.l10n.rpFormatCsv,
                  _ => context.l10n.rpFormatPdf,
                }),
              ),
            if (exportingFormat != null) const Padding(padding: EdgeInsets.all(8), child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))),
            OutlinedButton.icon(
              onPressed: () => showDialog<void>(context: context, builder: (_) => _SaveReportDialog(selection: selection)),
              icon: const Icon(Icons.bookmark_add_outlined, size: 18),
              label: Text(context.l10n.rpSaveThis),
            ),
            OutlinedButton.icon(
              onPressed: () {
                final document = ref.read(reportResultProvider).value?.document;
                if (document == null) return;
                showDialog<void>(context: context, builder: (_) => SaveExportTemplateDialog(selection: selection, document: document));
              },
              icon: const Icon(Icons.playlist_add_check_rounded, size: 18),
              label: Text(context.l10n.raSaveTemplate),
            ),
          ],
        ),
        const ExportTemplatesBar(),
      ],
    );
    });
  }
}

class _ReportBody extends ConsumerWidget {
  const _ReportBody({required this.reportId});
  final String reportId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultAsync = ref.watch(reportResultProvider);

    return resultAsync.when(
      loading: () => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
      error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, context.l10n.rpLoadFailed), onRetry: () => ref.invalidate(reportResultProvider), busy: resultAsync.isLoading),
      data: (result) {
        final trend = reportId == 'financial-summary' ? result.data['trend'] as List<dynamic>? : null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(reportPeriodLabel(context.l10n, result.document.period), style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 16),
            if (trend != null && trend.isNotEmpty) ...[_TrendChart(trend: trend.cast<Map<String, dynamic>>()), const SizedBox(height: 16)],
            // Every other report has its own chart too (D077), from the same rows as its tables.
            if (reportId != 'financial-summary') ReportChartCard(chart: result.chart),
            for (final section in result.document.sections) _ReportSectionCard(section: section),
          ],
        );
      },
    );
  }
}

class _ReportSectionCard extends StatelessWidget {
  const _ReportSectionCard({required this.section});
  final ReportSection section;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(reportText(context.l10n, section.title), style: chawliSectionTitleStyle(Theme.of(context))),
            const SizedBox(height: 12),
            if (section.rows.isEmpty && section.totals == null)
              Text(context.l10n.rpNoDataPeriod)
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: [for (final c in section.columns) DataColumn(label: Text(reportText(context.l10n, c.label)), numeric: isNumericReportCell(c.type))],
                  rows: [
                    for (final row in section.rows)
                      DataRow(cells: [for (final c in section.columns) DataCell(Text(reportCellText(context.l10n, c.key, c.type, row[c.key], formatReportCell(row[c.key], c.type))))]),
                    if (section.totals != null)
                      DataRow(
                        color: WidgetStateProperty.all(Theme.of(context).colorScheme.surfaceContainerHighest),
                        cells: [
                          for (final c in section.columns)
                            DataCell(Text(reportCellText(context.l10n, c.key, c.type, section.totals![c.key], formatReportCell(section.totals![c.key], c.type)), style: const TextStyle(fontWeight: FontWeight.w700))),
                        ],
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TrendChart extends StatelessWidget {
  const _TrendChart({required this.trend});
  final List<Map<String, dynamic>> trend;

  @override
  Widget build(BuildContext context) {
    final brand = AppBrandColors.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title on its own line, legend wraps below it: never overflows
            // on a phone or with longer Urdu labels.
            Text(context.l10n.rpMonthlyTrend, style: chawliSectionTitleStyle(Theme.of(context))),
            const SizedBox(height: 8),
            Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                TrendLegend(color: brand.income, label: context.l10n.rpIncome),
                TrendLegend(color: brand.expense, label: context.l10n.rpExpenses),
                TrendLegend(color: brand.profit, label: context.l10n.rpNet),
              ],
            ),
            const SizedBox(height: 16),
            MonthlyTrendChart(trend: trend),
          ],
        ),
      ),
    );
  }
}

class _SaveReportDialog extends ConsumerStatefulWidget {
  const _SaveReportDialog({required this.selection});
  final ReportSelection selection;

  @override
  ConsumerState<_SaveReportDialog> createState() => _SaveReportDialogState();
}

class _SaveReportDialogState extends ConsumerState<_SaveReportDialog> {
  late final _name = TextEditingController(text: reportNameLabel(currentL10n(), widget.selection.report));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    return AlertDialog(
      title: Text(l10n.rpSaveThis),
      content: TextField(controller: _name, autofocus: true, decoration: InputDecoration(labelText: l10n.commonName)),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonCancel)),
        FilledButton(
          onPressed: () async {
            final navigator = Navigator.of(context);
            final messenger = ScaffoldMessenger.of(context);
            try {
              await ref.read(savedReportsRepositoryProvider).create(
                workspaceId,
                name: _name.text.trim().isEmpty ? reportNameLabel(l10n, widget.selection.report) : _name.text.trim(),
                reportType: widget.selection.report,
                params: widget.selection.toQuery(),
              );
              ref.invalidate(savedReportsProvider);
              navigator.pop();
              messenger.showSnackBar(SnackBar(content: Text(l10n.rpSaved)));
            } catch (error) {
              messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.rpSaveFailed))));
            }
          },
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }
}

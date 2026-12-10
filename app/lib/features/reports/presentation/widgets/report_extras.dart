import 'dart:math' as math;

import 'package:file_picker/file_picker.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/accounting/accounting_controller.dart' show requireWorkspaceIdFromWidget;
import '../../../../core/analytics/analytics_controller.dart';
import '../../../../core/analytics/analytics_models.dart';
import '../../../../core/analytics/report_automation.dart';
import '../../../../core/analytics/report_texts.dart';
import '../../../../core/api/api_error.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/chawli_theme.dart';
import '../../../../core/widgets/chawli_page.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../../../../core/widgets/monthly_trend_chart.dart' show TrendLegend;

String formatName(BuildContext context, String format) => switch (format) {
  'xlsx' => context.l10n.rpFormatExcel,
  'csv' => context.l10n.rpFormatCsv,
  _ => context.l10n.rpFormatPdf,
};

/// One report's own chart (D077): bars per row, one colour per series, the
/// same real figures as the table below it.
class ReportChartCard extends StatelessWidget {
  const ReportChartCard({super.key, required this.chart});
  final ReportChart? chart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chart = this.chart;
    // Income / money in is green, expense / money out is red, the third series gold (UI_UX.md).
    final colors = [ChawliColors.ok, ChawliColors.fail, ChawliColors.goldHi];
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: chart == null || chart.labels.isEmpty
            ? Row(
                children: [
                  Icon(Icons.bar_chart_rounded, color: ChawliColors.muted),
                  const SizedBox(width: 8),
                  Expanded(child: Text(l10n.raNoChart)),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(reportText(l10n, chart.title), style: chawliSectionTitleStyle(Theme.of(context))),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 14,
                    runSpacing: 6,
                    children: [
                      for (final (i, s) in chart.series.indexed) TrendLegend(color: colors[i % colors.length], label: reportText(l10n, s.label)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _Bars(chart: chart, colors: colors),
                ],
              ),
      ),
    );
  }
}

class _Bars extends StatelessWidget {
  const _Bars({required this.chart, required this.colors});
  final ReportChart chart;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final values = [for (final s in chart.series) [for (final v in s.values) double.tryParse(v) ?? 0]];
    final all = values.expand((v) => v);
    final maxY = all.isEmpty ? 1.0 : math.max(all.reduce(math.max), 0.0);
    final minY = all.isEmpty ? 0.0 : math.min(all.reduce(math.min), 0.0);
    final groupWidth = 14.0 * chart.series.length + 18;
    final width = math.max(groupWidth * chart.labels.length, 280.0);
    final labelStyle = Theme.of(context).textTheme.bodySmall;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: width,
        height: 220,
        child: BarChart(
          BarChartData(
            maxY: maxY == minY ? maxY + 1 : maxY * 1.1,
            minY: minY * 1.1,
            gridData: const FlGridData(show: true, drawVerticalLine: false),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 32,
                  getTitlesWidget: (value, meta) {
                    final i = value.toInt();
                    if (i < 0 || i >= chart.labels.length) return const SizedBox.shrink();
                    return SideTitleWidget(
                      meta: meta,
                      child: SizedBox(
                        width: groupWidth,
                        child: Text(chart.labels[i], style: labelStyle, maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis),
                      ),
                    );
                  },
                ),
              ),
            ),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipItem: (group, groupIndex, rod, rodIndex) => BarTooltipItem(
                  '${chart.labels[group.x]}\n${chart.series[rodIndex].values[group.x]}',
                  TextStyle(color: Theme.of(context).colorScheme.onInverseSurface, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            barGroups: [
              for (var i = 0; i < chart.labels.length; i++)
                BarChartGroupData(
                  x: i,
                  barsSpace: 3,
                  barRods: [
                    for (var s = 0; s < chart.series.length; s++)
                      BarChartRodData(toY: i < values[s].length ? values[s][i] : 0, color: colors[s % colors.length], width: 11, borderRadius: BorderRadius.circular(3)),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Saved export templates as one-tap buttons (D078).
class ExportTemplatesBar extends ConsumerStatefulWidget {
  const ExportTemplatesBar({super.key});

  @override
  ConsumerState<ExportTemplatesBar> createState() => _ExportTemplatesBarState();
}

class _ExportTemplatesBarState extends ConsumerState<ExportTemplatesBar> {
  String? _busyId;

  Future<void> _export(ExportTemplate template) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busyId = template.id);
    try {
      final bytes = await ref.read(reportAutomationRepositoryProvider).exportTemplate(requireWorkspaceIdFromWidget(ref), template.id);
      final stamp = DateTime.now().toIso8601String().substring(0, 10);
      await FilePicker.saveFile(fileName: '${template.reportType}-$stamp.${template.format}', bytes: bytes, mimeType: reportFormatMimeTypes[template.format]!);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.rpExportFailed))));
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _delete(ExportTemplate template) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(reportAutomationRepositoryProvider).deleteTemplate(requireWorkspaceIdFromWidget(ref), template.id);
      ref.invalidate(exportTemplatesProvider);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.raActionFailed))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final templates = ref.watch(exportTemplatesProvider).value ?? const <ExportTemplate>[];
    if (templates.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.raTemplates, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in templates)
                InputChip(
                  avatar: _busyId == t.id
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.download_rounded, size: 18),
                  label: Text('${t.name} · ${formatName(context, t.format)}'),
                  onPressed: _busyId == null ? () => _export(t) : null,
                  onDeleted: () => _delete(t),
                  deleteButtonTooltipMessage: context.l10n.commonDelete,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

const _rangeKinds = ['TODAY', 'LAST_7_DAYS', 'LAST_30_DAYS', 'THIS_MONTH', 'LAST_MONTH', 'THIS_YEAR', 'CUSTOM'];

String rangeKindName(BuildContext context, String kind) {
  final l10n = context.l10n;
  return switch (kind) {
    'TODAY' => l10n.raRangeToday,
    'LAST_7_DAYS' => l10n.raRange7,
    'LAST_30_DAYS' => l10n.raRange30,
    'THIS_MONTH' => l10n.raRangeThisMonth,
    'LAST_MONTH' => l10n.raRangeLastMonth,
    'THIS_YEAR' => l10n.raRangeThisYear,
    _ => l10n.raRangeCustom,
  };
}

/// Saves the report on screen as an export template: its columns (ticked),
/// a date range that moves with the calendar (or the dates on screen) and a format.
class SaveExportTemplateDialog extends ConsumerStatefulWidget {
  const SaveExportTemplateDialog({super.key, required this.selection, required this.document});
  final ReportSelection selection;
  final ReportDocument document;

  @override
  ConsumerState<SaveExportTemplateDialog> createState() => _SaveExportTemplateDialogState();
}

class _SaveExportTemplateDialogState extends ConsumerState<SaveExportTemplateDialog> {
  final _name = TextEditingController();
  final _columns = <String>{};
  String _rangeKind = 'THIS_MONTH';
  String _format = 'xlsx';

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final columns = <String, String>{};
    for (final section in widget.document.sections) {
      for (final c in section.columns) {
        columns.putIfAbsent(c.key, () => reportText(l10n, c.label));
      }
    }
    final hasRange = !reportsWithNoDateParam.contains(widget.selection.report);

    return FormDialog(
      title: l10n.raSaveTemplate,
      submitLabel: l10n.commonSave,
      fallbackError: l10n.raTemplateFailed,
      validate: () => _name.text.trim().isEmpty ? l10n.raNeedName : null,
      onSubmit: () async {
        final messenger = ScaffoldMessenger.of(context);
        final custom = _rangeKind == 'CUSTOM';
        await ref.read(reportAutomationRepositoryProvider).createTemplate(
          requireWorkspaceIdFromWidget(ref),
          name: _name.text.trim(),
          reportType: widget.selection.report,
          columns: [for (final key in columns.keys) if (_columns.contains(key)) key],
          rangeKind: hasRange ? _rangeKind : 'TODAY',
          format: _format,
          rangeFrom: custom ? (widget.selection.from ?? widget.selection.asOf ?? DateTime.now()) : null,
          rangeTo: custom ? (widget.selection.to ?? widget.selection.asOf ?? DateTime.now()) : null,
        );
        ref.invalidate(exportTemplatesProvider);
        messenger.showSnackBar(SnackBar(content: Text(l10n.raTemplateSaved)));
      },
      children: [
        TextField(controller: _name, decoration: InputDecoration(labelText: l10n.raTemplateName)),
        const SizedBox(height: 12),
        if (hasRange) ...[
          DropdownButtonFormField<String>(
            initialValue: _rangeKind,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.raRange),
            items: [for (final kind in _rangeKinds) DropdownMenuItem(value: kind, child: Text(rangeKindName(context, kind)))],
            onChanged: (value) => setState(() => _rangeKind = value ?? _rangeKind),
          ),
          const SizedBox(height: 12),
        ],
        Text(l10n.raFormat, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 6),
        SegmentedButton<String>(
          segments: [for (final f in const ['csv', 'xlsx', 'pdf']) ButtonSegment(value: f, label: FittedBox(fit: BoxFit.scaleDown, child: Text(formatName(context, f), maxLines: 1)))],
          selected: {_format},
          showSelectedIcon: false,
          onSelectionChanged: (s) => setState(() => _format = s.first),
        ),
        const SizedBox(height: 12),
        ChawliSectionTitle(l10n.raColumns),
        Text(l10n.raAllColumnsHint, style: Theme.of(context).textTheme.bodySmall),
        for (final entry in columns.entries)
          CheckboxListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            value: _columns.contains(entry.key),
            title: Text(entry.value),
            onChanged: (checked) => setState(() => checked == true ? _columns.add(entry.key) : _columns.remove(entry.key)),
          ),
      ],
    );
  }
}

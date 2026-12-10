import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../accounting/accounting_controller.dart';
import '../api/api_client.dart';
import '../auth/auth_controller.dart';
import '../l10n/active_locale.dart';

/// The chart of one report (D077): bars built on the server from the same
/// rows as the tables, so they always show the same real figures.
class ReportChart {
  const ReportChart({required this.title, required this.labels, required this.series});
  final String title;
  final List<String> labels;
  final List<ReportChartSeries> series;

  static ReportChart? fromJson(Object? json) {
    if (json is! Map) return null;
    final map = Map<String, dynamic>.from(json);
    return ReportChart(
      title: map['title'] as String,
      labels: (map['labels'] as List).map((e) => '$e').toList(),
      series: [
        for (final s in (map['series'] as List).cast<Map>())
          ReportChartSeries(key: s['key'] as String, label: s['label'] as String, values: (s['values'] as List).map((e) => '$e').toList()),
      ],
    );
  }
}

class ReportChartSeries {
  const ReportChartSeries({required this.key, required this.label, required this.values});
  final String key;
  final String label;

  /// Exact decimal strings from the server; parsed only to draw bar heights.
  final List<String> values;
}

/// A report that makes itself on a schedule (D077).
class ReportSchedule {
  const ReportSchedule({
    required this.id,
    required this.reportType,
    required this.frequency,
    required this.timeOfDay,
    required this.format,
    required this.isActive,
    required this.nextRunAt,
    this.lastRunAt,
    this.lastError,
  });

  factory ReportSchedule.fromJson(Map<String, dynamic> json) => ReportSchedule(
    id: json['id'] as String,
    reportType: json['reportType'] as String,
    frequency: json['frequency'] as String,
    timeOfDay: json['timeOfDay'] as String,
    format: json['format'] as String,
    isActive: json['isActive'] as bool,
    nextRunAt: DateTime.parse(json['nextRunAt'] as String).toLocal(),
    lastRunAt: json['lastRunAt'] == null ? null : DateTime.parse(json['lastRunAt'] as String).toLocal(),
    lastError: json['lastError'] as String?,
  );

  final String id;
  final String reportType;

  /// DAILY | WEEKLY | MONTHLY
  final String frequency;
  final String timeOfDay;
  final String format;
  final bool isActive;
  final DateTime nextRunAt;
  final DateTime? lastRunAt;
  final String? lastError;
}

/// A file a schedule made (shown in Saved Reports).
class GeneratedReportFile {
  const GeneratedReportFile({
    required this.id,
    required this.reportType,
    required this.format,
    required this.fileName,
    required this.sizeBytes,
    required this.createdAt,
    this.periodFrom,
    this.periodTo,
  });

  factory GeneratedReportFile.fromJson(Map<String, dynamic> json) => GeneratedReportFile(
    id: json['id'] as String,
    reportType: json['reportType'] as String,
    format: json['format'] as String,
    fileName: json['fileName'] as String,
    sizeBytes: json['sizeBytes'] as int,
    createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
    periodFrom: json['periodFrom'] as String?,
    periodTo: json['periodTo'] as String?,
  );

  final String id;
  final String reportType;
  final String format;
  final String fileName;
  final int sizeBytes;
  final DateTime createdAt;
  final String? periodFrom;
  final String? periodTo;
}

/// A saved export (D078): report, columns (empty = all), range and format.
class ExportTemplate {
  const ExportTemplate({required this.id, required this.name, required this.reportType, required this.columns, required this.rangeKind, required this.format});

  factory ExportTemplate.fromJson(Map<String, dynamic> json) => ExportTemplate(
    id: json['id'] as String,
    name: json['name'] as String,
    reportType: json['reportType'] as String,
    columns: (json['columns'] as List? ?? const []).cast<String>(),
    rangeKind: json['rangeKind'] as String,
    format: json['format'] as String,
  );

  final String id;
  final String name;
  final String reportType;
  final List<String> columns;
  final String rangeKind;
  final String format;
}

const reportFormatMimeTypes = {
  'csv': 'text/csv',
  'xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  'pdf': 'application/pdf',
};

class ReportAutomationRepository {
  ReportAutomationRepository(this._apiClient);
  final ApiClient _apiClient;

  String _base(String workspaceId) => '/workspaces/$workspaceId';

  Future<Uint8List> _bytes(String path, {Map<String, dynamic>? query}) async {
    final response = await _apiClient.raw.get<List<int>>(path, queryParameters: query, options: Options(responseType: ResponseType.bytes));
    return Uint8List.fromList(response.data!);
  }

  Future<List<ReportSchedule>> schedules(String workspaceId) async {
    final response = await _apiClient.raw.get('${_base(workspaceId)}/report-schedules');
    return (response.data as List).map((json) => ReportSchedule.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<void> createSchedule(String workspaceId, {required String reportType, required String frequency, required String timeOfDay, required String format}) async {
    await _apiClient.raw.post(
      '${_base(workspaceId)}/report-schedules',
      data: {'reportType': reportType, 'frequency': frequency, 'timeOfDay': timeOfDay, 'format': format, 'lang': activeLanguageCode},
    );
  }

  Future<void> setScheduleActive(String workspaceId, String id, bool isActive) async {
    await _apiClient.raw.patch('${_base(workspaceId)}/report-schedules/$id', data: {'isActive': isActive});
  }

  Future<void> runScheduleNow(String workspaceId, String id) async {
    await _apiClient.raw.post('${_base(workspaceId)}/report-schedules/$id/run');
  }

  Future<void> deleteSchedule(String workspaceId, String id) async {
    await _apiClient.raw.delete('${_base(workspaceId)}/report-schedules/$id');
  }

  Future<List<GeneratedReportFile>> files(String workspaceId) async {
    final response = await _apiClient.raw.get('${_base(workspaceId)}/generated-reports');
    return (response.data as List).map((json) => GeneratedReportFile.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<Uint8List> downloadFile(String workspaceId, String id) => _bytes('${_base(workspaceId)}/generated-reports/$id/download');

  Future<void> deleteFile(String workspaceId, String id) async {
    await _apiClient.raw.delete('${_base(workspaceId)}/generated-reports/$id');
  }

  Future<List<ExportTemplate>> templates(String workspaceId) async {
    final response = await _apiClient.raw.get('${_base(workspaceId)}/export-templates');
    return (response.data as List).map((json) => ExportTemplate.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<void> createTemplate(
    String workspaceId, {
    required String name,
    required String reportType,
    required List<String> columns,
    required String rangeKind,
    required String format,
    DateTime? rangeFrom,
    DateTime? rangeTo,
  }) async {
    String day(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    await _apiClient.raw.post(
      '${_base(workspaceId)}/export-templates',
      data: {
        'name': name,
        'reportType': reportType,
        'columns': columns,
        'rangeKind': rangeKind,
        'format': format,
        if (rangeFrom != null) 'rangeFrom': day(rangeFrom),
        if (rangeTo != null) 'rangeTo': day(rangeTo),
      },
    );
  }

  Future<void> deleteTemplate(String workspaceId, String id) async {
    await _apiClient.raw.delete('${_base(workspaceId)}/export-templates/$id');
  }

  Future<Uint8List> exportTemplate(String workspaceId, String id) =>
      _bytes('${_base(workspaceId)}/export-templates/$id/export', query: {'lang': activeLanguageCode});
}

final reportAutomationRepositoryProvider = Provider<ReportAutomationRepository>((ref) => ReportAutomationRepository(ref.watch(apiClientProvider)));

final reportSchedulesProvider = FutureProvider<List<ReportSchedule>>((ref) {
  final workspaceId = requireWorkspaceId(ref);
  return ref.read(reportAutomationRepositoryProvider).schedules(workspaceId);
});

final generatedReportsProvider = FutureProvider<List<GeneratedReportFile>>((ref) {
  final workspaceId = requireWorkspaceId(ref);
  return ref.read(reportAutomationRepositoryProvider).files(workspaceId);
});

final exportTemplatesProvider = FutureProvider<List<ExportTemplate>>((ref) {
  final workspaceId = requireWorkspaceId(ref);
  return ref.read(reportAutomationRepositoryProvider).templates(workspaceId);
});

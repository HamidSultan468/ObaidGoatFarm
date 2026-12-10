import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../accounting/accounting_controller.dart';
import '../api/api_client.dart';
import '../auth/auth_controller.dart';

/// One feeding: to one goat or to a named group (DECISIONS.md D074).
class FeedLog {
  const FeedLog({
    required this.id,
    required this.logDate,
    required this.feedType,
    required this.quantityKg,
    required this.givenBy,
    this.animalId,
    this.animalLabel,
    this.groupName,
    this.notes,
  });

  final String id;
  final DateTime logDate;
  final String? animalId;
  final String? animalLabel;
  final String? groupName;
  final String feedType;

  /// Kilograms as the server's exact 2-place decimal string (never a double).
  final String quantityKg;
  final String givenBy;
  final String? notes;

  factory FeedLog.fromJson(Map<String, dynamic> json) {
    final animal = json['animal'] as Map<String, dynamic>?;
    final tag = animal?['tagNumber'] as String?;
    final name = animal?['name'] as String?;
    return FeedLog(
      id: json['id'] as String,
      logDate: DateTime.parse(json['logDate'] as String),
      animalId: json['animalId'] as String?,
      animalLabel: tag == null ? null : (name == null || name.isEmpty ? tag : '$tag · $name'),
      groupName: json['groupName'] as String?,
      feedType: json['feedType'] as String,
      quantityKg: json['quantityKg'] as String,
      givenBy: json['givenBy'] as String,
      notes: json['notes'] as String?,
    );
  }
}

/// Feed used in one day or one week.
class FeedPeriod {
  const FeedPeriod({required this.period, required this.totalKg, required this.entries});

  /// The day, or the Monday of the week.
  final DateTime period;
  final String totalKg;
  final int entries;
}

class FeedSummary {
  const FeedSummary({required this.byWeek, required this.totalKg, required this.entries, required this.periods});
  final bool byWeek;
  final String totalKg;
  final int entries;
  final List<FeedPeriod> periods;

  factory FeedSummary.fromJson(Map<String, dynamic> json) => FeedSummary(
    byWeek: json['by'] == 'week',
    totalKg: json['totalKg'] as String,
    entries: json['entries'] as int,
    periods: [
      for (final p in (json['periods'] as List).cast<Map<String, dynamic>>())
        FeedPeriod(period: DateTime.parse(p['period'] as String), totalKg: p['totalKg'] as String, entries: p['entries'] as int),
    ],
  );
}

/// Which feedings to show: one goat (or all) over a date range (or all time).
@immutable
class FeedLogFilter {
  const FeedLogFilter({this.animalId, this.from, this.to});
  final String? animalId;
  final DateTime? from;
  final DateTime? to;

  /// The last [days] days including today, local calendar days.
  factory FeedLogFilter.lastDays(int days, {String? animalId, DateTime? now}) {
    final today = now ?? DateTime.now();
    final start = DateTime(today.year, today.month, today.day).subtract(Duration(days: days - 1));
    return FeedLogFilter(animalId: animalId, from: start, to: DateTime(today.year, today.month, today.day, 23, 59, 59));
  }

  Map<String, String> get query => {
    'animalId': ?animalId,
    if (from != null) 'from': from!.toUtc().toIso8601String(),
    if (to != null) 'to': to!.toUtc().toIso8601String(),
  };

  @override
  bool operator ==(Object other) => other is FeedLogFilter && other.animalId == animalId && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(animalId, from, to);
}

/// What the add / edit form sends: one goat or one group.
class FeedLogInput {
  const FeedLogInput({
    required this.logDate,
    required this.feedType,
    required this.quantityKg,
    required this.givenBy,
    this.animalId,
    this.groupName,
    this.notes,
  });

  final DateTime logDate;
  final String? animalId;
  final String? groupName;
  final String feedType;
  final String quantityKg;
  final String givenBy;
  final String? notes;

  /// A feeding is logged on its calendar day; noon UTC keeps that day in every time zone.
  Map<String, dynamic> toJson() => {
    'logDate': DateTime.utc(logDate.year, logDate.month, logDate.day, 12).toIso8601String(),
    'animalId': animalId,
    'groupName': groupName,
    'feedType': feedType,
    'quantityKg': quantityKg,
    'givenBy': givenBy,
    'notes': notes,
  };
}

class FeedLogsRepository {
  FeedLogsRepository(this._apiClient);
  final ApiClient _apiClient;

  String _base(String workspaceId) => '/workspaces/$workspaceId/feed-logs';

  Future<List<FeedLog>> list(String workspaceId, FeedLogFilter filter) async {
    final response = await _apiClient.raw.get(_base(workspaceId), queryParameters: filter.query);
    return (response.data as List).map((json) => FeedLog.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<FeedSummary> summary(String workspaceId, FeedLogFilter filter, {required bool byWeek}) async {
    final response = await _apiClient.raw.get('${_base(workspaceId)}/summary', queryParameters: {...filter.query, 'by': byWeek ? 'week' : 'day'});
    return FeedSummary.fromJson(response.data as Map<String, dynamic>);
  }

  Future<FeedLog> create(String workspaceId, FeedLogInput input) async {
    final data = input.toJson()..removeWhere((_, value) => value == null);
    final response = await _apiClient.raw.post(_base(workspaceId), data: data);
    return FeedLog.fromJson(response.data as Map<String, dynamic>);
  }

  /// Sends every field (a null goat or group clears it), so a goat entry can become a group entry.
  Future<FeedLog> update(String workspaceId, String id, FeedLogInput input) async {
    final response = await _apiClient.raw.patch('${_base(workspaceId)}/$id', data: input.toJson());
    return FeedLog.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> delete(String workspaceId, String id) async {
    await _apiClient.raw.delete('${_base(workspaceId)}/$id');
  }
}

final feedLogsRepositoryProvider = Provider<FeedLogsRepository>((ref) => FeedLogsRepository(ref.watch(apiClientProvider)));

final feedLogsProvider = FutureProvider.family<List<FeedLog>, FeedLogFilter>((ref, filter) {
  final workspaceId = requireWorkspaceId(ref);
  return ref.read(feedLogsRepositoryProvider).list(workspaceId, filter);
});

final feedSummaryProvider = FutureProvider.family<FeedSummary, (FeedLogFilter, bool)>((ref, args) {
  final workspaceId = requireWorkspaceId(ref);
  return ref.read(feedLogsRepositoryProvider).summary(workspaceId, args.$1, byWeek: args.$2);
});

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../accounting/accounting_controller.dart';
import '../accounting/accounting_models.dart';
import '../api/api_client.dart';
import '../auth/auth_controller.dart';

class HouseholdEntry {
  const HouseholdEntry({
    required this.id,
    required this.entryType,
    required this.memo,
    required this.createdAt,
    required this.amount,
    required this.isReversed,
  });

  final String id;
  final String entryType;
  final String? memo;
  final DateTime createdAt;
  /// Positive for income, negative for expense — the household CASH/BANK
  /// line's own signed amount (always the clearest single number to show).
  final String amount;
  final bool isReversed;

  factory HouseholdEntry.fromJson(Map<String, dynamic> json) {
    final lines = (json['lines'] as List).cast<Map<String, dynamic>>();
    final cashLine = lines.firstWhere(
      (l) => (l['account'] as Map<String, dynamic>)['type'] != 'INCOME' && (l['account'] as Map<String, dynamic>)['type'] != 'EXPENSE',
      orElse: () => lines.first,
    );
    return HouseholdEntry(
      id: json['id'] as String,
      entryType: json['entryType'] as String,
      memo: json['memo'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      amount: cashLine['amount'].toString(),
      isReversed: json['reversedBy'] != null,
    );
  }
}

class HouseholdSummary {
  const HouseholdSummary({required this.totalIncome, required this.totalExpense, required this.net, required this.days});
  final String totalIncome;
  final String totalExpense;
  final String net;
  final int days;

  factory HouseholdSummary.fromJson(Map<String, dynamic> json) => HouseholdSummary(
    totalIncome: json['totalIncome'] as String,
    totalExpense: json['totalExpense'] as String,
    net: json['net'] as String,
    days: json['days'] as int,
  );
}

class HouseholdRepository {
  HouseholdRepository(this._apiClient);
  final ApiClient _apiClient;

  String _base(String workspaceId) => '/workspaces/$workspaceId/household';

  Future<List<Account>> listAccounts(String workspaceId) async {
    final response = await _apiClient.raw.get('${_base(workspaceId)}/accounts');
    return (response.data as List).map((json) => Account.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<List<HouseholdEntry>> list(String workspaceId) async {
    final response = await _apiClient.raw.get(_base(workspaceId));
    return (response.data as List).map((json) => HouseholdEntry.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<HouseholdSummary> summary(String workspaceId, {int days = 30}) async {
    final response = await _apiClient.raw.get('${_base(workspaceId)}/summary', queryParameters: {'days': '$days'});
    return HouseholdSummary.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> recordIncome(String workspaceId, {required String toAccountId, required String incomeAccountId, required String amount, String? memo}) async {
    await _apiClient.raw.post('${_base(workspaceId)}/income', data: {'toAccountId': toAccountId, 'incomeAccountId': incomeAccountId, 'amount': amount, 'memo': ?memo});
  }

  Future<void> recordExpense(String workspaceId, {required String fromAccountId, required String expenseAccountId, required String amount, String? memo}) async {
    await _apiClient.raw.post('${_base(workspaceId)}/expense', data: {'fromAccountId': fromAccountId, 'expenseAccountId': expenseAccountId, 'amount': amount, 'memo': ?memo});
  }

  Future<void> reverse(String workspaceId, String entryId) async {
    await _apiClient.raw.post('${_base(workspaceId)}/$entryId/reverse');
  }
}

final householdRepositoryProvider = Provider<HouseholdRepository>((ref) => HouseholdRepository(ref.watch(apiClientProvider)));

final householdAccountsProvider = FutureProvider<List<Account>>((ref) {
  final workspaceId = requireWorkspaceId(ref);
  return ref.read(householdRepositoryProvider).listAccounts(workspaceId);
});

final householdEntriesProvider = FutureProvider<List<HouseholdEntry>>((ref) {
  final workspaceId = requireWorkspaceId(ref);
  return ref.read(householdRepositoryProvider).list(workspaceId);
});

final householdSummaryProvider = FutureProvider<HouseholdSummary>((ref) {
  final workspaceId = requireWorkspaceId(ref);
  return ref.read(householdRepositoryProvider).summary(workspaceId);
});

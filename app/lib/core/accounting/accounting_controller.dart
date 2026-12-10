import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../auth/auth_controller.dart';
import '../workspace/workspace_controller.dart';
import '../workspace/workspace_models.dart';
import 'accounting_models.dart';
import 'money_format.dart';
import 'accounting_repository.dart';

final accountingRepositoryProvider = Provider<AccountingRepository>(
  (ref) => AccountingRepository(ref.watch(apiClientProvider)),
);

/// Throws if no workspace is selected yet — every screen that reads this
/// must only be reachable once one exists (the router already guarantees this).
String _workspaceIdFromState(WorkspaceState state) {
  if (state is WorkspaceSelected) return state.workspace.id;
  throw StateError('No workspace selected');
}

/// For use inside Notifier/Provider bodies (which receive a `Ref`).
String requireWorkspaceId(Ref ref) => _workspaceIdFromState(ref.watch(workspaceControllerProvider));

/// For use inside widget `build(context, ref)` methods (which receive a
/// `WidgetRef` — a distinct type from `Ref` in Riverpod, not a subtype).
String requireWorkspaceIdFromWidget(WidgetRef ref) => _workspaceIdFromState(ref.watch(workspaceControllerProvider));

final accountsControllerProvider = AsyncNotifierProvider<AccountsController, List<Account>>(AccountsController.new);

class AccountsController extends AsyncNotifier<List<Account>> {
  @override
  Future<List<Account>> build() {
    final workspaceId = requireWorkspaceId(ref);
    return ref.read(accountingRepositoryProvider).listAccounts(workspaceId);
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<void> create({required String code, required String name, required String type, String? kind, String? lastFour}) async {
    final workspaceId = requireWorkspaceId(ref);
    await ref.read(accountingRepositoryProvider).createAccount(workspaceId, code: code, name: name, type: type, kind: kind, lastFour: lastFour);
    // bankSummaryProvider watches this list, so it rebuilds by itself (invalidating it from here is a circular dependency).
    await refresh();
  }

  Future<void> setLastFour(String accountId, String? lastFour) async {
    final workspaceId = requireWorkspaceId(ref);
    await ref.read(accountingRepositoryProvider).setAccountLastFour(workspaceId, accountId, lastFour);
    await refresh();
  }
}

final contactsControllerProvider = AsyncNotifierProvider<ContactsController, List<Contact>>(ContactsController.new);

class ContactsController extends AsyncNotifier<List<Contact>> {
  @override
  Future<List<Contact>> build() {
    final workspaceId = requireWorkspaceId(ref);
    return ref.read(accountingRepositoryProvider).listContacts(workspaceId);
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<void> create({required String type, required String name, String? email, String? phone}) async {
    final workspaceId = requireWorkspaceId(ref);
    await ref.read(accountingRepositoryProvider).createContact(workspaceId, type: type, name: name, email: email, phone: phone);
    await refresh();
  }

  Future<void> delete(String contactId) async {
    final workspaceId = requireWorkspaceId(ref);
    await ref.read(accountingRepositoryProvider).deleteContact(workspaceId, contactId);
    await refresh();
  }
}

final contactDeliveriesProvider = FutureProvider.family<List<ContactDelivery>, String>((ref, contactId) {
  final workspaceId = requireWorkspaceId(ref);
  return ref.read(accountingRepositoryProvider).listDeliveries(workspaceId, contactId);
});

final transactionsControllerProvider =
    AsyncNotifierProvider<TransactionsController, List<JournalEntry>>(TransactionsController.new);

class TransactionsController extends AsyncNotifier<List<JournalEntry>> {
  @override
  Future<List<JournalEntry>> build() {
    final workspaceId = requireWorkspaceId(ref);
    return ref.read(accountingRepositoryProvider).listTransactions(workspaceId);
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
    // Account balances and reports change whenever a transaction posts.
    ref.invalidate(accountsControllerProvider);
    ref.invalidate(profitAndLossProvider);
    ref.invalidate(liquidBalanceProvider);
    ref.invalidate(bankSummaryProvider);
  }

  Future<void> recordIncome({
    required String toAccountId,
    required String incomeAccountId,
    required String amount,
    String? memo,
    String? contactId,
    bool issueReceipt = false,
    String? animalId,
    String? landParcelId,
  }) async {
    final workspaceId = requireWorkspaceId(ref);
    await ref
        .read(accountingRepositoryProvider)
        .recordIncome(
          workspaceId,
          toAccountId: toAccountId,
          incomeAccountId: incomeAccountId,
          amount: amount,
          memo: memo,
          contactId: contactId,
          animalId: animalId,
          landParcelId: landParcelId,
          issueReceipt: issueReceipt,
        );
    await refresh();
  }

  Future<void> recordExpense({
    required String fromAccountId,
    required String expenseAccountId,
    required String amount,
    String? memo,
    String? contactId,
    String? animalId,
    String? landParcelId,
  }) async {
    final workspaceId = requireWorkspaceId(ref);
    await ref
        .read(accountingRepositoryProvider)
        .recordExpense(
          workspaceId,
          fromAccountId: fromAccountId,
          expenseAccountId: expenseAccountId,
          amount: amount,
          memo: memo,
          contactId: contactId,
          animalId: animalId,
          landParcelId: landParcelId,
        );
    await refresh();
  }

  Future<void> recordTransfer({
    required String fromAccountId,
    required String toAccountId,
    required String amount,
    String? memo,
  }) async {
    final workspaceId = requireWorkspaceId(ref);
    await ref
        .read(accountingRepositoryProvider)
        .recordTransfer(workspaceId, fromAccountId: fromAccountId, toAccountId: toAccountId, amount: amount, memo: memo);
    await refresh();
  }
}

final budgetsControllerProvider = AsyncNotifierProvider<BudgetsController, List<Budget>>(BudgetsController.new);

class BudgetsController extends AsyncNotifier<List<Budget>> {
  @override
  Future<List<Budget>> build() {
    final workspaceId = requireWorkspaceId(ref);
    return ref.read(accountingRepositoryProvider).listBudgets(workspaceId);
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<void> create({required String accountId, required DateTime periodStart, required DateTime periodEnd, required String amount}) async {
    final workspaceId = requireWorkspaceId(ref);
    await ref.read(accountingRepositoryProvider).createBudget(workspaceId, accountId: accountId, periodStart: periodStart, periodEnd: periodEnd, amount: amount);
    await refresh();
  }
}

final budgetProgressProvider = FutureProvider.family<BudgetProgress, String>((ref, budgetId) {
  final workspaceId = requireWorkspaceId(ref);
  return ref.watch(accountingRepositoryProvider).getBudgetProgress(workspaceId, budgetId);
});

/// Newest recurring runs (auto and manual) for the Recurring tab.
final recurringRunsProvider = FutureProvider<List<RecurringRun>>((ref) {
  final workspaceId = requireWorkspaceId(ref);
  return ref.read(accountingRepositoryProvider).listRecurringRuns(workspaceId);
});

/// The app-start check (D076): once per session and workspace, posts the
/// recurring income/expense that is due; the server's daily worker does the
/// same every night. Never fails the app: an error just means the next check
/// (or the worker) posts it.
final recurringAutoRunProvider = FutureProvider<int>((ref) async {
  final workspaceId = requireWorkspaceId(ref);
  try {
    final posted = await ref.read(accountingRepositoryProvider).runDueRecurring(workspaceId);
    if (posted > 0 && ref.mounted) {
      ref.invalidate(recurringTemplatesControllerProvider);
      ref.invalidate(recurringRunsProvider);
      ref.invalidate(transactionsControllerProvider);
      ref.invalidate(accountsControllerProvider);
      ref.invalidate(profitAndLossProvider);
      ref.invalidate(liquidBalanceProvider);
      ref.invalidate(bankSummaryProvider);
    }
    return posted;
  } catch (_) {
    return 0;
  }
});

final recurringTemplatesControllerProvider =
    AsyncNotifierProvider<RecurringTemplatesController, List<RecurringTemplate>>(RecurringTemplatesController.new);

class RecurringTemplatesController extends AsyncNotifier<List<RecurringTemplate>> {
  @override
  Future<List<RecurringTemplate>> build() {
    final workspaceId = requireWorkspaceId(ref);
    return ref.read(accountingRepositoryProvider).listRecurringTemplates(workspaceId);
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<void> create({
    required String name,
    required String entryType,
    required String fromAccountId,
    required String toAccountId,
    required String amount,
    required String frequency,
    required DateTime nextRunDate,
    String? contactId,
    String? memo,
  }) async {
    final workspaceId = requireWorkspaceId(ref);
    await ref
        .read(accountingRepositoryProvider)
        .createRecurringTemplate(
          workspaceId,
          name: name,
          entryType: entryType,
          fromAccountId: fromAccountId,
          toAccountId: toAccountId,
          amount: amount,
          frequency: frequency,
          nextRunDate: nextRunDate,
          contactId: contactId,
          memo: memo,
        );
    await refresh();
  }

  Future<void> setActive(String templateId, bool isActive) async {
    final workspaceId = requireWorkspaceId(ref);
    await ref.read(accountingRepositoryProvider).setRecurringTemplateActive(workspaceId, templateId, isActive);
    await refresh();
  }

  /// Returns the posted entry so the caller can show its amount/receipt.
  Future<JournalEntry> runNow(String templateId) async {
    final workspaceId = requireWorkspaceId(ref);
    final entry = await ref.read(accountingRepositoryProvider).runRecurringTemplateNow(workspaceId, templateId);
    await refresh();
    ref.invalidate(recurringRunsProvider);
    ref.invalidate(transactionsControllerProvider);
    ref.invalidate(accountsControllerProvider);
    ref.invalidate(profitAndLossProvider);
    ref.invalidate(liquidBalanceProvider);
    ref.invalidate(bankSummaryProvider);
    return entry;
  }
}

final profitAndLossProvider = FutureProvider<ProfitAndLossReport>((ref) {
  final workspaceId = requireWorkspaceId(ref);
  // Re-fetch whenever a transaction is recorded (see TransactionsController.refresh).
  return ref.watch(accountingRepositoryProvider).getProfitAndLoss(workspaceId);
});

final liquidBalanceProvider = FutureProvider<String>((ref) {
  final workspaceId = requireWorkspaceId(ref);
  return ref.watch(accountingRepositoryProvider).getLiquidBalance(workspaceId);
});

/// One bank account on Home: the account and its balance in its natural direction.
class BankLine {
  const BankLine({required this.account, required this.balance});
  final Account account;
  final String balance;
}

/// Home's Bank Management card: every active bank account of the farm book
/// (the Household book is separate) with its real ledger balance, and the
/// exact sum of those balances.
class BankSummary {
  const BankSummary({required this.lines, required this.total});
  final List<BankLine> lines;
  final String total;
}

final bankSummaryProvider = FutureProvider<BankSummary>((ref) async {
  final workspaceId = requireWorkspaceId(ref);
  final repository = ref.read(accountingRepositoryProvider);
  final accounts = await ref.watch(accountsControllerProvider.future);
  final banks = accounts.where((a) => a.kind == 'BANK' && a.isActive && !a.isHousehold).toList();
  final balances = await Future.wait([for (final bank in banks) repository.getAccountBalance(workspaceId, bank.id)]);
  final lines = [for (var i = 0; i < banks.length; i++) BankLine(account: banks[i], balance: naturalBalance(balances[i], banks[i].type))];
  return BankSummary(lines: lines, total: sumDecimals(lines.map((l) => l.balance)));
});

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/accounting/accounting_controller.dart';
import '../../../core/accounting/accounting_models.dart';
import '../../../core/accounting/money_format.dart';
import '../../../core/api/api_error.dart';
import '../../../core/l10n/domain_labels.dart';
import 'widgets/account_statement_sheet.dart';
import 'widgets/budgets_tab.dart';
import 'widgets/create_account_dialog.dart';
import 'widgets/record_transaction_dialog.dart';
import 'widgets/recurring_templates_tab.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/widgets/error_retry_view.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(accountsControllerProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        // Transparent so the shell's leather texture shows behind the tabs.
        backgroundColor: Colors.transparent,
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.acTitle, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  const _RecordMenu(),
                  OutlinedButton.icon(
                    onPressed: () => showDialog<void>(context: context, builder: (_) => const CreateAccountDialog()),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(context.l10n.acAddAccount),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TabBar(
                isScrollable: true,
                tabs: [Tab(text: context.l10n.acTabAccounts), Tab(text: context.l10n.acTabBudgets), Tab(text: context.l10n.acTabRecurring)],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: TabBarView(
                  children: [
                    accountsAsync.when(
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, context.l10n.acLoadFailed), onRetry: () => ref.invalidate(accountsControllerProvider), busy: accountsAsync.isLoading),
                      data: (accounts) => _AccountsList(accounts: accounts),
                    ),
                    const BudgetsTab(),
                    const RecurringTemplatesTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Record transaction" lives in the header (not a floating button) so it can
/// never cover an account row or its balance.
class _RecordMenu extends StatelessWidget {
  const _RecordMenu();

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: context.l10n.acRecordTx,
      onSelected: (value) {
        switch (value) {
          case 'income':
            showDialog<void>(context: context, builder: (_) => const RecordTransactionDialog(kind: TransactionKind.income));
          case 'expense':
            showDialog<void>(context: context, builder: (_) => const RecordTransactionDialog(kind: TransactionKind.expense));
          case 'transfer':
            showDialog<void>(context: context, builder: (_) => const RecordTransactionDialog(kind: TransactionKind.transfer));
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(value: 'income', child: Text(context.l10n.acRecordIncome)),
        PopupMenuItem(value: 'expense', child: Text(context.l10n.acRecordExpense)),
        PopupMenuItem(value: 'transfer', child: Text(context.l10n.acTransfer)),
      ],
      child: IgnorePointer(
        child: FilledButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.add_rounded),
          label: Text(context.l10n.acRecordTx),
        ),
      ),
    );
  }
}

class _AccountsList extends StatelessWidget {
  const _AccountsList({required this.accounts});
  final List<Account> accounts;

  @override
  Widget build(BuildContext context) {
    if (accounts.isEmpty) {
      return Center(child: Text(context.l10n.acNoAccounts));
    }

    final byType = <String, List<Account>>{};
    for (final account in accounts) {
      byType.putIfAbsent(account.type, () => []).add(account);
    }

    // Bottom space so the floating "+" never covers the last account.
    return ListView(
      padding: const EdgeInsets.only(bottom: 96),
      children: byType.entries.map((entry) {
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Text(enumLabel(context.l10n, entry.key), style: Theme.of(context).textTheme.labelLarge),
              ),
              ...entry.value.map(
                (account) => _AccountTile(account: account),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _AccountTile extends ConsumerWidget {
  const _AccountTile({required this.account});
  final Account account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    return FutureBuilder<String>(
      future: ref.read(accountingRepositoryProvider).getAccountBalance(workspaceId, account.id),
      builder: (context, snapshot) {
        return ListTile(
          leading: Icon(_iconFor(account.kind)),
          title: Text('${account.code} · ${accountNameLabel(context.l10n, account.name)}'),
          subtitle: account.isSystemAccount ? Text(context.l10n.acSystemAccount) : null,
          trailing: snapshot.connectionState == ConnectionState.waiting
              ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(
                  snapshot.data != null ? formatCurrency(naturalBalance(snapshot.data!, account.type)) : '—',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
          onTap: () => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            builder: (_) => AccountStatementSheet(account: account),
          ),
        );
      },
    );
  }

  IconData _iconFor(String kind) {
    switch (kind) {
      case 'CASH':
        return Icons.payments_rounded;
      case 'BANK':
        return Icons.account_balance_rounded;
      case 'RECEIVABLE':
        return Icons.call_received_rounded;
      case 'PAYABLE':
        return Icons.call_made_rounded;
      default:
        return Icons.folder_rounded;
    }
  }
}

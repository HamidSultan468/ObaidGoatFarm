import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/accounting/accounting_controller.dart';
import '../../../core/accounting/money_format.dart';
import '../../../core/api/api_error.dart';
import '../../../core/household/household.dart';
import '../../../core/l10n/date_l10n.dart';
import '../../../core/l10n/domain_labels.dart';
import '../../../core/theme/app_brand_colors.dart';
import '../../../core/widgets/form_dialog.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/widgets/error_retry_view.dart';

/// Household Accounts — the family's own money, kept separate from the farm
/// business books but posted through the same real double-entry ledger
/// (backend: Account.isHousehold / JournalEntry.isHousehold). OWNER/ADMIN
/// only, matching the backend's role gate.
class HouseholdScreen extends ConsumerWidget {
  const HouseholdScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(householdSummaryProvider);
    final entriesAsync = ref.watch(householdEntriesProvider);
    final brand = AppBrandColors.of(context);

    final actionButtons = [
      OutlinedButton.icon(
        onPressed: () => showDialog<void>(context: context, builder: (_) => const _HouseholdEntryDialog(isIncome: false)),
        icon: const Icon(Icons.remove_rounded),
        label: Text(context.l10n.hhExpense),
      ),
      const SizedBox(width: 10),
      FilledButton.icon(
        onPressed: () => showDialog<void>(context: context, builder: (_) => const _HouseholdEntryDialog(isIncome: true)),
        icon: const Icon(Icons.add_rounded),
        label: Text(context.l10n.hhIncome),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final title = Text(context.l10n.hhTitle, style: Theme.of(context).textTheme.headlineSmall);
              if (constraints.maxWidth < 560) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [title, const SizedBox(height: 12), Row(children: actionButtons)],
                );
              }
              return Row(children: [Expanded(child: title), ...actionButtons]);
            },
          ),
          const SizedBox(height: 4),
          Text(context.l10n.hhSubtitle, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 20),
          summaryAsync.when(
            loading: () => const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Center(child: CircularProgressIndicator())),
            error: (error, _) => Text(apiErrorMessage(error, context.l10n.hhSummaryFailed), style: TextStyle(color: Theme.of(context).colorScheme.error)),
            data: (summary) => Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(child: _SummaryFigure(label: context.l10n.hhIncomeDays(summary.days), value: formatCurrency(summary.totalIncome), color: brand.income)),
                    Expanded(child: _SummaryFigure(label: context.l10n.hhExpensesDays(summary.days), value: formatCurrency(summary.totalExpense), color: brand.expense)),
                    Expanded(child: _SummaryFigure(label: context.l10n.commonNet, value: formatCurrency(summary.net), color: brand.profit, emphasize: true)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(context.l10n.hhRecent, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Expanded(
            child: entriesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, context.l10n.hhEntriesFailed), onRetry: () => ref.invalidate(householdEntriesProvider), busy: entriesAsync.isLoading),
              data: (entries) {
                if (entries.isEmpty) {
                  return Center(child: Text(context.l10n.hhEmpty));
                }
                return ListView.separated(
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) => _HouseholdEntryRow(entry: entries[index], brand: brand),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryFigure extends StatelessWidget {
  const _SummaryFigure({required this.label, required this.value, required this.color, this.emphasize = false});
  final String label;
  final String value;
  final Color color;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(fontSize: emphasize ? 24 : 19, fontWeight: FontWeight.w800, color: color),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _HouseholdEntryRow extends ConsumerWidget {
  const _HouseholdEntryRow({required this.entry, required this.brand});
  final HouseholdEntry entry;
  final AppBrandColors brand;

  bool get _isIncome => !entry.amount.startsWith('-');

  Future<void> _reverse(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.hhReverseTitle),
        content: Text(l10n.hhReverseBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(l10n.hhReverse)),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(householdRepositoryProvider).reverse(workspaceId, entry.id);
      ref.invalidate(householdEntriesProvider);
      ref.invalidate(householdSummaryProvider);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.hhReverseFailed))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = _isIncome ? brand.income : brand.expense;
    final amountValue = formatMoney(entry.amount.replaceFirst('-', ''));
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.15),
        child: Icon(_isIncome ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded, color: color),
      ),
      title: Text(entry.memo?.isNotEmpty == true ? memoLabel(context.l10n, entry.memo!) : (_isIncome ? context.l10n.hhIncome : context.l10n.hhExpense)),
      subtitle: Text('${formatDateL10n(context.l10n.localeName, entry.createdAt)} ${timeLabelL10n(context.l10n, entry.createdAt.hour, entry.createdAt.minute)}${entry.isReversed ? ' · ${context.l10n.hhReversed}' : ''}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${_isIncome ? '+' : '-'}$kCurrencySymbol $amountValue', style: TextStyle(color: color, fontWeight: FontWeight.w700)),
          if (!entry.isReversed) IconButton(tooltip: context.l10n.hhReverse, icon: const Icon(Icons.undo_rounded), onPressed: () => _reverse(context, ref)),
        ],
      ),
    );
  }
}

class _HouseholdEntryDialog extends ConsumerStatefulWidget {
  const _HouseholdEntryDialog({required this.isIncome});
  final bool isIncome;

  @override
  ConsumerState<_HouseholdEntryDialog> createState() => _HouseholdEntryDialogState();
}

class _HouseholdEntryDialogState extends ConsumerState<_HouseholdEntryDialog> {
  final _amount = TextEditingController();
  final _memo = TextEditingController();
  String? _cashAccountId;
  String? _categoryAccountId;

  @override
  void dispose() {
    _amount.dispose();
    _memo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    final accountsAsync = ref.watch(householdAccountsProvider);

    return FormDialog(
      title: widget.isIncome ? context.l10n.hhRecordIncome : context.l10n.hhRecordExpense,
      validate: () {
        if (_cashAccountId == null) return context.l10n.hhPickCash;
        if (_categoryAccountId == null) return widget.isIncome ? context.l10n.hhPickIncomeCat : context.l10n.hhPickExpenseCat;
        if (_amount.text.trim().isEmpty) return context.l10n.hhEnterAmount;
        return null;
      },
      onSubmit: () async {
        final repo = ref.read(householdRepositoryProvider);
        if (widget.isIncome) {
          await repo.recordIncome(workspaceId, toAccountId: _cashAccountId!, incomeAccountId: _categoryAccountId!, amount: _amount.text.trim(), memo: _memo.text.trim().isEmpty ? null : _memo.text.trim());
        } else {
          await repo.recordExpense(workspaceId, fromAccountId: _cashAccountId!, expenseAccountId: _categoryAccountId!, amount: _amount.text.trim(), memo: _memo.text.trim().isEmpty ? null : _memo.text.trim());
        }
        ref.invalidate(householdEntriesProvider);
        ref.invalidate(householdSummaryProvider);
      },
      children: [
        accountsAsync.when(
          loading: () => const SizedBox(height: 56, child: Center(child: CircularProgressIndicator())),
          error: (_, _) => Text(context.l10n.hhAccountsFailed),
          data: (accounts) {
            final cashAccounts = accounts.where((a) => a.kind == 'CASH' || a.kind == 'BANK').toList();
            final categoryAccounts = accounts.where((a) => a.type == (widget.isIncome ? 'INCOME' : 'EXPENSE')).toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _cashAccountId,
                  decoration: InputDecoration(labelText: context.l10n.hhCashBank),
                  items: [for (final a in cashAccounts) DropdownMenuItem(value: a.id, child: Text(accountNameLabel(context.l10n, a.name)))],
                  onChanged: (value) => setState(() => _cashAccountId = value),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _categoryAccountId,
                  decoration: InputDecoration(labelText: widget.isIncome ? context.l10n.hhIncomeCat : context.l10n.hhExpenseCat),
                  items: [for (final a in categoryAccounts) DropdownMenuItem(value: a.id, child: Text(accountNameLabel(context.l10n, a.name)))],
                  onChanged: (value) => setState(() => _categoryAccountId = value),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        TextField(controller: _amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: context.l10n.commonAmount)),
        TextField(controller: _memo, decoration: InputDecoration(labelText: context.l10n.acMemoOptional)),
      ],
    );
  }
}

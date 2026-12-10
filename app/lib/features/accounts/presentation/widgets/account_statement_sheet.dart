import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/accounting/accounting_controller.dart';
import '../../../../core/accounting/accounting_models.dart';
import '../../../../core/accounting/money_format.dart';
import '../../../../core/api/api_error.dart';
import '../../../../core/l10n/date_l10n.dart';
import '../../../../core/l10n/domain_labels.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/widgets/chawli_page.dart';
import '../../../../core/workspace/workspace_controller.dart';
import '../../../../core/workspace/workspace_models.dart';

/// Shows every posted line on this account, with a bank-reconciliation
/// checklist: tick a line off once it's matched against the real bank
/// statement (`JournalLine.reconciledAt` — previously tracked in the
/// schema/backups but nothing ever set it).
class AccountStatementSheet extends ConsumerStatefulWidget {
  const AccountStatementSheet({super.key, required this.account});
  final Account account;

  @override
  ConsumerState<AccountStatementSheet> createState() => _AccountStatementSheetState();
}

class _AccountStatementSheetState extends ConsumerState<AccountStatementSheet> {
  late Future<List<AccountStatementRow>> _future;
  List<AccountStatementRow> _rows = const [];
  final _pending = <String>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    _future = ref.read(accountingRepositoryProvider).getAccountStatement(workspaceId, widget.account.id)
      ..then((rows) {
        if (mounted) setState(() => _rows = rows);
      });
  }

  Future<void> _toggle(AccountStatementRow row) async {
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    final target = !row.isReconciled;
    setState(() {
      _pending.add(row.id);
      _rows = [
        for (final r in _rows)
          if (r.id == row.id) AccountStatementRow(id: r.id, journalEntryId: r.journalEntryId, postedAt: r.postedAt, memo: r.memo, amount: r.amount, runningBalance: r.runningBalance, reconciledAt: target ? DateTime.now() : null) else r,
      ];
    });
    try {
      await ref.read(accountingRepositoryProvider).setLineReconciled(workspaceId, widget.account.id, row.id, target);
    } catch (error) {
      // Roll back on failure — never leave the UI claiming a state the server rejected.
      if (mounted) {
        setState(() {
          _rows = [for (final r in _rows) if (r.id == row.id) row else r];
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiErrorMessage(error, context.l10n.acReconFailed))));
      }
    } finally {
      if (mounted) setState(() => _pending.remove(row.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      expand: false,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${widget.account.code} · ${accountNameLabel(context.l10n, widget.account.name)}', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(context.l10n.acStatement, style: Theme.of(context).textTheme.bodyMedium),
              if (widget.account.kind == 'BANK') _LastFourRow(account: widget.account),
              const SizedBox(height: 16),
              Expanded(
                child: FutureBuilder<List<AccountStatementRow>>(
                  future: _future,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting && _rows.isEmpty) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError && _rows.isEmpty) {
                      return Center(child: Text(apiErrorMessage(snapshot.error!, context.l10n.acStatementFailed)));
                    }
                    if (_rows.isEmpty) {
                      return ChawliEmptyState(icon: Icons.receipt_long_rounded, message: context.l10n.acNoActivity);
                    }
                    final reconciledCount = _rows.where((r) => r.isReconciled).length;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            context.l10n.acReconciledOf(reconciledCount, _rows.length),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        Expanded(
                          child: ListView.separated(
                            controller: scrollController,
                            itemCount: _rows.length,
                            separatorBuilder: (_, _) => const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final row = _rows[index];
                              return ListTile(
                                leading: _pending.contains(row.id)
                                    ? const SizedBox(width: 24, height: 24, child: Padding(padding: EdgeInsets.all(2), child: CircularProgressIndicator(strokeWidth: 2)))
                                    : Checkbox(value: row.isReconciled, onChanged: (_) => _toggle(row)),
                                title: Text(row.memo == null ? '—' : memoLabel(context.l10n, row.memo!)),
                                subtitle: Text(formatDateL10n(context.l10n.localeName, row.postedAt)),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(formatCurrency(naturalBalance(row.amount, widget.account.type))),
                                    Text(
                                      context.l10n.acBalance(formatCurrency(naturalBalance(row.runningBalance, widget.account.type))),
                                      style: Theme.of(context).textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A bank account's last 4 digits (shown on Home as "•••• 1234"): the owner
/// or an admin can set or clear them; nobody else sees an edit button.
class _LastFourRow extends ConsumerStatefulWidget {
  const _LastFourRow({required this.account});
  final Account account;

  @override
  ConsumerState<_LastFourRow> createState() => _LastFourRowState();
}

class _LastFourRowState extends ConsumerState<_LastFourRow> {
  late String? _value = widget.account.lastFour;

  Future<void> _edit() async {
    final l10n = context.l10n;
    final controller = TextEditingController(text: _value ?? '');
    final messenger = ScaffoldMessenger.of(context);
    final result = await showDialog<({String? digits})>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.acLastFourTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          maxLength: 4,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(hintText: l10n.acLastFourHint, counterText: ''),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(l10n.commonCancel)),
          if (_value != null) TextButton(onPressed: () => Navigator.of(dialogContext).pop((digits: null)), child: Text(l10n.acLastFourClear)),
          FilledButton(
            onPressed: () {
              final digits = controller.text.trim();
              if (!RegExp(r'^\d{4}$').hasMatch(digits)) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(SnackBar(content: Text(l10n.acLastFourInvalid)));
                return;
              }
              Navigator.of(dialogContext).pop((digits: digits));
            },
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result == null || !mounted) return;
    try {
      await ref.read(accountsControllerProvider.notifier).setLastFour(widget.account.id, result.digits);
      if (mounted) setState(() => _value = result.digits);
      messenger.showSnackBar(SnackBar(content: Text(l10n.acLastFourSaved)));
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.acCreateFailed))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final workspace = ref.watch(workspaceControllerProvider);
    final canManage = workspace is WorkspaceSelected && workspace.workspace.canManage;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Text('${l10n.acLastFourTitle}: ', style: Theme.of(context).textTheme.bodyMedium),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(_value == null ? l10n.acLastFourNone : '•••• $_value', style: Theme.of(context).textTheme.titleSmall),
          ),
          if (canManage) IconButton(tooltip: l10n.acLastFourTitle, icon: const Icon(Icons.edit_rounded, size: 18), onPressed: _edit),
        ],
      ),
    );
  }
}

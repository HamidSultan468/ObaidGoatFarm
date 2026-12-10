import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/accounting/accounting_controller.dart';
import '../../../../core/accounting/accounting_models.dart';
import '../../../../core/accounting/money_format.dart';
import '../../../../core/api/api_error.dart';
import '../../../../core/l10n/date_l10n.dart';
import '../../../../core/l10n/domain_labels.dart';
import '../../../../core/widgets/date_field.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/chawli_page.dart';

const _frequencies = ['DAILY', 'WEEKLY', 'MONTHLY', 'YEARLY'];
const _entryTypes = ['INCOME', 'EXPENSE', 'TRANSFER'];

class RecurringTemplatesTab extends ConsumerWidget {
  const RecurringTemplatesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final templatesAsync = ref.watch(recurringTemplatesControllerProvider);
    final accountsAsync = ref.watch(accountsControllerProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: OutlinedButton.icon(
            onPressed: () => showDialog<void>(context: context, builder: (_) => const _AddTemplateDialog()),
            icon: const Icon(Icons.add_rounded),
            label: Text(context.l10n.acAddTemplate),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: templatesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, context.l10n.acTemplatesFailed), onRetry: () => ref.invalidate(recurringTemplatesControllerProvider), busy: templatesAsync.isLoading),
            data: (templates) {
              if (templates.isEmpty) {
                return ChawliEmptyState(icon: Icons.repeat_rounded, message: context.l10n.acNoTemplates);
              }
              final accountNames = {for (final a in accountsAsync.value ?? const <Account>[]) a.id: '${a.code} · ${accountNameLabel(context.l10n, a.name)}'};
              return ListView(
                padding: const EdgeInsets.only(bottom: 96),
                children: [
                  Text(context.l10n.rcAutoNote, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 8),
                  for (final template in templates) ...[
                    _TemplateCard(template: template, accountNames: accountNames),
                    const SizedBox(height: 8),
                  ],
                  const SizedBox(height: 8),
                  const _RecentRuns(),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TemplateCard extends ConsumerStatefulWidget {
  const _TemplateCard({required this.template, required this.accountNames});
  final RecurringTemplate template;
  final Map<String, String> accountNames;

  @override
  ConsumerState<_TemplateCard> createState() => _TemplateCardState();
}

class _TemplateCardState extends ConsumerState<_TemplateCard> {
  bool _busy = false;

  Future<void> _run() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final entry = await ref.read(recurringTemplatesControllerProvider.notifier).runNow(widget.template.id);
      messenger.showSnackBar(SnackBar(content: Text(l10n.acPostedAmount(formatCurrency(entry.displayAmount)))));
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.acRunFailed))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleActive(bool value) async {
    setState(() => _busy = true);
    try {
      await ref.read(recurringTemplatesControllerProvider.notifier).setActive(widget.template.id, value);
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiErrorMessage(error, context.l10n.acUpdateTemplateFailed))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.template;
    final from = widget.accountNames[t.fromAccountId] ?? t.fromAccountId;
    final to = widget.accountNames[t.toAccountId] ?? t.toAccountId;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(t.name, style: Theme.of(context).textTheme.titleMedium)),
                      Text(formatCurrency(t.amount), style: Theme.of(context).textTheme.titleMedium),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text('$from → $to', style: Theme.of(context).textTheme.bodySmall, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.acFreqNext(enumLabel(context.l10n, t.frequency), formatDateL10n(context.l10n.localeName, t.nextRunDate)),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              children: [
                Switch(value: t.isActive, onChanged: _busy ? null : _toggleActive),
                TextButton(
                  onPressed: (_busy || !t.isActive) ? null : _run,
                  child: _busy ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2)) : Text(context.l10n.acRunNow),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AddTemplateDialog extends ConsumerStatefulWidget {
  const _AddTemplateDialog();

  @override
  ConsumerState<_AddTemplateDialog> createState() => _AddTemplateDialogState();
}

class _AddTemplateDialogState extends ConsumerState<_AddTemplateDialog> {
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  String _entryType = 'EXPENSE';
  String _frequency = 'MONTHLY';
  String? _fromAccountId;
  String? _toAccountId;
  DateTime? _nextRunDate;
  String? _error;
  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    final amount = _amountController.text.trim();
    if (name.isEmpty || amount.isEmpty || _fromAccountId == null || _toAccountId == null || _nextRunDate == null) {
      setState(() => _error = context.l10n.acAllRequired);
      return;
    }
    if (_fromAccountId == _toAccountId) {
      setState(() => _error = context.l10n.acTwoDifferent);
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref
          .read(recurringTemplatesControllerProvider.notifier)
          .create(
            name: name,
            entryType: _entryType,
            fromAccountId: _fromAccountId!,
            toAccountId: _toAccountId!,
            amount: amount,
            frequency: _frequency,
            nextRunDate: _nextRunDate!,
          );
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      setState(() {
        _submitting = false;
        _error = apiErrorMessage(error, context.l10n.acTemplateCreateFailed);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(accountsControllerProvider);

    return AlertDialog(
      title: Text(context.l10n.acAddTemplateTitle),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_error != null) ...[
                Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                const SizedBox(height: 8),
              ],
              TextField(controller: _nameController, decoration: InputDecoration(labelText: context.l10n.acTemplateName, hintText: context.l10n.acTemplateNameHint)),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _entryType,
                decoration: InputDecoration(labelText: context.l10n.acTypeField),
                items: [for (final v in _entryTypes) DropdownMenuItem(value: v, child: Text(enumLabel(context.l10n, v)))],
                onChanged: (value) => setState(() => _entryType = value ?? _entryType),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: context.l10n.commonAmount),
              ),
              const SizedBox(height: 12),
              accountsAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (_, _) => Text(context.l10n.acLoadFailed),
                data: (accounts) {
                  final active = accounts.where((a) => a.isActive).toList();
                  return Column(
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: _fromAccountId,
                        isExpanded: true,
                        decoration: InputDecoration(labelText: context.l10n.acFromAccount),
                        items: [for (final a in active) DropdownMenuItem(value: a.id, child: Text('${a.code} · ${accountNameLabel(context.l10n, a.name)}', overflow: TextOverflow.ellipsis))],
                        onChanged: (value) => setState(() => _fromAccountId = value),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _toAccountId,
                        isExpanded: true,
                        decoration: InputDecoration(labelText: context.l10n.acToAccount),
                        items: [for (final a in active) DropdownMenuItem(value: a.id, child: Text('${a.code} · ${accountNameLabel(context.l10n, a.name)}', overflow: TextOverflow.ellipsis))],
                        onChanged: (value) => setState(() => _toAccountId = value),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _frequency,
                decoration: InputDecoration(labelText: context.l10n.acFrequency),
                items: [for (final f in _frequencies) DropdownMenuItem(value: f, child: Text(enumLabel(context.l10n, f)))],
                onChanged: (value) => setState(() => _frequency = value ?? _frequency),
              ),
              const SizedBox(height: 12),
              DateField(label: context.l10n.acNextRunDate, value: _nextRunDate, onChanged: (d) => setState(() => _nextRunDate = d)),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.l10n.commonCancel)),
        FilledButton(
          onPressed: _submitting ? null : _submit,
          child: _submitting ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2)) : Text(context.l10n.commonAdd),
        ),
      ],
    );
  }
}

/// The newest postings of the templates, each marked Auto (posted on its own
/// on the due date) or Manual (Run now) — D076.
class _RecentRuns extends ConsumerWidget {
  const _RecentRuns();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final runsAsync = ref.watch(recurringRunsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChawliSectionTitle(l10n.rcRecentRuns),
        const SizedBox(height: 8),
        runsAsync.when(
          loading: () => const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
          error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, l10n.acTemplatesFailed), onRetry: () => ref.invalidate(recurringRunsProvider), busy: runsAsync.isLoading),
          data: (runs) => runs.isEmpty
              ? Text(l10n.rcNoRuns, style: Theme.of(context).textTheme.bodySmall)
              : ChawliListPanel(
                  child: Column(
                    children: [
                      for (var i = 0; i < runs.length; i++) ...[
                        if (i > 0) const Divider(height: 1),
                        ListTile(
                          leading: Icon(runs[i].isAuto ? Icons.autorenew_rounded : Icons.touch_app_rounded),
                          title: Text(l10n.rcRunRow(runs[i].templateName, formatDateL10n(l10n.localeName, runs[i].dueDate))),
                          subtitle: Text(formatCurrency(runs[i].amount)),
                          trailing: Chip(label: Text(runs[i].isAuto ? l10n.rcAuto : l10n.rcManual)),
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

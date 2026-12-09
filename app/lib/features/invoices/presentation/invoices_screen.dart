import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/accounting/accounting_controller.dart';
import '../../../core/accounting/accounting_models.dart';
import '../../../core/accounting/money_format.dart';
import '../../../core/l10n/date_l10n.dart';
import '../../../core/l10n/domain_labels.dart';
import '../../../core/api/api_error.dart';
import '../../../core/invoices/invoices.dart';
import '../../../core/widgets/date_field.dart';
import '../../../core/widgets/form_dialog.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/widgets/error_retry_view.dart';
import '../../../core/theme/chawli_theme.dart';

const _statusColors = {
  'DRAFT': ChawliColors.muted,
  'ISSUED': ChawliColors.goldHi,
  'PAID': ChawliColors.ok,
};

class InvoicesScreen extends ConsumerStatefulWidget {
  const InvoicesScreen({super.key});

  @override
  ConsumerState<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends ConsumerState<InvoicesScreen> {
  String? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final invoicesAsync = ref.watch(invoicesProvider(_statusFilter));

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final title = Text(context.l10n.inTitle, style: Theme.of(context).textTheme.headlineSmall);
              final button = FilledButton.icon(
                onPressed: () => showDialog<void>(context: context, builder: (_) => const _CreateInvoiceDialog()),
                icon: const Icon(Icons.add_rounded),
                label: Text(context.l10n.inNew),
              );
              if (constraints.maxWidth < 560) {
                return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [title, const SizedBox(height: 12), button]);
              }
              return Row(children: [Expanded(child: title), button]);
            },
          ),
          const SizedBox(height: 4),
          Text(context.l10n.inSubtitle, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(label: Text(context.l10n.commonAll), selected: _statusFilter == null, onSelected: (_) => setState(() => _statusFilter = null)),
              for (final status in ['DRAFT', 'ISSUED', 'PAID'])
                ChoiceChip(label: Text(enumLabel(context.l10n, status)), selected: _statusFilter == status, onSelected: (_) => setState(() => _statusFilter = status)),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: invoicesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, context.l10n.inLoadFailed), onRetry: () => ref.invalidate(invoicesProvider(_statusFilter)), busy: invoicesAsync.isLoading),
              data: (invoices) {
                if (invoices.isEmpty) return Center(child: Text(context.l10n.inEmpty));
                return ListView.separated(
                  itemCount: invoices.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) => _InvoiceRow(invoice: invoices[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _InvoiceRow extends ConsumerWidget {
  const _InvoiceRow({required this.invoice});
  final Invoice invoice;

  Future<void> _download(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final bytes = await ref.read(invoicesRepositoryProvider).downloadPdf(workspaceId, invoice.id);
      await FilePicker.saveFile(fileName: '${invoice.invoiceNumber}.pdf', bytes: bytes, mimeType: 'application/pdf');
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.inPdfFailed))));
    }
  }

  Future<void> _issue(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final accounts = await ref.read(accountsControllerProvider.future);
    final incomeAccounts = accounts.where((a) => a.type == 'INCOME').toList();
    if (!context.mounted) return;
    final accountId = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(l10n.inPickIncome),
        children: [
          for (final a in incomeAccounts) SimpleDialogOption(onPressed: () => Navigator.of(dialogContext).pop(a.id), child: Text(accountNameLabel(l10n, a.name))),
        ],
      ),
    );
    if (accountId == null || !context.mounted) return;
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(invoicesRepositoryProvider).issue(workspaceId, invoice.id, accountId);
      ref.invalidate(invoicesProvider);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.inIssueFailed))));
    }
  }

  Future<void> _markPaid(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final accounts = await ref.read(accountsControllerProvider.future);
    final cashAccounts = accounts.where((a) => a.kind == 'CASH' || a.kind == 'BANK').toList();
    if (!context.mounted) return;
    final accountId = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(l10n.inPickCash),
        children: [
          for (final a in cashAccounts) SimpleDialogOption(onPressed: () => Navigator.of(dialogContext).pop(a.id), child: Text(accountNameLabel(l10n, a.name))),
        ],
      ),
    );
    if (accountId == null || !context.mounted) return;
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(invoicesRepositoryProvider).markPaid(workspaceId, invoice.id, accountId);
      ref.invalidate(invoicesProvider);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.inPaidFailed))));
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(invoicesRepositoryProvider).delete(workspaceId, invoice.id);
      ref.invalidate(invoicesProvider);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.inDeleteFailed))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = _statusColors[invoice.status] ?? Theme.of(context).colorScheme.primary;
    return ListTile(
      leading: CircleAvatar(backgroundColor: color.withValues(alpha: 0.15), child: Icon(Icons.receipt_long_rounded, color: color)),
      title: Text(context.l10n.inRowTitle(invoice.invoiceNumber, formatCurrency(invoice.total))),
      subtitle: Text('${invoice.contactName ?? context.l10n.inNoCustomer} · ${formatDateL10n(context.l10n.localeName, invoice.issueDate)}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), border: Border.all(color: color.withValues(alpha: 0.55)), borderRadius: BorderRadius.circular(20)),
            child: Text(enumLabel(context.l10n, invoice.status), style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12)),
          ),
          IconButton(tooltip: context.l10n.inDownloadPdf, icon: const Icon(Icons.picture_as_pdf_outlined), onPressed: () => _download(context, ref)),
          if (invoice.status == 'DRAFT') ...[
            IconButton(tooltip: context.l10n.inIssue, icon: const Icon(Icons.send_rounded), onPressed: () => _issue(context, ref)),
            IconButton(tooltip: context.l10n.inDeleteDraft, icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _delete(context, ref)),
          ],
          if (invoice.status == 'ISSUED') IconButton(tooltip: context.l10n.inMarkPaid, icon: const Icon(Icons.check_circle_outline_rounded), onPressed: () => _markPaid(context, ref)),
        ],
      ),
    );
  }
}

class _CreateInvoiceDialog extends ConsumerStatefulWidget {
  const _CreateInvoiceDialog();

  @override
  ConsumerState<_CreateInvoiceDialog> createState() => _CreateInvoiceDialogState();
}

class _ItemRowInput {
  final description = TextEditingController();
  final quantity = TextEditingController(text: '1');
  final unitPrice = TextEditingController();
}

class _CreateInvoiceDialogState extends ConsumerState<_CreateInvoiceDialog> {
  String? _contactId;
  DateTime _issueDate = DateTime.now();
  DateTime? _dueDate;
  bool _issueNow = false;
  String? _incomeAccountId;
  final _notes = TextEditingController();
  final List<_ItemRowInput> _items = [_ItemRowInput()];

  @override
  void dispose() {
    _notes.dispose();
    for (final item in _items) {
      item.description.dispose();
      item.quantity.dispose();
      item.unitPrice.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    final contactsAsync = ref.watch(contactsControllerProvider);
    final accountsAsync = ref.watch(accountsControllerProvider);

    return FormDialog(
      title: context.l10n.inNew,
      submitLabel: _issueNow ? context.l10n.inCreateIssue : context.l10n.inSaveDraft,
      validate: () {
        if (_items.isEmpty || _items.any((i) => i.description.text.trim().isEmpty || i.quantity.text.trim().isEmpty || i.unitPrice.text.trim().isEmpty)) {
          return context.l10n.inFillRows;
        }
        if (_issueNow && _incomeAccountId == null) return context.l10n.inPickIncomeNow;
        return null;
      },
      onSubmit: () async {
        await ref.read(invoicesRepositoryProvider).create(
          workspaceId,
          contactId: _contactId,
          issueDate: _issueDate,
          dueDate: _dueDate,
          notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
          items: [for (final i in _items) InvoiceLineInput(description: i.description.text.trim(), quantity: i.quantity.text.trim(), unitPrice: i.unitPrice.text.trim())],
          issueNow: _issueNow,
          incomeAccountId: _incomeAccountId,
        );
        ref.invalidate(invoicesProvider);
      },
      children: [
        contactsAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
          data: (contacts) => DropdownButtonFormField<String?>(
            initialValue: _contactId,
            decoration: InputDecoration(labelText: context.l10n.inCustomerOptional),
            items: [
              DropdownMenuItem<String?>(child: Text(context.l10n.commonNone)),
              for (final c in contacts.where((c) => c.type != 'SUPPLIER')) DropdownMenuItem<String?>(value: c.id, child: Text(c.name)),
            ],
            onChanged: (value) => setState(() => _contactId = value),
          ),
        ),
        const SizedBox(height: 8),
        DateField(label: context.l10n.inIssueDate, value: _issueDate, onChanged: (d) => setState(() => _issueDate = d)),
        const SizedBox(height: 8),
        DateField(label: context.l10n.inDueDate, value: _dueDate, onChanged: (d) => setState(() => _dueDate = d), onCleared: () => setState(() => _dueDate = null)),
        const SizedBox(height: 12),
        Text(context.l10n.inItems, style: Theme.of(context).textTheme.titleSmall),
        for (final item in _items)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                Expanded(flex: 3, child: TextField(controller: item.description, decoration: InputDecoration(labelText: context.l10n.commonDescription))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: item.quantity, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: context.l10n.inQty))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: item.unitPrice, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: context.l10n.inPrice))),
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline_rounded),
                  onPressed: _items.length > 1 ? () => setState(() => _items.remove(item)) : null,
                ),
              ],
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(onPressed: () => setState(() => _items.add(_ItemRowInput())), icon: const Icon(Icons.add_rounded), label: Text(context.l10n.inAddItem)),
        ),
        TextField(controller: _notes, decoration: InputDecoration(labelText: context.l10n.mkNotesOptional)),
        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.l10n.inIssueNow),
          subtitle: Text(context.l10n.inIssueNowOff),
          value: _issueNow,
          onChanged: (value) => setState(() => _issueNow = value),
        ),
        if (_issueNow)
          accountsAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
            data: (accounts) => DropdownButtonFormField<String>(
              initialValue: _incomeAccountId,
              decoration: InputDecoration(labelText: context.l10n.inIncomeAccount),
              items: [for (final a in accounts.where((Account a) => a.type == 'INCOME')) DropdownMenuItem(value: a.id, child: Text(accountNameLabel(context.l10n, a.name)))],
              onChanged: (value) => setState(() => _incomeAccountId = value),
            ),
          ),
      ],
    );
  }
}

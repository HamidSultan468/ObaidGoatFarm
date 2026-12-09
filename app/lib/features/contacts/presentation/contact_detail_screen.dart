import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/accounting/accounting_controller.dart';
import '../../../core/accounting/accounting_models.dart';
import '../../../core/api/api_error.dart';
import '../../../core/l10n/date_l10n.dart';
import '../../../core/l10n/domain_labels.dart';
import '../../../core/widgets/date_field.dart';
import '../../../core/widgets/form_dialog.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/widgets/error_retry_view.dart';
import '../../../core/theme/chawli_theme.dart';

/// A customer/supplier's own page: contact details plus delivery tracking
/// (order date, expected delivery date, Pending/Delivered/Late).
class ContactDetailScreen extends ConsumerWidget {
  const ContactDetailScreen({super.key, required this.contactId});
  final String contactId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactsAsync = ref.watch(contactsControllerProvider);

    return contactsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, context.l10n.ctDetailFailed), onRetry: () => ref.invalidate(contactsControllerProvider), busy: contactsAsync.isLoading),
      data: (contacts) {
        final contact = contacts.where((c) => c.id == contactId).firstOrNull;
        if (contact == null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(context.l10n.ctNotFound),
                TextButton(onPressed: () => context.go('/contacts'), child: Text(context.l10n.ctBackToList)),
              ],
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Row(
              children: [
                IconButton(tooltip: context.l10n.commonBack, icon: const Icon(Icons.arrow_back_rounded), onPressed: () => context.go('/contacts')),
                const SizedBox(width: 8),
                Expanded(child: Text(contact.name, style: Theme.of(context).textTheme.headlineSmall)),
                Chip(label: Text(enumLabel(context.l10n, contact.type))),
                IconButton(
                  tooltip: context.l10n.commonDelete,
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () => _confirmDelete(context, ref, contact),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (contact.email != null) _Field(context.l10n.commonEmail, contact.email!),
                    if (contact.phone != null) _Field(context.l10n.commonPhone, contact.phone!),
                    _Field(context.l10n.commonStatus, contact.isActive ? context.l10n.ctActive : context.l10n.ctInactive),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _DeliveriesCard(contact: contact),
          ],
        );
      },
    );
  }
}

Future<void> _confirmDelete(BuildContext context, WidgetRef ref, Contact contact) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.ctDeleteTitle),
      content: Text(l10n.ctDeleteBody(contact.name)),
      actions: [
        TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.commonCancel)),
        FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(l10n.commonDelete)),
      ],
    ),
  );
  if (confirmed != true) return;
  try {
    await ref.read(contactsControllerProvider.notifier).delete(contact.id);
    messenger.showSnackBar(SnackBar(content: Text(l10n.ctDeleted)));
    router.go('/contacts');
  } catch (error) {
    final conflict = error is DioException && error.response?.statusCode == 409;
    messenger.showSnackBar(SnackBar(content: Text(conflict ? l10n.ctHasHistory : apiErrorMessage(error, l10n.ctDeleteFailed))));
  }
}

class _Field extends StatelessWidget {
  const _Field(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(width: 120, child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _DeliveriesCard extends ConsumerWidget {
  const _DeliveriesCard({required this.contact});
  final Contact contact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deliveriesAsync = ref.watch(contactDeliveriesProvider(contact.id));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(context.l10n.ctDeliveryTracking, style: Theme.of(context).textTheme.titleMedium)),
                TextButton.icon(
                  onPressed: () => showDialog<bool>(context: context, builder: (_) => _AddDeliveryDialog(contactId: contact.id)),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(context.l10n.commonAdd),
                ),
              ],
            ),
            deliveriesAsync.when(
              loading: () => const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
              error: (error, _) => Text(apiErrorMessage(error, context.l10n.ctDeliveriesFailed)),
              data: (deliveries) {
                if (deliveries.isEmpty) return Text(context.l10n.ctNoDeliveries);
                return Column(
                  children: [
                    for (final delivery in deliveries)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          delivery.status == 'DELIVERED' ? Icons.check_circle_rounded : (delivery.isLate ? Icons.error_rounded : Icons.local_shipping_rounded),
                          color: delivery.status == 'DELIVERED' ? ChawliColors.ok : (delivery.isLate ? ChawliColors.fail : null),
                        ),
                        title: Text(context.l10n.ctDeliveryTitle(formatDateL10n(context.l10n.localeName, delivery.orderDate), formatDateL10n(context.l10n.localeName, delivery.expectedDeliveryDate))),
                        subtitle: Text(delivery.isLate ? context.l10n.ctLate : enumLabel(context.l10n, delivery.status)),
                        trailing: delivery.status == 'PENDING'
                            ? FilledButton(
                                onPressed: () async {
                                  final workspaceId = requireWorkspaceIdFromWidget(ref);
                                  try {
                                    await ref.read(accountingRepositoryProvider).updateDelivery(workspaceId, contact.id, delivery.id, status: 'DELIVERED');
                                    ref.invalidate(contactDeliveriesProvider(contact.id));
                                  } catch (error) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiErrorMessage(error, context.l10n.ctDeliveryUpdateFailed))));
                                    }
                                  }
                                },
                                child: Text(context.l10n.ctMarkDelivered),
                              )
                            : null,
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _AddDeliveryDialog extends ConsumerStatefulWidget {
  const _AddDeliveryDialog({required this.contactId});
  final String contactId;

  @override
  ConsumerState<_AddDeliveryDialog> createState() => _AddDeliveryDialogState();
}

class _AddDeliveryDialogState extends ConsumerState<_AddDeliveryDialog> {
  DateTime _orderDate = DateTime.now();
  DateTime _expectedDeliveryDate = DateTime.now().add(const Duration(days: 7));

  @override
  Widget build(BuildContext context) {
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    return FormDialog(
      title: context.l10n.ctAddDelivery,
      submitLabel: context.l10n.commonAdd,
      onSubmit: () async {
        await ref.read(accountingRepositoryProvider).createDelivery(workspaceId, widget.contactId, orderDate: _orderDate, expectedDeliveryDate: _expectedDeliveryDate);
        ref.invalidate(contactDeliveriesProvider(widget.contactId));
      },
      children: [
        DateField(label: context.l10n.ctOrderDate, value: _orderDate, onChanged: (d) => setState(() => _orderDate = d)),
        DateField(label: context.l10n.ctExpectedDate, value: _expectedDeliveryDate, onChanged: (d) => setState(() => _expectedDeliveryDate = d)),
      ],
    );
  }
}

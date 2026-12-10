import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/accounting/accounting_controller.dart';
import '../../../core/api/api_error.dart';
import '../../../core/l10n/domain_labels.dart';
import 'widgets/create_contact_dialog.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/widgets/error_retry_view.dart';
import '../../../core/widgets/chawli_page.dart';

class ContactsScreen extends ConsumerWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactsAsync = ref.watch(contactsControllerProvider);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ChawliPageHeader(
            title: context.l10n.ctTitle,
            actions: [
              FilledButton.icon(
                  onPressed: () => showDialog<void>(context: context, builder: (_) => const CreateContactDialog()),
                  icon: const Icon(Icons.person_add_alt_rounded),
                  label: Text(context.l10n.ctAdd),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: contactsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, context.l10n.ctLoadFailed), onRetry: () => ref.invalidate(contactsControllerProvider), busy: contactsAsync.isLoading),
              data: (contacts) {
                if (contacts.isEmpty) {
                  return ChawliEmptyState(icon: Icons.people_alt_rounded, message: context.l10n.ctEmpty);
                }
                return ChawliListPanel(child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: contacts.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final contact = contacts[index];
                    return ListTile(
                      leading: CircleAvatar(child: Text(contact.name.isNotEmpty ? contact.name[0].toUpperCase() : '?')),
                      title: Text(contact.name),
                      subtitle: Text([enumLabel(context.l10n, contact.type), if (contact.email != null) contact.email!, if (contact.phone != null) contact.phone!].join(' · ')),
                      onTap: () => context.go('/contacts/${contact.id}'),
                    );
                  },
                ));
              },
            ),
          ),
        ],
      ),
    );
  }
}

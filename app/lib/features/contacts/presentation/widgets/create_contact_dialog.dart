import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/accounting/accounting_controller.dart';
import '../../../../core/api/api_error.dart';
import '../../../../core/l10n/domain_labels.dart';
import '../../../../core/l10n/l10n_context.dart';

class CreateContactDialog extends ConsumerStatefulWidget {
  const CreateContactDialog({super.key});

  @override
  ConsumerState<CreateContactDialog> createState() => _CreateContactDialogState();
}

class _CreateContactDialogState extends ConsumerState<CreateContactDialog> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  String _type = 'CUSTOMER';
  String? _errorMessage;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_nameController.text.trim().isEmpty) return;
    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(contactsControllerProvider.notifier)
          .create(
            type: _type,
            name: _nameController.text.trim(),
            email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
            phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
          );
      if (mounted) Navigator.of(context).pop();
    } on DioException catch (error) {
      setState(() {
        _isSubmitting = false;
        _errorMessage = apiErrorMessage(error, context.l10n.ctAddFailed);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.ctAdd),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_errorMessage != null) ...[
            Text(_errorMessage!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            const SizedBox(height: 8),
          ],
          DropdownButtonFormField<String>(
            initialValue: _type,
            decoration: InputDecoration(labelText: context.l10n.acTypeField),
            items: [
              for (final t in const ['CUSTOMER', 'SUPPLIER', 'BOTH']) DropdownMenuItem(value: t, child: Text(enumLabel(context.l10n, t))),
            ],
            onChanged: (value) => setState(() => _type = value ?? _type),
          ),
          const SizedBox(height: 12),
          TextField(controller: _nameController, decoration: InputDecoration(labelText: context.l10n.commonName)),
          const SizedBox(height: 12),
          TextField(controller: _emailController, decoration: InputDecoration(labelText: context.l10n.ctEmailOptional)),
          const SizedBox(height: 12),
          TextField(controller: _phoneController, decoration: InputDecoration(labelText: context.l10n.ctPhoneOptional)),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.l10n.commonCancel)),
        FilledButton(
          onPressed: _isSubmitting ? null : _submit,
          child: _isSubmitting
              ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(context.l10n.commonAdd),
        ),
      ],
    );
  }
}

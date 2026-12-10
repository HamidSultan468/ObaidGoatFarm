import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/accounting/accounting_controller.dart';
import '../../../../core/api/api_error.dart';
import '../../../../core/l10n/domain_labels.dart';
import '../../../../core/l10n/l10n_context.dart';

class CreateAccountDialog extends ConsumerStatefulWidget {
  const CreateAccountDialog({super.key});

  @override
  ConsumerState<CreateAccountDialog> createState() =>
      _CreateAccountDialogState();
}

class _CreateAccountDialogState extends ConsumerState<CreateAccountDialog> {
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _lastFourController = TextEditingController();
  String _type = 'ASSET';

  /// GENERAL | CASH | BANK, only asked for an asset account.
  String _kind = 'GENERAL';
  String? _errorMessage;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _lastFourController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_codeController.text.trim().isEmpty || _nameController.text.trim().isEmpty) {
      return;
    }
    final isBank = _type == 'ASSET' && _kind == 'BANK';
    final lastFour = _lastFourController.text.trim();
    if (isBank &&
        lastFour.isNotEmpty &&
        !RegExp(r'^\d{4}$').hasMatch(lastFour)) {
      setState(() => _errorMessage = context.l10n.acLastFourInvalid);
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(accountsControllerProvider.notifier)
          .create(
            code: _codeController.text.trim(),
            name: _nameController.text.trim(),
            type: _type,
            kind: _type == 'ASSET' && _kind != 'GENERAL' ? _kind : null,
            lastFour: isBank && lastFour.isNotEmpty ? lastFour : null,
          );
      if (mounted) Navigator.of(context).pop();
    } on DioException catch (error) {
      setState(() {
        _isSubmitting = false;
        _errorMessage = apiErrorMessage(error, context.l10n.acCreateFailed);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.acAddAccount),
      // Scrollable: with the keyboard open the Bank fields no longer fit a short phone screen.
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_errorMessage != null) ...[
              Text(
                _errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              const SizedBox(height: 8),
            ],
            TextField(
              controller: _codeController,
              decoration: InputDecoration(
                labelText: context.l10n.acCodeField,
                hintText: context.l10n.acCodeHint,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: context.l10n.commonName),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: InputDecoration(labelText: context.l10n.acTypeField),
              items: [
                for (final t in const [
                  'ASSET',
                  'LIABILITY',
                  'EQUITY',
                  'INCOME',
                  'EXPENSE',
                ])
                  DropdownMenuItem(
                    value: t,
                    child: Text(enumLabel(context.l10n, t)),
                  ),
              ],
              onChanged: (value) => setState(() => _type = value ?? _type),
            ),
            // A cash or bank account is what Home's Bank Management card and the cashbook read.
            if (_type == 'ASSET') ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _kind,
                decoration: InputDecoration(
                  labelText: context.l10n.acKindField,
                ),
                items: [
                  DropdownMenuItem(
                    value: 'GENERAL',
                    child: Text(context.l10n.acKindGeneral),
                  ),
                  DropdownMenuItem(
                    value: 'CASH',
                    child: Text(context.l10n.acKindCash),
                  ),
                  DropdownMenuItem(
                    value: 'BANK',
                    child: Text(context.l10n.acKindBank),
                  ),
                ],
                onChanged: (value) => setState(() => _kind = value ?? _kind),
              ),
            ],
            if (_type == 'ASSET' && _kind == 'BANK') ...[
              const SizedBox(height: 12),
              TextField(
                controller: _lastFourController,
                keyboardType: TextInputType.number,
                maxLength: 4,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: context.l10n.acLastFourField,
                  hintText: context.l10n.acLastFourHint,
                  counterText: '',
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _isSubmitting ? null : _submit,
          child: _isSubmitting
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(context.l10n.acCreate),
        ),
      ],
    );
  }
}

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/accounting/accounting_controller.dart';
import '../../../../core/backup/backup_destinations.dart';
import '../../../../core/backup/storage/backup_storage_provider.dart';
import '../../../../core/l10n/active_locale.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/widgets/form_dialog.dart';
import 'backup_destination_labels.dart';

/// What the owner typed, saved and (when saving worked) tested.
class DestinationSaveResult {
  const DestinationSaveResult({required this.destination, this.test});
  final BackupDestination destination;
  final ConnectionTestResult? test;
}

/// The settings form of one destination type, built from the type's field list
/// (so a new type on the server needs no new screen). Saves, then tests the connection.
class DestinationFormDialog extends ConsumerStatefulWidget {
  const DestinationFormDialog({super.key, required this.info, required this.onSaved, this.destination});
  final BackupProviderInfo info;
  final BackupDestination? destination;

  /// Called once the settings were saved (and the connection was tested); the dialog then closes itself.
  final ValueChanged<DestinationSaveResult> onSaved;

  @override
  ConsumerState<DestinationFormDialog> createState() => _DestinationFormDialogState();
}

class _DestinationFormDialogState extends ConsumerState<DestinationFormDialog> {
  final Map<String, TextEditingController> _text = {};
  final Map<String, bool> _flags = {};
  final Map<String, String> _selected = {};
  Map<String, String> _errors = {};

  @override
  void initState() {
    super.initState();
    final saved = widget.destination?.config ?? const <String, String>{};
    for (final f in widget.info.fields) {
      final initial = saved[f.key] ?? f.defaultValue ?? '';
      if (f.type == 'boolean') {
        _flags[f.key] = initial == 'true';
      } else if (f.type == 'select') {
        _selected[f.key] = f.options.contains(initial) ? initial : (f.options.isEmpty ? '' : f.options.first);
      } else {
        _text[f.key] = TextEditingController(text: f.secret ? '' : initial);
      }
    }
  }

  @override
  void dispose() {
    for (final c in _text.values) {
      c.dispose();
    }
    super.dispose();
  }

  Map<String, String> _values() => {
    for (final f in widget.info.fields)
      f.key: f.type == 'boolean' ? ((_flags[f.key] ?? false) ? 'true' : 'false') : f.type == 'select' ? (_selected[f.key] ?? '') : (_text[f.key]?.text.trim() ?? ''),
  };

  /// Required and number checks before anything is sent; the server re-checks everything.
  String? _validate() {
    final values = _values();
    final errors = <String, String>{};
    for (final f in widget.info.fields) {
      final value = values[f.key] ?? '';
      final keepsSaved = f.secret && (widget.destination?.secretsSet.contains(f.key) ?? false);
      if (f.required && value.isEmpty && f.defaultValue == null && !keepsSaved) errors[f.key] = context.l10n.bdFieldRequired;
      if (f.type == 'number' && value.isNotEmpty) {
        final n = int.tryParse(value);
        if (n == null || n < 1 || n > 65535) errors[f.key] = context.l10n.bdFieldInvalid;
      }
    }
    setState(() => _errors = errors);
    return errors.isEmpty ? null : context.l10n.bdFieldInvalid;
  }

  Future<void> _submit() async {
    final repo = ref.read(backupDestinationRepositoryProvider);
    final ws = requireWorkspaceIdFromWidget(ref);
    BackupDestination saved;
    try {
      saved = await repo.save(ws, widget.info.id, config: _values());
    } on DioException catch (error) {
      final data = error.response?.data;
      final fieldErrors = data is Map && data['errors'] is Map ? (data['errors'] as Map).map((k, v) => MapEntry('$k', activeLanguageCode == 'en' ? '$v' : context.l10n.bdFieldInvalid)) : <String, String>{};
      if (mounted) setState(() => _errors = fieldErrors);
      rethrow;
    }
    ConnectionTestResult? test;
    try {
      test = (await repo.test(ws, saved.id)).result;
    } on Object {
      test = null; // saved; the owner can test again from the menu
    }
    widget.onSaved(DestinationSaveResult(destination: saved, test: test));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FormDialog(
      title: backupProviderName(l10n, widget.info.id, widget.info),
      submitLabel: l10n.bdSaveAndTest,
      validate: _validate,
      onSubmit: _submit,
      children: [
        if (activeLanguageCode == 'en' && widget.info.description.isNotEmpty) Text(widget.info.description, style: Theme.of(context).textTheme.bodySmall),
        for (final f in widget.info.fields) _field(context, f),
      ],
    );
  }

  Widget _field(BuildContext context, BackupProviderField f) {
    final l10n = context.l10n;
    final label = backupFieldLabel(l10n, f);
    final error = _errors[f.key];
    if (f.type == 'boolean') {
      return SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(label),
        subtitle: error == null ? null : Text(error, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        value: _flags[f.key] ?? false,
        onChanged: (v) => setState(() => _flags[f.key] = v),
      );
    }
    if (f.type == 'select') {
      return DropdownButtonFormField<String>(
        isExpanded: true,
        initialValue: _selected[f.key],
        decoration: InputDecoration(labelText: label, errorText: error),
        items: [for (final o in f.options) DropdownMenuItem(value: o, child: Text(o))],
        onChanged: (v) => setState(() => _selected[f.key] = v ?? ''),
      );
    }
    final keepsSaved = f.secret && (widget.destination?.secretsSet.contains(f.key) ?? false);
    return TextField(
      controller: _text[f.key],
      obscureText: f.secret,
      autocorrect: false,
      enableSuggestions: false,
      keyboardType: f.type == 'number' ? TextInputType.number : f.type == 'url' ? TextInputType.url : TextInputType.text,
      // Addresses, keys and paths are always written left to right, even in Urdu.
      textDirection: TextDirection.ltr,
      decoration: InputDecoration(
        labelText: f.required ? '$label *' : label,
        hintText: keepsSaved ? null : f.placeholder ?? f.defaultValue,
        helperText: keepsSaved ? l10n.bdKeepSecret : (activeLanguageCode == 'en' ? f.help : null),
        helperMaxLines: 2,
        errorText: error,
        errorMaxLines: 3,
      ),
    );
  }
}

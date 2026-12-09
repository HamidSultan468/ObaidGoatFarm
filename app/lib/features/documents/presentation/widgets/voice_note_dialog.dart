import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/accounting/accounting_controller.dart';
import '../../../../core/documents/documents.dart';
import '../../../../core/l10n/active_locale.dart';
import '../../../../core/voice/voice_input_button.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../../../../core/l10n/l10n_context.dart';

/// Speak a note; the phone's own (free, built-in) speech recognition turns it
/// into text, which is saved as a small, searchable text document.
Future<void> recordVoiceNote(BuildContext context, WidgetRef ref, {required String module, String? recordId}) {
  return showDialog<void>(context: context, builder: (_) => VoiceNoteDialog(module: module, recordId: recordId));
}

class VoiceNoteDialog extends ConsumerStatefulWidget {
  const VoiceNoteDialog({super.key, required this.module, this.recordId});
  final String module;
  final String? recordId;

  @override
  ConsumerState<VoiceNoteDialog> createState() => _VoiceNoteDialogState();
}

class _VoiceNoteDialogState extends ConsumerState<VoiceNoteDialog> {
  late final _title = TextEditingController(text: currentL10n().dcVoiceDefault);
  final _text = TextEditingController();
  bool _listening = false;
  String? _notice;

  @override
  void dispose() {
    _title.dispose();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FormDialog(
      title: context.l10n.dcSaveVoice,
      validate: () => _text.text.trim().isEmpty ? context.l10n.dcVoiceNeedText : null,
      onSubmit: () async {
        final bytes = Uint8List.fromList(utf8.encode(_text.text.trim()));
        await ref.read(documentsRepositoryProvider).upload(
          requireWorkspaceIdFromWidget(ref),
          module: widget.module,
          recordId: widget.recordId,
          fileName: '${_title.text.trim().isEmpty ? 'voice-note' : _title.text.trim()}.txt',
          bytes: bytes,
          title: _title.text.trim(),
          extractedText: _text.text.trim(),
        );
        ref.invalidate(recordAttachmentsProvider);
        ref.invalidate(documentLibraryProvider);
      },
      children: [
        TextField(controller: _title, decoration: InputDecoration(labelText: context.l10n.dcTitleField)),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _text,
                maxLines: 6,
                minLines: 3,
                decoration: InputDecoration(labelText: context.l10n.dcNoteField, alignLabelWithHint: true, hintText: context.l10n.dcNoteHint),
              ),
            ),
            VoiceInputButton(
              onListeningChanged: (listening) => setState(() => _listening = listening),
              onResult: (text) => setState(() {
                _text.text = text;
                _text.selection = TextSelection.collapsed(offset: text.length);
                _notice = null;
              }),
              onUnavailable: (reason) => setState(() => _notice = context.l10n.dcVoiceCouldNotStart(reason)),
            ),
          ],
        ),
        if (_listening) Padding(padding: const EdgeInsets.only(top: 4), child: Text(context.l10n.dcListening, style: Theme.of(context).textTheme.bodySmall)),
        if (_notice != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(_notice!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
      ],
    );
  }
}

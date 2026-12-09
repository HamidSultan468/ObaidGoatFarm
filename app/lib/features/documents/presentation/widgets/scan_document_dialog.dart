import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/accounting/accounting_controller.dart';
import '../../../../core/documents/documents.dart';
import '../../../../core/l10n/active_locale.dart';
import '../../../../core/ocr/ocr_service.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../../../../core/l10n/l10n_context.dart';

/// Lets the user take or choose a photo, reads any text on it with free
/// on-device OCR where that's available (Android/iOS — see [ocrSupported]),
/// and uploads the photo with the (editable) text attached to the record.
Future<void> scanDocumentAndUpload(BuildContext context, WidgetRef ref, {required String module, String? recordId}) async {
  final l10n = context.l10n;
  final source = await showDialog<ImageSource>(
    context: context,
    builder: (dialogContext) => SimpleDialog(
      title: Text(l10n.dcScanTitle),
      children: [
        SimpleDialogOption(
          onPressed: () => Navigator.of(dialogContext).pop(ImageSource.camera),
          child: Row(children: [const Icon(Icons.photo_camera_rounded), const SizedBox(width: 12), Text(l10n.dcTakePhoto)]),
        ),
        SimpleDialogOption(
          onPressed: () => Navigator.of(dialogContext).pop(ImageSource.gallery),
          child: Row(children: [const Icon(Icons.photo_library_rounded), const SizedBox(width: 12), Text(l10n.dcChoosePhoto)]),
        ),
      ],
    ),
  );
  if (source == null || !context.mounted) return;

  final picked = await ImagePicker().pickImage(source: source, imageQuality: 85);
  if (picked == null || !context.mounted) return;
  final bytes = await picked.readAsBytes();
  if (!context.mounted) return;

  String? recognizedText;
  String? ocrError;
  if (ocrSupported) {
    final messenger = ScaffoldMessenger.of(context);
    try {
      recognizedText = await recognizeTextInImage(picked.path);
    } catch (error) {
      ocrError = l10n.dcOcrFailed;
      messenger.showSnackBar(SnackBar(content: Text(ocrError)));
    }
  }
  if (!context.mounted) return;

  await showDialog<void>(
    context: context,
    builder: (_) => ScanDocumentDialog(module: module, recordId: recordId, bytes: bytes, fileName: picked.name, initialText: recognizedText ?? ''),
  );
}

class ScanDocumentDialog extends ConsumerStatefulWidget {
  const ScanDocumentDialog({super.key, required this.module, required this.bytes, required this.fileName, required this.initialText, this.recordId});

  final String module;
  final String? recordId;
  final Uint8List bytes;
  final String fileName;
  final String initialText;

  @override
  ConsumerState<ScanDocumentDialog> createState() => _ScanDocumentDialogState();
}

class _ScanDocumentDialogState extends ConsumerState<ScanDocumentDialog> {
  late final _title = TextEditingController(text: currentL10n().dcScannedName);
  late final _text = TextEditingController(text: widget.initialText);

  @override
  void dispose() {
    _title.dispose();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FormDialog(
      title: context.l10n.dcSaveScanned,
      onSubmit: () async {
        await ref.read(documentsRepositoryProvider).upload(
          requireWorkspaceIdFromWidget(ref),
          module: widget.module,
          recordId: widget.recordId,
          fileName: widget.fileName,
          bytes: widget.bytes,
          title: _title.text.trim(),
          extractedText: _text.text.trim(),
        );
        ref.invalidate(recordAttachmentsProvider);
        ref.invalidate(documentLibraryProvider);
      },
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 220),
            child: Image.memory(widget.bytes, fit: BoxFit.contain),
          ),
        ),
        const SizedBox(height: 12),
        TextField(controller: _title, decoration: InputDecoration(labelText: context.l10n.dcTitleField)),
        const SizedBox(height: 12),
        if (!ocrSupported)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              context.l10n.dcNoOcr,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        TextField(
          controller: _text,
          maxLines: 6,
          minLines: 3,
          decoration: InputDecoration(labelText: context.l10n.dcTextOnPhoto, alignLabelWithHint: true),
        ),
      ],
    );
  }
}

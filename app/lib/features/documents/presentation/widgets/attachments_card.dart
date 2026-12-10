import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/accounting/accounting_controller.dart';
import '../../../../core/api/api_error.dart';
import '../../../../core/documents/documents.dart';
import '../../../../core/l10n/date_l10n.dart';
import '../../../../core/l10n/domain_labels.dart';
import 'scan_document_dialog.dart';
import 'voice_note_dialog.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/widgets/chawli_page.dart';

/// Picks a file, checks its size/type client-side, and uploads it.
/// Returns the uploaded attachment, or null if nothing was uploaded. The
/// server re-checks everything.
Future<Attachment?> pickAndUploadDocument(BuildContext context, WidgetRef ref, {required String module, String? recordId, List<String> allowedExtensions = allowedDocumentExtensions}) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final picked = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: allowedExtensions);
  if (picked == null) return null;
  try {
    final size = await picked.length();
    if (size != null && size > maxUploadBytes) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.dcTooBig)));
      return null;
    }
    final bytes = await picked.readAsBytes();
    final attachment = await ref.read(documentsRepositoryProvider).upload(
      requireWorkspaceIdFromWidget(ref),
      module: module,
      recordId: recordId,
      fileName: picked.name,
      bytes: bytes,
    );
    ref.invalidate(recordAttachmentsProvider);
    ref.invalidate(documentLibraryProvider);
    messenger.showSnackBar(SnackBar(content: Text(l10n.dcUploaded(picked.name))));
    return attachment;
  } catch (error) {
    messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.dcUploadFailed))));
    return null;
  }
}

/// Opens an image or text file in a preview dialog; saves/downloads anything else.
Future<void> openDocument(BuildContext context, WidgetRef ref, Attachment attachment) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  try {
    final bytes = await ref.read(documentsRepositoryProvider).download(requireWorkspaceIdFromWidget(ref), attachment.id);
    if (!context.mounted) return;
    if (attachment.isText) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(attachment.title),
          content: SizedBox(width: 420, child: SingleChildScrollView(child: SelectableText(utf8.decode(bytes, allowMalformed: true)))),
          actions: [
            TextButton(onPressed: () => FilePicker.saveFile(fileName: attachment.fileName, bytes: bytes, mimeType: attachment.mimeType), child: Text(l10n.commonDownload)),
            FilledButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(l10n.commonClose)),
          ],
        ),
      );
    } else if (attachment.isImage) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(attachment.title),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800, maxHeight: 600),
            child: InteractiveViewer(child: Image.memory(bytes, fit: BoxFit.contain)),
          ),
          actions: [
            TextButton(
              onPressed: () => FilePicker.saveFile(fileName: attachment.fileName, bytes: bytes, mimeType: attachment.mimeType),
              child: Text(l10n.commonDownload),
            ),
            FilledButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(l10n.commonClose)),
          ],
        ),
      );
    } else {
      await FilePicker.saveFile(fileName: attachment.fileName, bytes: bytes, mimeType: attachment.mimeType);
    }
  } catch (error) {
    messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.dcOpenFailed))));
  }
}

Future<void> confirmDeleteDocument(BuildContext context, WidgetRef ref, Attachment attachment) async {
  final l10n = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.dcDeleteTitle),
      content: Text(l10n.dcDeleteBody(attachment.title)),
      actions: [
        TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.commonCancel)),
        FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(l10n.commonDelete)),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  try {
    await ref.read(documentsRepositoryProvider).delete(requireWorkspaceIdFromWidget(ref), attachment.id);
    ref.invalidate(recordAttachmentsProvider);
    ref.invalidate(documentLibraryProvider);
  } catch (error) {
    messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.dcDeleteFailed))));
  }
}

void _showExtractedText(BuildContext context, Attachment attachment) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(context.l10n.dcTextIn(attachment.title)),
      content: SizedBox(width: 420, child: SingleChildScrollView(child: SelectableText(attachment.extractedText!))),
      actions: [FilledButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(context.l10n.commonClose))],
    ),
  );
}

class AttachmentTile extends ConsumerWidget {
  const AttachmentTile({super.key, required this.attachment, this.showModule = false});
  final Attachment attachment;
  final bool showModule;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasText = (attachment.extractedText ?? '').isNotEmpty;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(attachment.isImage ? Icons.image_outlined : attachment.isText ? Icons.notes_rounded : Icons.picture_as_pdf_outlined),
      title: Text(attachment.title, overflow: TextOverflow.ellipsis),
      subtitle: Text([
        if (showModule) enumLabel(context.l10n, attachment.module),
        formatFileSizeL10n(context.l10n, attachment.sizeBytes),
        formatDateL10n(context.l10n.localeName, attachment.createdAt),
        if (hasText) context.l10n.dcTextExtracted,
      ].join(' · ')),
      onTap: () => openDocument(context, ref, attachment),
      trailing: PopupMenuButton<String>(
        tooltip: context.l10n.dcActions,
        onSelected: (action) => switch (action) {
          'open' => openDocument(context, ref, attachment),
          'text' => _showExtractedText(context, attachment),
          'delete' => confirmDeleteDocument(context, ref, attachment),
          _ => null,
        },
        itemBuilder: (_) => [
          PopupMenuItem(value: 'open', child: Text(attachment.isImage || attachment.isText ? context.l10n.dcView : context.l10n.commonDownload)),
          if (hasText) PopupMenuItem(value: 'text', child: Text(context.l10n.dcViewText)),
          PopupMenuItem(value: 'delete', child: Text(context.l10n.commonDelete)),
        ],
      ),
    );
  }
}

/// Photos & documents section for any record (animal, land parcel, ...).
class AttachmentsCard extends ConsumerWidget {
  const AttachmentsCard({super.key, required this.module, required this.recordId, this.canUpload = true});

  final String module;
  final String recordId;
  final bool canUpload;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attachments = ref.watch(recordAttachmentsProvider((module: module, recordId: recordId)));
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(context.l10n.dcPhotosDocs, style: chawliSectionTitleStyle(Theme.of(context))),
                if (canUpload)
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      TextButton.icon(
                        onPressed: () => recordVoiceNote(context, ref, module: module, recordId: recordId),
                        icon: const Icon(Icons.mic_none_rounded),
                        label: Text(context.l10n.dcVoiceNote),
                      ),
                      TextButton.icon(
                        onPressed: () => scanDocumentAndUpload(context, ref, module: module, recordId: recordId),
                        icon: const Icon(Icons.document_scanner_rounded),
                        label: Text(context.l10n.dcScanShort),
                      ),
                      TextButton.icon(
                        onPressed: () => pickAndUploadDocument(context, ref, module: module, recordId: recordId),
                        icon: const Icon(Icons.upload_file_rounded),
                        label: Text(context.l10n.dcUploadShort),
                      ),
                    ],
                  ),
              ],
            ),
            attachments.when(
              loading: () => const LinearProgressIndicator(),
              error: (error, _) => Text(apiErrorMessage(error, context.l10n.dcLoadFailed)),
              data: (list) => list.isEmpty
                  ? Text(context.l10n.dcNoneYet, style: Theme.of(context).textTheme.bodySmall)
                  : Column(children: [for (final a in list) AttachmentTile(attachment: a)]),
            ),
          ],
        ),
      ),
    );
  }
}

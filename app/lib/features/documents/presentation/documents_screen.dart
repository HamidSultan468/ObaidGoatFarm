import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_error.dart';
import '../../../core/documents/documents.dart';
import 'widgets/attachments_card.dart';
import 'widgets/scan_document_dialog.dart';
import 'widgets/voice_note_dialog.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/widgets/error_retry_view.dart';

/// "My Records": every document in the workspace, filterable by module and searchable.
class DocumentsScreen extends ConsumerStatefulWidget {
  const DocumentsScreen({super.key});

  @override
  ConsumerState<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends ConsumerState<DocumentsScreen> {
  final _search = TextEditingController();
  String? _module;
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final documents = ref.watch(documentLibraryProvider((module: _module, search: _query)));
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(context.l10n.dcTitle, style: Theme.of(context).textTheme.headlineSmall),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => recordVoiceNote(context, ref, module: 'GENERAL'),
                    icon: const Icon(Icons.mic_none_rounded),
                    label: Text(context.l10n.dcVoiceNote),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => scanDocumentAndUpload(context, ref, module: 'GENERAL'),
                    icon: const Icon(Icons.document_scanner_rounded),
                    label: Text(context.l10n.dcScanDocument),
                  ),
                  FilledButton.icon(
                    onPressed: () => pickAndUploadDocument(context, ref, module: 'GENERAL'),
                    icon: const Icon(Icons.upload_file_rounded),
                    label: Text(context.l10n.dcUploadDocument),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.dcSubtitle,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 280,
                child: TextField(
                  controller: _search,
                  decoration: InputDecoration(prefixIcon: const Icon(Icons.search_rounded), hintText: context.l10n.dcSearchHint, isDense: true),
                  onSubmitted: (value) => setState(() => _query = value.trim()),
                ),
              ),
              DropdownButton<String?>(
                value: _module,
                hint: Text(context.l10n.dcAllModules),
                items: [
                  DropdownMenuItem(value: null, child: Text(context.l10n.dcAllModules)),
                  DropdownMenuItem(value: 'ANIMAL', child: Text(context.l10n.navGoatFarm)),
                  DropdownMenuItem(value: 'LAND', child: Text(context.l10n.evLand)),
                  DropdownMenuItem(value: 'TRANSACTION', child: Text(context.l10n.dcModuleTransactions)),
                  DropdownMenuItem(value: 'CONTACT', child: Text(context.l10n.dcModuleContacts)),
                  DropdownMenuItem(value: 'GENERAL', child: Text(context.l10n.dcModuleGeneral)),
                ],
                onChanged: (value) => setState(() => _module = value),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: documents.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, context.l10n.dcLoadFailed), onRetry: () => ref.invalidate(documentLibraryProvider((module: _module, search: _query))), busy: documents.isLoading),
              data: (list) => list.isEmpty
                  ? Center(child: Text(context.l10n.dcNoDocuments))
                  : ListView.separated(
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) => AttachmentTile(attachment: list[index], showModule: true),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

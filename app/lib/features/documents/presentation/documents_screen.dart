import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_error.dart';
import '../../../core/documents/documents.dart';
import 'widgets/attachments_card.dart';
import 'widgets/scan_document_dialog.dart';
import 'widgets/voice_note_dialog.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/widgets/error_retry_view.dart';
import '../../../core/widgets/chawli_page.dart';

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
          ChawliPageHeader(
            title: context.l10n.dcTitle,
            subtitle: context.l10n.dcSubtitle,
            actions: [
              FilledButton.icon(
                onPressed: () => pickAndUploadDocument(context, ref, module: 'GENERAL'),
                icon: const Icon(Icons.upload_file_rounded),
                label: Text(context.l10n.dcUploadDocument),
              ),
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
            ],
          ),
          const SizedBox(height: 12),
          // Search and module filter: full width on a phone (so the hint is
          // never cut), side by side on wider screens; both use the field style.
          LayoutBuilder(
            builder: (context, box) {
              final search = TextField(
                controller: _search,
                decoration: InputDecoration(prefixIcon: const Icon(Icons.search_rounded), hintText: context.l10n.dcSearchHint, isDense: true),
                onSubmitted: (value) => setState(() => _query = value.trim()),
              );
              final module = DropdownButtonFormField<String?>(
                initialValue: _module,
                isExpanded: true,
                decoration: const InputDecoration(prefixIcon: Icon(Icons.filter_list_rounded), isDense: true),
                items: [
                  DropdownMenuItem(value: null, child: Text(context.l10n.dcAllModules)),
                  DropdownMenuItem(value: 'ANIMAL', child: Text(context.l10n.navGoatFarm)),
                  DropdownMenuItem(value: 'LAND', child: Text(context.l10n.evLand)),
                  DropdownMenuItem(value: 'TRANSACTION', child: Text(context.l10n.dcModuleTransactions)),
                  DropdownMenuItem(value: 'CONTACT', child: Text(context.l10n.dcModuleContacts)),
                  DropdownMenuItem(value: 'GENERAL', child: Text(context.l10n.dcModuleGeneral)),
                ],
                onChanged: (value) => setState(() => _module = value),
              );
              if (box.maxWidth < 600) {
                return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [search, const SizedBox(height: 10), module]);
              }
              return Row(children: [SizedBox(width: 320, child: search), const SizedBox(width: 12), SizedBox(width: 240, child: module)]);
            },
          ),
          const SizedBox(height: 8),
          Expanded(
            child: documents.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, context.l10n.dcLoadFailed), onRetry: () => ref.invalidate(documentLibraryProvider((module: _module, search: _query))), busy: documents.isLoading),
              data: (list) => list.isEmpty
                  ? ChawliEmptyState(icon: Icons.folder_copy_rounded, message: context.l10n.dcNoDocuments)
                  : ChawliListPanel(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) => AttachmentTile(attachment: list[index], showModule: true),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

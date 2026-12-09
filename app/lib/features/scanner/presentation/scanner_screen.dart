import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/accounting/accounting_controller.dart';
import '../../../core/api/api_error.dart';
import '../../../core/documents/documents.dart';
import '../../../core/farm/farm_controller.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/land/land.dart';
import '../../../core/ocr/ocr_service.dart';
import '../../../core/scanner/scanner_service.dart';
import '../../../core/theme/chawli_theme.dart';
import '../../../core/widgets/chawli_3d.dart';

/// Which documents folder scanned pages are filed into (existing attachment modules).
enum ScanFolder { general, animal, land }

extension ScanFolderModule on ScanFolder {
  String get module => switch (this) {
    ScanFolder.general => 'GENERAL',
    ScanFolder.animal => 'ANIMAL',
    ScanFolder.land => 'LAND',
  };
}

/// User-facing words for a scan failure; null means say nothing (the user cancelled).
String? scanFailureMessage(ScanFailure failure, AppLocalizations l10n) => switch (failure.kind) {
  ScanFailureKind.cancelled => null,
  ScanFailureKind.permissionDenied => l10n.scPermissionDenied,
  ScanFailureKind.unavailable => l10n.scUnavailable,
  ScanFailureKind.failed => l10n.scFailed(failure.message ?? '-'),
};

class _Page {
  const _Page(this.path, this.bytes);
  final String path;
  final Uint8List bytes;
}

/// Scanner (Tangent Smart Scanner, brought into Chawli): scan or pick pages,
/// read their text on the device, and save them into General documents or a
/// goat's / land parcel's own documents folder. Also reads QR codes and
/// barcodes from a photo.
class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key, this.service = const ScannerService()});

  final ScannerService service;

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  final List<_Page> _pages = [];
  final _title = TextEditingController();
  final _text = TextEditingController();
  ScanFolder _folder = ScanFolder.general;
  String? _recordId;
  bool _reading = false;
  bool _busy = false;
  (int, int)? _saving;
  String? _problem;
  List<String>? _codes;

  @override
  void dispose() {
    _title.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _capture(Future<List<String>> Function() source) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _problem = null;
      _codes = null;
    });
    try {
      final paths = await source();
      final pages = [for (final path in paths) _Page(path, await XFile(path).readAsBytes())];
      if (!mounted) return;
      setState(() {
        if (_pages.isEmpty && _title.text.trim().isEmpty) _title.text = context.l10n.dcScannedName;
        _pages.addAll(pages);
      });
      await _readText(pages);
    } catch (error) {
      if (!mounted) return;
      setState(() => _problem = scanFailureMessage(scanFailureFrom(error), context.l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _readText(List<_Page> pages) async {
    if (!ocrSupported || pages.isEmpty) return;
    setState(() => _reading = true);
    final found = <String>[];
    for (final page in pages) {
      try {
        final text = (await recognizeTextInImage(page.path)).trim();
        if (text.isNotEmpty) found.add(text);
      } catch (_) {
        // A page without readable text is still saved; the field stays editable.
      }
    }
    if (!mounted) return;
    setState(() {
      _reading = false;
      if (found.isNotEmpty) _text.text = [if (_text.text.trim().isNotEmpty) _text.text.trim(), ...found].join('\n\n');
    });
  }

  Future<void> _readCodes() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      final paths = await widget.service.pickFromGallery();
      final codes = await widget.service.readBarcodes(paths.first);
      if (!mounted) return;
      setState(() => _codes = codes);
    } catch (error) {
      if (!mounted) return;
      setState(() => _problem = scanFailureMessage(scanFailureFrom(error), context.l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  bool get _canSave => _pages.isNotEmpty && _saving == null && (_folder == ScanFolder.general || _recordId != null);

  Future<void> _save(String folderName) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    final repository = ref.read(documentsRepositoryProvider);
    final title = _title.text.trim().isEmpty ? l10n.dcScannedName : _title.text.trim();
    final total = _pages.length;
    try {
      for (var i = 0; i < total; i++) {
        setState(() => _saving = (i + 1, total));
        await repository.upload(
          workspaceId,
          module: _folder.module,
          recordId: _folder == ScanFolder.general ? null : _recordId,
          fileName: 'scan-${DateTime.now().millisecondsSinceEpoch}-${i + 1}.jpg',
          bytes: _pages[i].bytes,
          title: total > 1 ? '$title (${i + 1}/$total)' : title,
          // The (edited) text is kept with the first page so the whole scan is searchable once.
          extractedText: i == 0 ? _text.text.trim() : null,
        );
      }
      ref.invalidate(documentLibraryProvider);
      ref.invalidate(recordAttachmentsProvider);
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.scSaved(total, folderName)),
          duration: const Duration(seconds: 6),
          // A snackbar with an action stays until dismissed by default; this one is a confirmation, so let it go.
          persist: false,
          action: SnackBarAction(label: l10n.scOpenFolder, onPressed: () => router.go('/records')),
        ),
      );
      setState(() {
        _pages.clear();
        _text.clear();
        _title.clear();
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _problem = apiErrorMessage(error, l10n.scFailed('-')));
    } finally {
      if (mounted) setState(() => _saving = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ChawliBackground(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Row(
            children: [
              const Chawli3DIcon(Icons.document_scanner_rounded, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.navScanner,
                  style: const TextStyle(
                    color: ChawliColors.gold,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    shadows: [Shadow(color: Color(0xCC000000), offset: Offset(0, 2), blurRadius: 2)],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(l10n.scSubtitle, style: const TextStyle(color: ChawliColors.muted, height: 1.4)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: _busy ? null : () => _capture(widget.service.scanPages),
                icon: const Icon(Icons.document_scanner_rounded),
                label: Text(l10n.scScanDocument),
              ),
              OutlinedButton.icon(
                onPressed: _busy ? null : () => _capture(widget.service.pickFromGallery),
                icon: const Icon(Icons.photo_library_rounded),
                label: Text(l10n.scFromGallery),
              ),
              OutlinedButton.icon(onPressed: _busy ? null : _readCodes, icon: const Icon(Icons.qr_code_scanner_rounded), label: Text(l10n.scReadQr)),
            ],
          ),
          if (_busy && _pages.isEmpty) const Padding(padding: EdgeInsets.only(top: 16), child: LinearProgressIndicator()),
          if (_problem != null) ...[const SizedBox(height: 16), _ProblemCard(message: _problem!, onDismiss: () => setState(() => _problem = null))],
          if (_codes != null) ...[const SizedBox(height: 16), _CodesCard(codes: _codes!)],
          const SizedBox(height: 16),
          if (_pages.isEmpty && _codes == null && _problem == null)
            Chawli3D(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
              child: Column(
                children: [
                  const Chawli3DIcon(Icons.document_scanner_outlined, size: 52),
                  const SizedBox(height: 12),
                  Text(l10n.scEmptyHint, textAlign: TextAlign.center, style: const TextStyle(color: ChawliColors.cream, fontSize: 15)),
                ],
              ),
            ),
          if (_pages.isNotEmpty) _buildReview(l10n),
        ],
      ),
    );
  }

  Widget _buildReview(AppLocalizations l10n) {
    final folderName = _folderName(l10n);
    return Chawli3D(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.scPages(_pages.length), style: const TextStyle(color: ChawliColors.goldHi, fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          SizedBox(
            height: 130,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _pages.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) => Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.memory(_pages[index].bytes, width: 96, height: 130, fit: BoxFit.cover),
                  ),
                  PositionedDirectional(
                    top: 2,
                    end: 2,
                    child: IconButton.filledTonal(
                      visualDensity: VisualDensity.compact,
                      tooltip: l10n.scDiscard,
                      onPressed: _saving != null ? null : () => setState(() => _pages.removeAt(index)),
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(controller: _title, decoration: InputDecoration(labelText: l10n.dcTitleField)),
          const SizedBox(height: 16),
          Text(l10n.scFolder, style: const TextStyle(color: ChawliColors.cream, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (folder, label) in [
                (ScanFolder.general, l10n.scFolderGeneral),
                (ScanFolder.animal, l10n.scFolderAnimal),
                (ScanFolder.land, l10n.scFolderLand),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: _folder == folder,
                  onSelected: (_) => setState(() {
                    _folder = folder;
                    _recordId = null;
                  }),
                ),
            ],
          ),
          if (_folder != ScanFolder.general) ...[const SizedBox(height: 12), _recordPicker(l10n)],
          const SizedBox(height: 16),
          if (_reading)
            Row(
              children: [
                const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                const SizedBox(width: 10),
                Flexible(child: Text(l10n.scReadingText, style: const TextStyle(color: ChawliColors.muted))),
              ],
            )
          else ...[
            if (!ocrSupported) Text(l10n.dcNoOcr, style: const TextStyle(color: ChawliColors.muted, fontSize: 12.5)),
            TextField(
              controller: _text,
              minLines: 3,
              maxLines: 8,
              decoration: InputDecoration(labelText: l10n.scTextFound, alignLabelWithHint: true),
            ),
          ],
          const SizedBox(height: 16),
          if (_saving != null) ...[
            LinearProgressIndicator(value: _saving!.$1 / _saving!.$2),
            const SizedBox(height: 6),
            Text(l10n.scSaving(_saving!.$1, _saving!.$2), style: const TextStyle(color: ChawliColors.muted)),
            const SizedBox(height: 10),
          ],
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              TextButton(
                onPressed: _saving != null
                    ? null
                    : () => setState(() {
                        _pages.clear();
                        _text.clear();
                      }),
                child: Text(l10n.scDiscard),
              ),
              FilledButton.icon(
                onPressed: _canSave && !_reading ? () => _save(folderName) : null,
                icon: const Icon(Icons.save_rounded),
                label: Text(l10n.scSave),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _folderName(AppLocalizations l10n) {
    switch (_folder) {
      case ScanFolder.general:
        return l10n.scFolderGeneral;
      case ScanFolder.animal:
        final animal = ref.read(allAnimalsProvider).value?.where((a) => a.id == _recordId).firstOrNull;
        return animal == null ? l10n.scFolderAnimal : '${l10n.scFolderAnimal} ${animal.tagNumber}';
      case ScanFolder.land:
        final parcel = ref.read(landParcelsProvider).value?.where((p) => p.id == _recordId).firstOrNull;
        return parcel == null ? l10n.scFolderLand : '${l10n.scFolderLand}: ${parcel.name}';
    }
  }

  Widget _recordPicker(AppLocalizations l10n) {
    final isAnimal = _folder == ScanFolder.animal;
    final options = isAnimal
        ? ref.watch(allAnimalsProvider).whenData((list) => [for (final a in list) (a.id, a.name == null || a.name!.isEmpty ? a.tagNumber : '${a.tagNumber} · ${a.name}')])
        : ref.watch(landParcelsProvider).whenData((list) => [for (final p in list) (p.id, p.name)]);
    return options.when(
      loading: () => const LinearProgressIndicator(),
      error: (error, _) => Text(apiErrorMessage(error, l10n.scFailed('-')), style: const TextStyle(color: Color(0xFFFF8A80))),
      data: (items) {
        if (items.isEmpty) return Text(isAnimal ? l10n.scNoAnimals : l10n.scNoLand, style: const TextStyle(color: ChawliColors.muted));
        return DropdownButtonFormField<String>(
          initialValue: _recordId,
          isExpanded: true,
          decoration: InputDecoration(labelText: isAnimal ? l10n.scPickAnimal : l10n.scPickLand, helperText: l10n.scChooseRecord),
          items: [for (final (id, label) in items) DropdownMenuItem(value: id, child: Text(label, overflow: TextOverflow.ellipsis))],
          onChanged: (value) => setState(() => _recordId = value),
        );
      },
    );
  }
}

class _ProblemCard extends StatelessWidget {
  const _ProblemCard({required this.message, required this.onDismiss});
  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Chawli3D(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.no_photography_rounded, color: Color(0xFFF2B84B)),
            const SizedBox(width: 10),
            Expanded(child: Text(message, style: const TextStyle(color: ChawliColors.cream, height: 1.4))),
            IconButton(onPressed: onDismiss, tooltip: MaterialLocalizations.of(context).closeButtonTooltip, icon: const Icon(Icons.close_rounded)),
          ],
        ),
      ),
    );
  }
}

class _CodesCard extends StatelessWidget {
  const _CodesCard({required this.codes});
  final List<String> codes;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Chawli3D(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(codes.isEmpty ? l10n.scNoCodes : l10n.scCodesFound, style: const TextStyle(color: ChawliColors.goldHi, fontWeight: FontWeight.w700)),
          for (final code in codes) ...[
            const SizedBox(height: 10),
            SelectableText(code, textDirection: TextDirection.ltr, style: const TextStyle(color: ChawliColors.text)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: code));
                    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.scCopied)));
                  },
                  icon: const Icon(Icons.copy_rounded),
                  label: Text(l10n.scCopy),
                ),
                if (Uri.tryParse(code)?.isScheme('https') == true || Uri.tryParse(code)?.isScheme('http') == true)
                  OutlinedButton.icon(
                    onPressed: () => launchUrl(Uri.parse(code), mode: LaunchMode.externalApplication),
                    icon: const Icon(Icons.open_in_new_rounded),
                    label: Text(l10n.scOpenLink),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

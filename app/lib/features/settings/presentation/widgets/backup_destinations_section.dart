import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/accounting/accounting_controller.dart';
import '../../../../core/api/api_error.dart';
import '../../../../core/backup/backup.dart';
import '../../../../core/backup/backup_destinations.dart';
import '../../../../core/backup/storage/backup_storage_provider.dart';
import '../../../../core/backup/storage/device_backup_providers.dart';
import '../../../../core/l10n/active_locale.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/chawli_theme.dart';
import '../../../../core/widgets/chawli_page.dart';
import '../../../../core/workspace/workspace_models.dart';
import 'backup_destination_labels.dart';
import 'backup_section.dart' show afterBackupRestore, deviceBackupFileName;
import 'destination_form_dialog.dart';
import 'remote_backups_dialog.dart';

/// Where a workspace sends extra copies of its backups: cloud drives, a NAS, FTP/SFTP, a server
/// folder — and a folder on this device. Every destination is set up, tested and used the same way.
class BackupDestinationsSection extends ConsumerStatefulWidget {
  const BackupDestinationsSection({super.key, required this.isOwner});
  final bool isOwner;

  @override
  ConsumerState<BackupDestinationsSection> createState() => _BackupDestinationsSectionState();
}

class _BackupDestinationsSectionState extends ConsumerState<BackupDestinationsSection> {
  bool _busy = false;

  void _snack(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  /// Runs one action with the busy spinner, showing a clean message if it fails (never a raw error).
  Future<void> _run(Future<void> Function() action) async {
    final fallback = context.l10n.errServer;
    setState(() => _busy = true);
    try {
      await action();
    } catch (error) {
      if (mounted) _snack(apiErrorMessage(error, fallback));
    } finally {
      refreshBackupDestinations(ref);
      if (mounted) setState(() => _busy = false);
    }
  }

  String _workspace() => requireWorkspaceIdFromWidget(ref);
  BackupDestinationRepository get _repo => ref.read(backupDestinationRepositoryProvider);

  String _testMessage(ConnectionTestResult result) {
    final l10n = context.l10n;
    if (result.ok) return l10n.bdTestOk;
    return activeLanguageCode == 'en' ? l10n.bdTestFailedDetail(result.message) : l10n.bdTestFailed;
  }

  // --- Server destinations -----------------------------------------------------------

  Future<void> _add(List<BackupProviderInfo> catalog) async {
    final l10n = context.l10n;
    final picked = await showModalBottomSheet<BackupProviderInfo>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(sheetContext).size.height * 0.8),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              Text(l10n.bdAddTitle, style: chawliSectionTitleStyle(Theme.of(sheetContext))),
              const SizedBox(height: 8),
              // Types the server can use come first; the ones it has not set up stay listed (with the reason) below them.
              for (final info in [...catalog.where((p) => p.available), ...catalog.where((p) => !p.available)])
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  enabled: info.available,
                  leading: Icon(backupProviderIcon(info.id)),
                  title: Text(backupProviderName(l10n, info.id, info)),
                  subtitle: info.available ? null : Text(activeLanguageCode == 'en' ? (info.unavailableReason ?? l10n.bdUnavailable) : l10n.bdUnavailable),
                  onTap: info.available ? () => Navigator.of(sheetContext).pop(info) : null,
                ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    if (picked.oauth) {
      await _signIn(picked);
    } else {
      await _edit(picked, null);
    }
  }

  Future<void> _edit(BackupProviderInfo info, BackupDestination? destination) async {
    DestinationSaveResult? result;
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => DestinationFormDialog(info: info, destination: destination, onSaved: (r) => result = r),
    );
    refreshBackupDestinations(ref);
    if (saved != true || !mounted) return;
    final test = result?.test;
    _snack(test == null ? context.l10n.bdSaved : (test.ok ? context.l10n.bdSavedAndWorks : context.l10n.bdSavedButFailed));
  }

  /// Opens the provider's sign-in page in the browser; the server finishes the sign-in when the browser comes back to it.
  Future<void> _signIn(BackupProviderInfo info) => _run(() async {
    final l10n = context.l10n;
    final url = await _repo.startOAuth(_workspace(), info.id);
    final opened = await ref.read(backupUrlOpenerProvider)(Uri.parse(url));
    if (!opened) {
      if (mounted) _snack(l10n.bdOauthOpenFailed);
      return;
    }
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.bdOauthTitle),
        content: Text(l10n.bdOauthBody),
        actions: [FilledButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(l10n.bdOauthDone))],
      ),
    );
    final destinations = await _repo.list(_workspace());
    final connected = destinations.any((d) => d.providerId == info.id && d.isConnected);
    if (mounted) _snack(connected ? l10n.bdTestOk : l10n.bdStatusNeedsSignIn);
  });

  Future<void> _test(BackupDestination d) => _run(() async {
    final outcome = await _repo.test(_workspace(), d.id);
    if (mounted) _snack(_testMessage(outcome.result));
  });

  Future<void> _sendLatest(BackupDestination d) => _run(() async {
    final latest = ref.read(backupStatusProvider).value?.lastSuccessfulBackup;
    if (latest == null) {
      _snack(context.l10n.bdNoBackupYet);
      return;
    }
    final outcome = await _repo.uploadExisting(_workspace(), d.id, latest.id);
    if (!mounted) return;
    _snack(outcome.ok ? context.l10n.bdSent : (activeLanguageCode == 'en' ? (outcome.error ?? context.l10n.errServer) : context.l10n.errServer));
  });

  Future<void> _toggle(BackupDestination d) => _run(() async {
    await _repo.setActive(_workspace(), d.id, !d.isActive);
  });

  Future<void> _disconnect(BackupDestination d) async {
    final l10n = context.l10n;
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.bdDisconnectTitle),
        content: Text(l10n.bdDisconnectBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(l10n.bdDisconnect)),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    await _run(() async {
      await _repo.disconnect(_workspace(), d.id);
      if (mounted) _snack(l10n.bdDisconnected);
    });
  }

  Future<void> _browse(BackupDestination d, BackupProviderInfo? info) async {
    final l10n = context.l10n;
    final registry = await ref.read(backupProviderRegistryProvider.future);
    final provider = registry.find(d.id);
    if (provider == null || !mounted) return;
    await _openBrowser(provider, backupProviderName(l10n, d.providerId, info), canRestore: widget.isOwner);
  }

  Future<void> _openBrowser(BackupStorageProvider provider, String title, {required bool canRestore}) async {
    final restored = await showDialog<Workspace>(
      context: context,
      builder: (_) => RemoteBackupsDialog(provider: provider, title: title, canRestore: canRestore),
    );
    if (restored != null && mounted) await afterBackupRestore(context, ref, restored);
  }

  Future<void> _onAction(String action, BackupDestination d, BackupProviderInfo? info) async {
    switch (action) {
      case 'test':
        await _test(d);
      case 'edit':
        if (info != null) await _edit(info, d);
      case 'signin':
        if (info != null) await _signIn(info);
      case 'send':
        await _sendLatest(d);
      case 'browse':
        await _browse(d, info);
      case 'toggle':
        await _toggle(d);
      case 'disconnect':
        await _disconnect(d);
    }
  }

  // --- This device ---------------------------------------------------------------------

  BackupItem? _latest() => ref.read(backupStatusProvider).value?.lastSuccessfulBackup;

  Future<void> _chooseFolder() async {
    final l10n = context.l10n;
    final picked = await FilePicker.getDirectoryPath();
    if (picked == null || !mounted) return;
    final result = await DeviceFolderBackupProvider(Directory(picked), ref.read(backupRepositoryProvider)).testConnection();
    if (!mounted) return;
    if (!result.ok) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: Icon(Icons.error_rounded, color: ChawliColors.fail),
          title: Text(l10n.bdFolderBad),
          content: Text(activeLanguageCode == 'en' ? '${l10n.bdFolderBadBody}\n\n${l10n.bdFolderBadDetail(result.message)}' : l10n.bdFolderBadBody),
          actions: [FilledButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(l10n.commonOk))],
        ),
      );
      return;
    }
    await ref.read(deviceBackupFolderProvider.notifier).choose(picked);
    if (mounted) _snack(l10n.bdFolderOk);
  }

  Future<void> _copyLatestToFolder(String folder) => _run(() async {
    final latest = _latest();
    if (latest == null) {
      _snack(context.l10n.bdNoBackupYet);
      return;
    }
    final repo = ref.read(backupRepositoryProvider);
    final ws = _workspace();
    final stored = await DeviceFolderBackupProvider(Directory(folder), repo).uploadBackup(
      backupId: latest.id,
      fileName: deviceBackupFileName(latest),
      readBytes: () => repo.download(ws, latest.id),
    );
    if (mounted) _snack(context.l10n.bdCopiedDevice('$folder${Platform.pathSeparator}${stored.name}'));
  });

  Future<void> _saveToCard() => _run(() async {
    final latest = _latest();
    if (latest == null) {
      _snack(context.l10n.bdNoBackupYet);
      return;
    }
    final repo = ref.read(backupRepositoryProvider);
    final ws = _workspace();
    try {
      await SystemPickerBackupProvider(repo).uploadBackup(backupId: latest.id, fileName: deviceBackupFileName(latest), readBytes: () => repo.download(ws, latest.id));
      if (mounted) _snack(context.l10n.bdSavedCard);
    } on FileSystemException {
      // The owner closed the system dialog without choosing a place: nothing to report.
    }
  });

  Future<void> _restoreFromFolder(String folder) => _openBrowser(
    DeviceFolderBackupProvider(Directory(folder), ref.read(backupRepositoryProvider)),
    context.l10n.bdThisDevice,
    canRestore: widget.isOwner,
  );

  // --- Layout ------------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final destinations = ref.watch(backupDestinationsProvider);
    ref.watch(backupStatusProvider); // keeps "latest backup" loaded for Send / Copy even if no sibling watches it
    final catalog = ref.watch(backupProviderCatalogProvider).value ?? const <BackupProviderInfo>[];
    final byId = {for (final p in catalog) p.id: p};
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(l10n.bdTitle, style: chawliSectionTitleStyle(Theme.of(context)))),
                if (_busy) const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
              ],
            ),
            const SizedBox(height: 4),
            Text(l10n.bdHelp, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 4),
            Text(l10n.bdAutoNote, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            destinations.when(
              loading: () => const LinearProgressIndicator(),
              error: (error, _) => Text(apiErrorMessage(error, l10n.bdLoadFailed)),
              data: (list) => list.isEmpty
                  ? Text(l10n.bdNone)
                  : Column(
                      children: [
                        for (final d in list)
                          _DestinationTile(
                            destination: d,
                            info: byId[d.providerId],
                            isOwner: widget.isOwner,
                            busy: _busy,
                            onAction: (action) => _onAction(action, d, byId[d.providerId]),
                          ),
                      ],
                    ),
            ),
            if (widget.isOwner) ...[
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: FilledButton.tonalIcon(
                  onPressed: _busy || catalog.isEmpty ? null : () => _add(catalog),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.bdAdd),
                ),
              ),
            ],
            const Divider(height: 28),
            _deviceBlock(context),
          ],
        ),
      ),
    );
  }

  Widget _deviceBlock(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    if (kIsWeb) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.devices_rounded),
          const SizedBox(width: 12),
          Expanded(child: Text(l10n.bdDeviceWeb)),
        ],
      );
    }
    final folder = ref.watch(deviceBackupFolderProvider).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(Icons.devices_rounded),
            const SizedBox(width: 12),
            Expanded(child: Text(l10n.bdThisDevice, style: theme.textTheme.titleSmall)),
          ],
        ),
        const SizedBox(height: 4),
        Text(l10n.bdDeviceHelp, style: theme.textTheme.bodySmall),
        const SizedBox(height: 8),
        // The folder path is technical text: left to right, wraps instead of overflowing.
        Text(folder ?? l10n.bdFolderNone, textDirection: folder == null ? null : TextDirection.ltr, style: theme.textTheme.bodyMedium?.copyWith(color: folder == null ? ChawliColors.muted : null)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(onPressed: _busy ? null : _chooseFolder, icon: const Icon(Icons.folder_open_rounded), label: Text(l10n.bdChooseFolder)),
            if (folder != null) ...[
              OutlinedButton.icon(onPressed: _busy ? null : () => _copyLatestToFolder(folder), icon: const Icon(Icons.file_copy_rounded), label: Text(l10n.bdCopyLatestHere)),
              if (widget.isOwner) OutlinedButton.icon(onPressed: _busy ? null : () => _restoreFromFolder(folder), icon: const Icon(Icons.settings_backup_restore_rounded), label: Text(l10n.bdRestoreHere)),
              TextButton(onPressed: _busy ? null : () => ref.read(deviceBackupFolderProvider.notifier).clear(), child: Text(l10n.bdClearFolder)),
            ],
            OutlinedButton.icon(onPressed: _busy ? null : _saveToCard, icon: const Icon(Icons.sd_card_rounded), label: Text(l10n.bdSaveToCard)),
          ],
        ),
      ],
    );
  }
}

class _DestinationTile extends StatelessWidget {
  const _DestinationTile({required this.destination, required this.info, required this.isOwner, required this.busy, required this.onAction});
  final BackupDestination destination;
  final BackupProviderInfo? info;
  final bool isOwner;
  final bool busy;
  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final d = destination;
    final name = d.label?.isNotEmpty == true ? d.label! : backupProviderName(l10n, d.providerId, info);
    final color = destinationStatusColor(d);
    final needsSignIn = info?.oauth == true && (d.needsSignIn || d.hasProblem);
    final detail = d.accountLabel ?? (d.hasProblem && activeLanguageCode == 'en' ? d.lastError : null);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(top: 2), child: Icon(backupProviderIcon(d.providerId))),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: theme.textTheme.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Icon(d.isConnected && d.isActive ? Icons.check_circle_rounded : d.hasProblem ? Icons.error_rounded : Icons.circle_outlined, size: 14, color: color),
                    Text(destinationStatusLabel(l10n, d), style: theme.textTheme.bodySmall?.copyWith(color: color)),
                  ],
                ),
                // Account e-mails and server messages are technical text: left to right, may wrap.
                if (detail != null) Text(detail, textDirection: TextDirection.ltr, style: theme.textTheme.bodySmall, maxLines: 3, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: l10n.seBkActions,
            enabled: !busy,
            onSelected: onAction,
            itemBuilder: (_) => [
              if (needsSignIn && isOwner) PopupMenuItem(value: 'signin', child: Text(d.needsSignIn ? l10n.bdSignIn : l10n.bdSignInAgain)),
              PopupMenuItem(value: 'test', child: Text(l10n.bdTest)),
              if (isOwner && (info?.fields.isNotEmpty ?? false)) PopupMenuItem(value: 'edit', child: Text(l10n.bdEdit)),
              if (!d.needsSignIn) PopupMenuItem(value: 'send', child: Text(l10n.bdSendLatest)),
              if (!d.needsSignIn) PopupMenuItem(value: 'browse', child: Text(l10n.bdBrowse)),
              if (isOwner) PopupMenuItem(value: 'toggle', child: Text(d.isActive ? l10n.bdPause : l10n.bdResume)),
              if (isOwner) PopupMenuItem(value: 'disconnect', child: Text(l10n.bdDisconnect)),
            ],
          ),
        ],
      ),
    );
  }
}

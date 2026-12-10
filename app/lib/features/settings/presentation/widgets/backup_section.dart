import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/accounting/accounting_controller.dart';
import '../../../../core/api/api_error.dart';
import '../../../../core/backup/backup.dart';
import '../../../../core/backup/backup_destinations.dart';
import '../../../../core/backup/storage/device_backup_providers.dart';
import '../../../../core/documents/documents.dart';
import '../../../../core/l10n/active_locale.dart';
import '../../../../core/l10n/date_l10n.dart';
import '../../../../core/l10n/domain_labels.dart';
import '../../../../core/notifications/notifications.dart';
import '../../../../core/workspace/workspace_controller.dart';
import '../../../../core/workspace/workspace_models.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/chawli_theme.dart';
import '../../../../core/widgets/chawli_page.dart';

/// After a restore: offers to open the NEW workspace; the current one stays selected otherwise.
Future<void> afterBackupRestore(BuildContext context, WidgetRef ref, Workspace restored) async {
  refreshNotifications(ref);
  if (!context.mounted) return;
  final open = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(dialogContext.l10n.seBkRestoredTitle),
      content: Text(dialogContext.l10n.seBkRestoredBody(restored.name)),
      actions: [
        TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(dialogContext.l10n.seBkStay)),
        FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(dialogContext.l10n.seBkOpen)),
      ],
    ),
  );
  if (open == true) {
    await ref.read(workspaceControllerProvider.notifier).reloadAndSelect(restored.id);
    if (context.mounted) context.go('/dashboard');
  } else {
    final current = ref.read(workspaceControllerProvider);
    if (current is WorkspaceSelected) await ref.read(workspaceControllerProvider.notifier).reloadAndSelect(current.workspace.id);
  }
}

/// Backup & restore for OWNER/ADMIN. Restoring always creates a new
/// workspace; the current one is never overwritten.
class BackupSection extends ConsumerStatefulWidget {
  const BackupSection({super.key, required this.isOwner});
  final bool isOwner;

  @override
  ConsumerState<BackupSection> createState() => _BackupSectionState();
}

class _BackupSectionState extends ConsumerState<BackupSection> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action, {String? success}) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await action();
      if (success != null) messenger.showSnackBar(SnackBar(content: Text(success)));
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.errServer))));
    } finally {
      refreshBackups(ref);
      refreshBackupDestinations(ref);
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Makes a backup on the server (which also copies it to every active destination), then to the chosen device folder.
  Future<void> _backupNow() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(backupRepositoryProvider);
    final ws = requireWorkspaceIdFromWidget(ref);
    setState(() => _busy = true);
    try {
      final item = await repo.create(ws);
      final outcomes = item.destinationOutcomes;
      final failed = outcomes.where((o) => !o.ok).length;
      var message = outcomes.isEmpty
          ? l10n.seBkDone
          : failed == 0
              ? l10n.bdBackupDoneCopies(outcomes.length, outcomes.length)
              : l10n.bdBackupDoneSomeFailed(failed);
      final folder = kIsWeb ? null : ref.read(deviceBackupFolderProvider).value;
      if (folder != null) {
        try {
          final provider = DeviceFolderBackupProvider(Directory(folder), repo);
          await provider.uploadBackup(backupId: item.id, fileName: deviceBackupFileName(item), readBytes: () => repo.download(ws, item.id));
        } on Object {
          message = '$message ${l10n.bdFolderBad}.';
        }
      }
      messenger.showSnackBar(SnackBar(content: Text(message)));
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.errServer))));
    } finally {
      refreshBackups(ref);
      refreshBackupDestinations(ref);
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _afterRestore(Workspace restored) => afterBackupRestore(context, ref, restored);

  Future<bool> _confirm(String title, String body, String action) async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(title),
            content: Text(body),
            actions: [
              TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(context.l10n.commonCancel)),
              FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(action)),
            ],
          ),
        ) ==
        true;
  }

  Future<void> _onAction(String action, BackupItem b) async {
    final l10n = context.l10n;
    final repo = ref.read(backupRepositoryProvider);
    final ws = requireWorkspaceIdFromWidget(ref);
    switch (action) {
      case 'verify':
        await _run(() async {
          final result = await repo.verify(ws, b.id);
          if (!mounted) return;
          await showDialog<void>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              icon: Icon(result.valid ? Icons.verified_rounded : Icons.error_rounded, color: result.valid ? ChawliColors.ok : ChawliColors.fail),
              title: Text(result.valid ? l10n.seBkValid : l10n.seBkInvalid),
              content: Text(result.valid ? l10n.seBkValidBody : (activeLanguageCode == 'en' ? result.errors.join('\n') : l10n.seBkInvalidBody)),
              actions: [FilledButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(l10n.commonOk))],
            ),
          );
        });
      case 'download':
        await _run(() async {
          final bytes = await repo.download(ws, b.id);
          final day = b.startedAt.toIso8601String().substring(0, 10);
          await FilePicker.saveFile(fileName: 'tangent-backup-$day.tsmbak', bytes: bytes, mimeType: 'application/octet-stream');
        });
      case 'share':
        await _run(() async {
          final bytes = await repo.download(ws, b.id);
          final day = b.startedAt.toIso8601String().substring(0, 10);
          await SharePlus.instance.share(
            ShareParams(
              files: [XFile.fromData(bytes, mimeType: 'application/octet-stream')],
              fileNameOverrides: ['tangent-backup-$day.tsmbak'],
              subject: l10n.seBkShareSubject(day),
              text: l10n.seBkShareText(day),
            ),
          );
        });
      case 'restore':
        if (!await _confirm(
          l10n.seBkRestoreTitle,
          l10n.seBkRestoreBody,
          l10n.seBkRestore,
        )) {
          return;
        }
        await _run(() async {
          final restored = await repo.restore(ws, b.id);
          await _afterRestore(restored);
        });
      case 'delete':
        if (!await _confirm(l10n.seBkDeleteTitle, l10n.seBkDeleteBody, l10n.commonDelete)) return;
        await _run(() => repo.delete(ws, b.id), success: l10n.seBkDeleted);
    }
  }

  Future<void> _restoreFromFile() async {
    final picked = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: ['tsmbak']);
    if (picked == null) return;
    await _run(() async {
      final restored = await ref.read(backupRepositoryProvider).restoreFromFile(await picked.readAsBytes(), picked.name);
      await _afterRestore(restored);
    });
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(backupStatusProvider);
    final backups = ref.watch(backupListProvider);
    final now = DateTime.now();
    final lastSuccessful = status.value?.lastSuccessfulBackup;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(context.l10n.seBkTitle, style: chawliSectionTitleStyle(Theme.of(context)))),
                if (_busy) const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              context.l10n.seBkHelp,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Text(
              context.l10n.seBkManual,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 12),
            status.when(
              loading: () => const LinearProgressIndicator(),
              error: (error, _) => Text(apiErrorMessage(error, context.l10n.seBkStatusFailed)),
              data: (s) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    s.lastSuccessfulBackup == null
                        ? context.l10n.seBkNone
                        : context.l10n.seBkLast(timeAgoL10n(context.l10n, s.lastSuccessfulBackup!.startedAt, now), s.backupCount, formatFileSizeL10n(context.l10n, s.backupBytes)),
                  ),
                  if (s.lastBackup != null && s.lastBackup!.status == 'FAILED')
                    Text(activeLanguageCode == 'en' ? context.l10n.seBkLatestFailedDetail(s.lastBackup!.error ?? '') : context.l10n.seBkLatestFailed, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.l10n.seBkAuto),
                    subtitle: Text(context.l10n.seBkKeeps(s.retention)),
                    value: s.autoBackupEnabled,
                    onChanged: _busy
                        ? null
                        : (v) => _run(() => ref.read(backupRepositoryProvider).updateSettings(requireWorkspaceIdFromWidget(ref), autoBackupEnabled: v)),
                  ),
                  Row(
                    children: [
                      Text(context.l10n.seBkKeepCount),
                      DropdownButton<int>(
                        value: s.retention,
                        items: [for (final n in {1, 3, 7, 14, 30, s.retention}.toList()..sort()) DropdownMenuItem(value: n, child: Text('$n'))],
                        onChanged: _busy
                            ? null
                            : (v) => _run(() => ref.read(backupRepositoryProvider).updateSettings(requireWorkspaceIdFromWidget(ref), retention: v)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: _busy ? null : _backupNow,
                  icon: const Icon(Icons.backup_rounded),
                  label: Text(context.l10n.seBkNow),
                ),
                OutlinedButton.icon(
                  onPressed: _busy || lastSuccessful == null ? null : () => _onAction('share', lastSuccessful),
                  icon: const Icon(Icons.ios_share_rounded),
                  label: Text(context.l10n.seBkShareLatest),
                ),
                if (widget.isOwner)
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _restoreFromFile,
                    icon: const Icon(Icons.settings_backup_restore_rounded),
                    label: Text(context.l10n.seBkFromFile),
                  ),
              ],
            ),
            const Divider(height: 24),
            backups.when(
              loading: () => const SizedBox.shrink(),
              error: (error, _) => Text(apiErrorMessage(error, context.l10n.seBkListFailed)),
              data: (list) => list.isEmpty
                  ? Text(context.l10n.seBkListEmpty)
                  : Column(
                      children: [
                        for (final b in list.take(10))
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(b.isCompleted ? Icons.cloud_done_rounded : (b.status == 'FAILED' ? Icons.cloud_off_rounded : Icons.cloud_sync_rounded)),
                            title: Text('${formatDateL10n(context.l10n.localeName, b.startedAt)} · ${enumLabel(context.l10n, b.trigger)}${b.sizeBytes != null ? ' · ${formatFileSizeL10n(context.l10n, b.sizeBytes!)}' : ''}'),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(activeLanguageCode == 'en' ? (b.isCompleted ? b.summary : (b.error ?? enumLabel(context.l10n, b.status))) : enumLabel(context.l10n, b.status)),
                                if (b.isCompleted && b.copies.isNotEmpty)
                                  Text(
                                    [
                                      if (b.copiesOk > 0) context.l10n.bdCopiedTo(b.copiesOk),
                                      if (b.copiesFailed > 0) context.l10n.bdCopyFailedCount(b.copiesFailed),
                                    ].join(' · '),
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: b.copiesFailed > 0 ? ChawliColors.warn : ChawliColors.muted),
                                  ),
                              ],
                            ),
                            trailing: !b.isCompleted
                                ? null
                                : PopupMenuButton<String>(
                                    tooltip: context.l10n.seBkActions,
                                    enabled: !_busy,
                                    onSelected: (action) => _onAction(action, b),
                                    itemBuilder: (_) => [
                                      PopupMenuItem(value: 'verify', child: Text(context.l10n.seBkVerify)),
                                      PopupMenuItem(value: 'download', child: Text(context.l10n.commonDownload)),
                                      PopupMenuItem(value: 'share', child: Text(context.l10n.seBkShare)),
                                      if (widget.isOwner) PopupMenuItem(value: 'restore', child: Text(context.l10n.seBkRestoreNew)),
                                      if (widget.isOwner) PopupMenuItem(value: 'delete', child: Text(context.l10n.commonDelete)),
                                    ],
                                  ),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The file name used for a copy of [backup] in a device folder or on an SD card.
String deviceBackupFileName(BackupItem backup) => 'chawli-backup-${backup.startedAt.toIso8601String().substring(0, 10)}-${backup.id.substring(0, 8)}$backupFileExtension';

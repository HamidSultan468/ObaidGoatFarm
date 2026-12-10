import 'package:flutter/material.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/backup/storage/backup_storage_provider.dart';
import '../../../../core/documents/documents.dart';
import '../../../../core/l10n/date_l10n.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/workspace/workspace_models.dart';

/// The backups found at one storage target (a cloud drive, a NAS, a device folder). The owner
/// picks one to restore; it is verified first and always restored into a NEW workspace.
/// Pops with the new [Workspace] when a restore happened.
class RemoteBackupsDialog extends StatefulWidget {
  const RemoteBackupsDialog({super.key, required this.provider, required this.title, required this.canRestore});
  final BackupStorageProvider provider;
  final String title;
  final bool canRestore;

  @override
  State<RemoteBackupsDialog> createState() => _RemoteBackupsDialogState();
}

class _RemoteBackupsDialogState extends State<RemoteBackupsDialog> {
  late final Future<List<StoredBackup>> _future = widget.provider.listBackups();
  String? _restoring;
  String? _error;

  Future<void> _restore(StoredBackup backup) async {
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.seBkRestoreTitle),
        content: Text(l10n.seBkRestoreBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(l10n.seBkRestore)),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _restoring = backup.ref;
      _error = null;
    });
    try {
      final restored = await widget.provider.restoreBackup(backup.ref);
      navigator.pop(restored);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _restoring = null;
        _error = apiErrorMessage(error, l10n.errServer);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 420,
        child: FutureBuilder<List<StoredBackup>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: LinearProgressIndicator());
            }
            if (snapshot.hasError) return Text(apiErrorMessage(snapshot.error!, l10n.bdRemoteFailed));
            final backups = snapshot.data!;
            if (backups.isEmpty) return Text(l10n.bdRemoteEmpty);
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.bdRestoreHint, style: Theme.of(context).textTheme.bodySmall),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ],
                const SizedBox(height: 8),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final b in backups)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.inventory_2_rounded),
                          // File names are technical text: always left to right.
                          title: Text(b.name, textDirection: TextDirection.ltr, maxLines: 2, overflow: TextOverflow.ellipsis),
                          subtitle: Text([
                            if (b.modifiedAt != null) formatDateL10n(l10n.localeName, b.modifiedAt!),
                            if (b.sizeBytes > 0) formatFileSizeL10n(l10n, b.sizeBytes),
                          ].join(' · ')),
                          trailing: !widget.canRestore
                              ? null
                              : _restoring == b.ref
                                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                                  : IconButton(
                                      tooltip: l10n.seBkRestore,
                                      icon: const Icon(Icons.settings_backup_restore_rounded),
                                      onPressed: _restoring != null ? null : () => _restore(b),
                                    ),
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
      actions: [TextButton(onPressed: _restoring != null ? null : () => Navigator.of(context).pop(), child: Text(l10n.commonClose))],
    );
  }
}

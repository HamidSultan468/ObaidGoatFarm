import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/secure_storage_provider.dart';
import '../../../../core/backup/backup.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../accounts/presentation/widgets/record_transaction_dialog.dart';
import '../../../crops/presentation/crops_screen.dart';
import '../../../goat_farm/presentation/widgets/animal_dialogs.dart';
import '../../../staff/presentation/widgets/invite_member_dialog.dart';
import '../../../../core/theme/chawli_theme.dart';
import '../../../../core/widgets/chawli_3d.dart';

/// Quick-action tiles on the dashboard (and behind the phone bar's "+").
/// Every tile is backed by a real, already-built feature — the reference
/// mockup's voice-command tile is not built anywhere in this app (see
/// AI_AUTOMATION.md), so it is deliberately left out rather than added as a
/// non-functional button.
const _orderKey = 'quick_actions_order';

class QuickActionsCard extends ConsumerStatefulWidget {
  const QuickActionsCard({super.key, required this.workspaceId});

  final String workspaceId;

  @override
  ConsumerState<QuickActionsCard> createState() => _QuickActionsCardState();
}

class _QuickActionsCardState extends ConsumerState<QuickActionsCard> {
  bool _backingUp = false;
  bool _arranging = false;
  List<String> _order = const [];

  @override
  void initState() {
    super.initState();
    ref.read(secureStorageProvider).read(_orderKey).then((saved) {
      if (mounted && saved != null) setState(() => _order = saved.split(',').where((e) => e.isNotEmpty).toList());
    });
  }

  void _move(String draggedId, String targetId, List<String> currentIds) {
    if (draggedId == targetId) return;
    final ids = [...currentIds]..remove(draggedId);
    ids.insert(ids.indexOf(targetId), draggedId);
    setState(() => _order = ids);
    ref.read(secureStorageProvider).write(_orderKey, ids.join(','));
  }

  Future<void> _backUpNow() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    setState(() => _backingUp = true);
    try {
      await ref.read(backupRepositoryProvider).create(widget.workspaceId);
      refreshBackups(ref);
      messenger.showSnackBar(SnackBar(content: Text(l10n.backupCompleted)));
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.couldNotBackUp))));
    } finally {
      if (mounted) setState(() => _backingUp = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tiles = [
      _QuickAction(
        id: 'income',
        icon: Icons.arrow_downward_rounded,
        label: l10n.qaNewIncome,
        onTap: () => showDialog<void>(context: context, builder: (_) => const RecordTransactionDialog(kind: TransactionKind.income)),
      ),
      _QuickAction(
        id: 'expense',
        icon: Icons.arrow_upward_rounded,
        label: l10n.qaNewExpense,
        onTap: () => showDialog<void>(context: context, builder: (_) => const RecordTransactionDialog(kind: TransactionKind.expense)),
      ),
      _QuickAction(
        id: 'goat',
        icon: Icons.pets_rounded,
        label: l10n.qaAddGoat,
        onTap: () => showDialog<void>(context: context, builder: (_) => const AddAnimalDialog()),
      ),
      _QuickAction(
        id: 'crop',
        icon: Icons.grass_rounded,
        label: l10n.qaAddCrop,
        onTap: () => showDialog<void>(context: context, builder: (_) => const AddCropDialog()),
      ),
      _QuickAction(
        id: 'scan',
        icon: Icons.document_scanner_rounded,
        label: l10n.qaScanDocument,
        onTap: () => context.go('/ai-assistant'),
      ),
      _QuickAction(id: 'calc', icon: Icons.calculate_rounded, label: l10n.navCalculator, onTap: () => context.go('/calculator')),
      _QuickAction(id: 'reports', icon: Icons.insights_rounded, label: l10n.navReports, onTap: () => context.go('/reports')),
      _QuickAction(
        id: 'invite',
        icon: Icons.person_add_alt_rounded,
        label: l10n.qaInviteMember,
        onTap: () => showInviteMemberDialog(context, ref, widget.workspaceId),
      ),
      _QuickAction(
        id: 'backup',
        icon: Icons.cloud_upload_rounded,
        label: l10n.qaBackupNow,
        onTap: _backingUp ? null : _backUpNow,
        busy: _backingUp,
      ),
    ];

    final byId = {for (final t in tiles) t.id: t};
    final orderedIds = [..._order.where(byId.containsKey), ...byId.keys.where((id) => !_order.contains(id))];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Chawli3DIcon(Icons.bolt_rounded, size: 22),
                const SizedBox(width: 10),
                Expanded(child: Text(l10n.quickActions, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: ChawliColors.goldHi, fontWeight: FontWeight.w700))),
                TextButton.icon(
                  onPressed: () => setState(() => _arranging = !_arranging),
                  icon: Icon(_arranging ? Icons.check_rounded : Icons.open_with_rounded, size: 18),
                  label: Text(_arranging ? l10n.dbArrangeDone : l10n.dbArrange),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, box) {
                final columns = box.maxWidth < 300 ? 2 : 3;
                final width = (box.maxWidth - 12 * (columns - 1)) / columns;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final id in orderedIds)
                      SizedBox(
                        width: width,
                        height: _tileHeight,
                        child: _arranging
                            ? DragTarget<String>(
                                onWillAcceptWithDetails: (d) => d.data != id,
                                onAcceptWithDetails: (d) => _move(d.data, id, orderedIds),
                                builder: (context, candidates, _) => Draggable<String>(
                                  data: id,
                                  feedback: Material(color: Colors.transparent, child: SizedBox(width: width, height: _tileHeight, child: Opacity(opacity: 0.85, child: byId[id]!.asTile(context, arranging: true)))),
                                  childWhenDragging: Opacity(opacity: 0.3, child: byId[id]!.asTile(context, arranging: true)),
                                  child: DecoratedBox(
                                    decoration: candidates.isEmpty ? const BoxDecoration() : BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: Theme.of(context).colorScheme.primary, width: 2)),
                                    child: byId[id]!.asTile(context, arranging: true),
                                  ),
                                ),
                              )
                            : byId[id]!.asTile(context),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Room for a 26px icon and a two-line label (also in Urdu, which needs
/// taller lines).
const double _tileHeight = 104;

/// One tile. Neutral surface; only the icon carries the action's colour.
class _QuickAction {
  const _QuickAction({required this.id, required this.icon, required this.label, required this.onTap, this.busy = false});

  final String id;
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool busy;

  Widget asTile(BuildContext context, {bool arranging = false}) {
    // Raised leather tile with a gold rim and a 3D gold icon, the same
    // surface as the dashboard's module tiles.
    return Chawli3D(
      radius: 12,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      onTap: arranging || onTap == null ? null : onTap,
      semanticLabel: label,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            busy
                ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2))
                : Chawli3DIcon(arranging ? Icons.drag_indicator_rounded : icon, size: 26),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: ChawliColors.cream, height: 1.25),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/accounting/accounting_controller.dart';
import '../../../core/api/api_error.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_models.dart';
import '../../../core/farm/farm_controller.dart';
import '../../../core/farm/farm_models.dart';
import '../../../core/feed_logs/feed_logs.dart';
import '../../../core/l10n/date_l10n.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/theme/chawli_theme.dart';
import '../../../core/widgets/chawli_page.dart';
import '../../../core/widgets/error_retry_view.dart';
import '../../../core/widgets/form_dialog.dart';

String _animalLabel(Animal a) => (a.name == null || a.name!.isEmpty) ? a.tagNumber : '${a.tagNumber} · ${a.name}';

/// Date ranges offered as filters: today, 7 days, 30 days, all time.
enum FeedRange {
  today(1),
  week(7),
  month(30),
  all(null);

  const FeedRange(this.days);
  final int? days;
}

/// Feed log (DECISIONS.md D074): what each goat or group ate, filtered by
/// date and goat, with the total per day or per week.
class FeedLogScreen extends ConsumerStatefulWidget {
  const FeedLogScreen({super.key});

  @override
  ConsumerState<FeedLogScreen> createState() => _FeedLogScreenState();
}

class _FeedLogScreenState extends ConsumerState<FeedLogScreen> {
  FeedRange _range = FeedRange.week;
  String? _animalId;
  bool _byWeek = false;

  FeedLogFilter get _filter =>
      _range.days == null ? FeedLogFilter(animalId: _animalId) : FeedLogFilter.lastDays(_range.days!, animalId: _animalId);

  void _refresh() {
    ref.invalidate(feedLogsProvider);
    ref.invalidate(feedSummaryProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final filter = _filter;
    final logsAsync = ref.watch(feedLogsProvider(filter));
    final summaryAsync = ref.watch(feedSummaryProvider((filter, _byWeek)));
    final herd = ref.watch(herdProvider).value ?? const <Animal>[];

    String rangeLabel(FeedRange r) => switch (r) {
      FeedRange.today => l10n.flRangeToday,
      FeedRange.week => l10n.flRange7,
      FeedRange.month => l10n.flRange30,
      FeedRange.all => l10n.flRangeAll,
    };

    return RefreshIndicator(
      onRefresh: () async => _refresh(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          ChawliPageHeader(
            title: l10n.flTitle,
            subtitle: l10n.flSubtitle,
            actions: [
              FilledButton.icon(
                onPressed: () async {
                  final saved = await showDialog<bool>(context: context, builder: (_) => const FeedLogDialog());
                  if (saved == true) _refresh();
                },
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.flAdd),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final r in FeedRange.values)
                ChoiceChip(label: Text(rangeLabel(r)), selected: _range == r, onSelected: (_) => setState(() => _range = r)),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String?>(
            initialValue: _animalId,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.flGoatField),
            items: [
              DropdownMenuItem<String?>(value: null, child: Text(l10n.flAllGoats)),
              for (final animal in herd) DropdownMenuItem<String?>(value: animal.id, child: Text(_animalLabel(animal), overflow: TextOverflow.ellipsis)),
            ],
            onChanged: (value) => setState(() => _animalId = value),
          ),
          const SizedBox(height: 16),
          _TotalsCard(
            summaryAsync: summaryAsync,
            byWeek: _byWeek,
            onByWeek: (value) => setState(() => _byWeek = value),
          ),
          const SizedBox(height: 16),
          logsAsync.when(
            loading: () => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
            error: (error, _) => ErrorRetryView(
              message: apiErrorMessage(error, l10n.flLoadFailed),
              onRetry: _refresh,
              busy: logsAsync.isLoading,
            ),
            data: (logs) => logs.isEmpty
                ? ChawliEmptyState(icon: Icons.grass_rounded, message: l10n.flEmpty)
                : ChawliListPanel(
                    child: Column(
                      children: [
                        for (var i = 0; i < logs.length; i++) ...[
                          if (i > 0) const Divider(height: 1),
                          _FeedLogRow(log: logs[i], onChanged: _refresh),
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _TotalsCard extends StatelessWidget {
  const _TotalsCard({required this.summaryAsync, required this.byWeek, required this.onByWeek});
  final AsyncValue<FeedSummary> summaryAsync;
  final bool byWeek;
  final ValueChanged<bool> onByWeek;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final summary = summaryAsync.value;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.flTotalInRange, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 4),
            Text(
              summary == null ? '—' : l10n.flKg(summary.totalKg),
              style: chawliSectionTitleStyle(Theme.of(context)).copyWith(fontSize: 26),
            ),
            if (summary != null) Text(l10n.flEntries(summary.entries), style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: false, label: Text(l10n.flByDay)),
                ButtonSegment(value: true, label: Text(l10n.flByWeek)),
              ],
              selected: {byWeek},
              showSelectedIcon: false,
              onSelectionChanged: (s) => onByWeek(s.first),
            ),
            if (summary != null && summary.periods.isNotEmpty) ...[
              const SizedBox(height: 8),
              for (final p in summary.periods.take(8))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          summary.byWeek ? l10n.flWeekOf(formatDateL10n(l10n.localeName, p.period)) : formatDateL10n(l10n.localeName, p.period),
                          style: TextStyle(color: ChawliColors.cream),
                        ),
                      ),
                      Text(l10n.flKg(p.totalKg), style: TextStyle(color: ChawliColors.goldHi, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FeedLogRow extends ConsumerWidget {
  const _FeedLogRow({required this.log, required this.onChanged});
  final FeedLog log;
  final VoidCallback onChanged;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.flDeleteTitle),
        content: Text(l10n.flDeleteBody(log.quantityKg, log.feedType, formatDateL10n(l10n.localeName, log.logDate))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(l10n.commonDelete)),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(feedLogsRepositoryProvider).delete(workspaceId, log.id);
      onChanged();
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.flDeleteFailed))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final target = log.animalLabel ?? log.groupName ?? '';
    final hasNotes = log.notes != null && log.notes!.isNotEmpty;
    return ListTile(
      leading: const CircleAvatar(child: Icon(Icons.grass_rounded)),
      title: Text('${l10n.flKg(log.quantityKg)} · ${log.feedType}'),
      subtitle: Text(l10n.flRowSubtitle(target, formatDateL10n(l10n.localeName, log.logDate), log.givenBy) + (hasNotes ? '\n${log.notes}' : '')),
      isThreeLine: hasNotes,
      trailing: PopupMenuButton<String>(
        onSelected: (value) async {
          if (value == 'edit') {
            final saved = await showDialog<bool>(context: context, builder: (_) => FeedLogDialog(existing: log));
            if (saved == true) onChanged();
          } else if (context.mounted) {
            await _delete(context, ref);
          }
        },
        itemBuilder: (context) => [
          PopupMenuItem(value: 'edit', child: Text(l10n.commonEdit)),
          PopupMenuItem(value: 'delete', child: Text(l10n.commonDelete)),
        ],
      ),
    );
  }
}

final _quantityPattern = RegExp(r'^\d{1,8}(\.\d{1,2})?$');

/// Add or edit one feeding.
class FeedLogDialog extends ConsumerStatefulWidget {
  const FeedLogDialog({super.key, this.existing});
  final FeedLog? existing;

  @override
  ConsumerState<FeedLogDialog> createState() => _FeedLogDialogState();
}

class _FeedLogDialogState extends ConsumerState<FeedLogDialog> {
  late final _feedType = TextEditingController(text: widget.existing?.feedType ?? '');
  late final _quantity = TextEditingController(text: widget.existing?.quantityKg ?? '');
  late final _group = TextEditingController(text: widget.existing?.groupName ?? '');
  late final _notes = TextEditingController(text: widget.existing?.notes ?? '');
  late final TextEditingController _givenBy;
  late bool _forGroup = widget.existing?.groupName != null;
  late String? _animalId = widget.existing?.animalId;
  late DateTime _date = widget.existing?.logDate.toLocal() ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    final auth = ref.read(authControllerProvider);
    _givenBy = TextEditingController(text: widget.existing?.givenBy ?? (auth is AuthAuthenticated ? auth.profile.fullName : ''));
  }

  @override
  void dispose() {
    for (final c in [_feedType, _quantity, _group, _notes, _givenBy]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    final herdAsync = ref.watch(herdProvider);
    final editing = widget.existing != null;

    return FormDialog(
      title: editing ? l10n.flEditTitle : l10n.flAdd,
      submitLabel: editing ? l10n.commonSave : l10n.commonAdd,
      fallbackError: l10n.flSaveFailed,
      validate: () {
        if (!_forGroup && _animalId == null) return l10n.flNeedGoat;
        if (_forGroup && _group.text.trim().isEmpty) return l10n.flNeedGroup;
        if (_feedType.text.trim().isEmpty) return l10n.flNeedFeed;
        if (!_quantityPattern.hasMatch(_quantity.text.trim())) return l10n.flNeedQty;
        if (_givenBy.text.trim().isEmpty) return l10n.flNeedGivenBy;
        return null;
      },
      onSubmit: () async {
        final input = FeedLogInput(
          logDate: _date,
          animalId: _forGroup ? null : _animalId,
          groupName: _forGroup ? _group.text.trim() : null,
          feedType: _feedType.text.trim(),
          quantityKg: _quantity.text.trim(),
          givenBy: _givenBy.text.trim(),
          notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        );
        final repository = ref.read(feedLogsRepositoryProvider);
        if (editing) {
          await repository.update(workspaceId, widget.existing!.id, input);
        } else {
          await repository.create(workspaceId, input);
        }
      },
      children: [
        InkWell(
          onTap: () async {
            final picked = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2020), lastDate: DateTime.now());
            if (picked != null) setState(() => _date = picked);
          },
          child: InputDecorator(
            decoration: InputDecoration(labelText: l10n.commonDate),
            child: Text(formatDateL10n(l10n.localeName, _date)),
          ),
        ),
        const SizedBox(height: 12),
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(value: false, label: Text(l10n.flTargetGoat)),
            ButtonSegment(value: true, label: Text(l10n.flTargetGroup)),
          ],
          selected: {_forGroup},
          showSelectedIcon: false,
          onSelectionChanged: (s) => setState(() => _forGroup = s.first),
        ),
        const SizedBox(height: 12),
        if (_forGroup)
          TextField(controller: _group, decoration: InputDecoration(labelText: l10n.flGroupField, hintText: l10n.flGroupHint))
        else
          herdAsync.when(
            loading: () => const SizedBox(height: 56, child: Center(child: CircularProgressIndicator())),
            error: (_, _) => Text(l10n.mkHerdFailed),
            data: (herd) => DropdownButtonFormField<String>(
              initialValue: herd.any((a) => a.id == _animalId) ? _animalId : null,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.flGoatField),
              items: [for (final animal in herd) DropdownMenuItem(value: animal.id, child: Text(_animalLabel(animal), overflow: TextOverflow.ellipsis))],
              onChanged: (value) => setState(() => _animalId = value),
            ),
          ),
        const SizedBox(height: 8),
        TextField(controller: _feedType, decoration: InputDecoration(labelText: l10n.flFeedType, hintText: l10n.flFeedTypeHint)),
        TextField(
          controller: _quantity,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: l10n.flQuantity),
        ),
        TextField(controller: _givenBy, decoration: InputDecoration(labelText: l10n.flGivenBy)),
        TextField(controller: _notes, decoration: InputDecoration(labelText: l10n.flNotes), maxLines: 2),
      ],
    );
  }
}

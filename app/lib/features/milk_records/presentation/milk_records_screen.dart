import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/accounting/accounting_controller.dart';
import '../../../core/api/api_error.dart';
import '../../../core/farm/farm_controller.dart';
import '../../../core/farm/farm_models.dart';
import '../../../core/l10n/date_l10n.dart';
import '../../../core/milk_records/milk_records.dart';
import '../../../core/widgets/form_dialog.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/widgets/error_retry_view.dart';

String _animalLabel(Animal a) => (a.name == null || a.name!.isEmpty) ? a.tagNumber : '${a.tagNumber} · ${a.name}';

class MilkRecordsScreen extends ConsumerStatefulWidget {
  const MilkRecordsScreen({super.key});

  @override
  ConsumerState<MilkRecordsScreen> createState() => _MilkRecordsScreenState();
}

class _MilkRecordsScreenState extends ConsumerState<MilkRecordsScreen> {
  String? _animalFilter;

  @override
  Widget build(BuildContext context) {
    final recordsAsync = ref.watch(milkRecordsProvider(_animalFilter));
    final summaryAsync = ref.watch(milkSummaryProvider);
    final herdAsync = ref.watch(herdProvider);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(context.l10n.mkTitle, style: Theme.of(context).textTheme.headlineSmall)),
              FilledButton.icon(
                onPressed: () => showDialog<bool>(context: context, builder: (_) => const _AddMilkRecordDialog()),
                icon: const Icon(Icons.add_rounded),
                label: Text(context.l10n.mkAdd),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(context.l10n.mkSubtitle, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 16),
          summaryAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
            data: (summary) => Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(child: _SummaryStat(label: context.l10n.mkTotal30, value: context.l10n.mkLiters(summary.totalLiters))),
                    Expanded(child: _SummaryStat(label: context.l10n.mkAvgDay, value: context.l10n.mkLiters(summary.averagePerDay))),
                    Expanded(child: _SummaryStat(label: context.l10n.mkRecords, value: '${summary.recordCount}')),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          herdAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
            data: (herd) => Wrap(
              spacing: 8,
              children: [
                ChoiceChip(label: Text(context.l10n.mkAllAnimals), selected: _animalFilter == null, onSelected: (_) => setState(() => _animalFilter = null)),
                for (final animal in herd)
                  ChoiceChip(label: Text(_animalLabel(animal)), selected: _animalFilter == animal.id, onSelected: (_) => setState(() => _animalFilter = animal.id)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: recordsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, context.l10n.mkLoadFailed), onRetry: () => ref.invalidate(milkRecordsProvider(_animalFilter)), busy: recordsAsync.isLoading),
              data: (records) {
                if (records.isEmpty) return Center(child: Text(context.l10n.mkEmpty));
                final sorted = [...records]..sort((a, b) => b.recordDate.compareTo(a.recordDate));
                return ListView.separated(
                  itemCount: sorted.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) => _MilkRecordRow(record: sorted[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _MilkRecordRow extends ConsumerWidget {
  const _MilkRecordRow({required this.record});
  final MilkRecord record;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(milkRecordsRepositoryProvider).delete(workspaceId, record.id);
      ref.invalidate(milkRecordsProvider);
      ref.invalidate(milkSummaryProvider);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.mkDeleteFailed))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      leading: const CircleAvatar(child: Icon(Icons.water_drop_rounded)),
      title: Text(context.l10n.mkRowTitle(record.quantityL, record.animalLabel ?? record.animalId)),
      subtitle: Text(formatDateL10n(context.l10n.localeName, record.recordDate) + (record.notes != null && record.notes!.isNotEmpty ? ' · ${record.notes}' : '')),
      trailing: IconButton(tooltip: context.l10n.commonDelete, icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _delete(context, ref)),
    );
  }
}

class _AddMilkRecordDialog extends ConsumerStatefulWidget {
  const _AddMilkRecordDialog();

  @override
  ConsumerState<_AddMilkRecordDialog> createState() => _AddMilkRecordDialogState();
}

class _AddMilkRecordDialogState extends ConsumerState<_AddMilkRecordDialog> {
  final _quantity = TextEditingController();
  final _notes = TextEditingController();
  String? _animalId;
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    _quantity.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    final herdAsync = ref.watch(herdProvider);

    return FormDialog(
      title: context.l10n.mkAddTitle,
      submitLabel: context.l10n.commonAdd,
      validate: () {
        if (_animalId == null) return context.l10n.mkNeedAnimal;
        if (_quantity.text.trim().isEmpty) return context.l10n.mkNeedQty;
        return null;
      },
      onSubmit: () async {
        await ref.read(milkRecordsRepositoryProvider).create(
          workspaceId,
          animalId: _animalId!,
          recordDate: _date,
          quantityL: _quantity.text.trim(),
          notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        );
        ref.invalidate(milkRecordsProvider);
        ref.invalidate(milkSummaryProvider);
      },
      children: [
        herdAsync.when(
          loading: () => const SizedBox(height: 56, child: Center(child: CircularProgressIndicator())),
          error: (_, _) => Text(context.l10n.mkHerdFailed),
          data: (herd) => DropdownButtonFormField<String>(
            initialValue: _animalId,
            decoration: InputDecoration(labelText: context.l10n.mkAnimalField),
            items: [for (final animal in herd) DropdownMenuItem(value: animal.id, child: Text(_animalLabel(animal)))],
            onChanged: (value) => setState(() => _animalId = value),
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final picked = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2020), lastDate: DateTime.now());
            if (picked != null) setState(() => _date = picked);
          },
          child: InputDecorator(
            decoration: InputDecoration(labelText: context.l10n.commonDate),
            child: Text(formatDateL10n(context.l10n.localeName, _date)),
          ),
        ),
        const SizedBox(height: 8),
        TextField(controller: _quantity, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: context.l10n.mkQtyField)),
        TextField(controller: _notes, decoration: InputDecoration(labelText: context.l10n.mkNotesOptional)),
      ],
    );
  }
}

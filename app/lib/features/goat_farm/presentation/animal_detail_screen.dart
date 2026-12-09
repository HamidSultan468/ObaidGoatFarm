import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/accounting/accounting_controller.dart';
import '../../../core/accounting/money_format.dart';
import '../../../core/api/api_error.dart';
import '../../../core/farm/farm_controller.dart';
import '../../../core/farm/farm_format.dart';
import '../../../core/farm/farm_models.dart';
import '../../../core/l10n/date_l10n.dart';
import '../../../core/l10n/domain_labels.dart';
import '../../documents/presentation/widgets/attachments_card.dart';
import 'widgets/animal_dialogs.dart';
import 'widgets/animal_photo_avatar.dart';
import 'widgets/breeding_dialogs.dart';
import '../../../core/l10n/l10n_context.dart';

class AnimalDetailScreen extends ConsumerWidget {
  const AnimalDetailScreen({super.key, required this.animalId});
  final String animalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final animalAsync = ref.watch(animalDetailProvider(animalId));
    return animalAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(apiErrorMessage(error, context.l10n.dtCouldNotLoad)),
            TextButton(onPressed: () => context.go('/goat-farm'), child: Text(context.l10n.dtBackToHerd)),
          ],
        ),
      ),
      data: (animal) => _AnimalDetail(animal: animal),
    );
  }
}

class _AnimalDetail extends ConsumerWidget {
  const _AnimalDetail({required this.animal});
  final Animal animal;

  Future<void> _setHealth(BuildContext context, WidgetRef ref, String status) async {
    try {
      await ref
          .read(farmRepositoryProvider)
          .updateAnimal(requireWorkspaceIdFromWidget(ref), animal.id, {'healthStatus': status}, ifMatch: animal.updatedAt);
      invalidateFarm(ref, animalId: animal.id);
    } on DioException catch (error) {
      if (!context.mounted) return;
      // 412: someone else changed this animal since this screen was opened.
      // Refresh instead of silently overwriting their change, then let the
      // user re-apply their change against the current data.
      invalidateFarm(ref, animalId: animal.id);
      final message = error.response?.statusCode == 412
          ? context.l10n.adConflict
          : apiErrorMessage(error, context.l10n.dtHealthFailed);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiErrorMessage(error, context.l10n.dtHealthFailed))));
      }
    }
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.adDeleteTitle),
        content: Text(l10n.adDeleteBody(animal.tagNumber)),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(l10n.commonDelete)),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(farmRepositoryProvider).deleteAnimal(workspaceId, animal.id);
      invalidateFarm(ref);
      messenger.showSnackBar(SnackBar(content: Text(l10n.adDeleted)));
      router.go('/goat-farm');
    } catch (error) {
      final conflict = error is DioException && error.response?.statusCode == 409;
      messenger.showSnackBar(SnackBar(content: Text(conflict ? l10n.adHasHistory : apiErrorMessage(error, l10n.adDeleteFailed))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Row(
          children: [
            IconButton(tooltip: context.l10n.dtBackToHerd, icon: const Icon(Icons.arrow_back_rounded), onPressed: () => context.go('/goat-farm')),
            const SizedBox(width: 8),
            AnimalPhotoAvatar(animal: animal, radius: 28),
            const SizedBox(width: 12),
            Expanded(child: Text(animal.ref.label, style: Theme.of(context).textTheme.titleLarge, maxLines: 2, overflow: TextOverflow.ellipsis)),
            IconButton(
              tooltip: context.l10n.dtEditProfile,
              icon: const Icon(Icons.edit_rounded),
              onPressed: () => showDialog<bool>(context: context, builder: (_) => EditAnimalDialog(animal: animal)),
            ),
            if (animal.isActive)
              PopupMenuButton<String>(
                tooltip: context.l10n.dtActions,
                onSelected: (action) => switch (action) {
                  'MATING' => showDialog<bool>(context: context, builder: (_) => CreateBreedingDialog(initialDamId: animal.id)),
                  'EXIT' => showDialog<bool>(context: context, builder: (_) => RecordExitDialog(animal: animal)),
                  'DELETE' => _confirmDelete(context, ref),
                  _ => null,
                },
                itemBuilder: (_) => [
                  if (animal.sex == 'FEMALE') PopupMenuItem(value: 'MATING', child: Text(context.l10n.brRecordMating)),
                  PopupMenuItem(value: 'EXIT', child: Text(context.l10n.dtMarkExit)),
                  PopupMenuItem(value: 'DELETE', child: Text(context.l10n.commonDelete)),
                ],
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Chip(label: Text(animalStatusLabel(context.l10n, animal.status))),
            Chip(label: Text(sexLabel(context.l10n, animal.sex))),
            if (animal.isActive)
              PopupMenuButton<String>(
                tooltip: context.l10n.dtChangeHealth,
                onSelected: (status) => _setHealth(context, ref, status),
                itemBuilder: (_) => [
                  for (final s in const ['HEALTHY', 'SICK', 'UNDER_TREATMENT', 'QUARANTINED'])
                    PopupMenuItem(value: s, child: Text(healthStatusLabel(context.l10n, s))),
                ],
                child: Chip(avatar: const Icon(Icons.edit_rounded, size: 16), label: Text(healthStatusLabel(context.l10n, animal.healthStatus))),
              ),
          ],
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 900;
            final left = [_ProfileCard(animal: animal, now: now), _FinanceCard(animalId: animal.id)];
            final right = [
              _WeightCard(animal: animal),
              _HealthCard(animal: animal, now: now),
              AttachmentsCard(module: 'ANIMAL', recordId: animal.id),
            ];
            if (!wide) return Column(children: [...left, ...right]);
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Column(children: left)),
                const SizedBox(width: 16),
                Expanded(child: Column(children: right)),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.action});

  final String title;
  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)), ?action]),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 140, child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.animal, required this.now});
  final Animal animal;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String d(DateTime v) => formatDateL10n(l10n.localeName, v);
    final age = ageLabelL10n(l10n, animal.dateOfBirth, now);
    return _Section(
      title: l10n.dtProfile,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Field(l10n.dtTagNumber, animal.tagNumber),
          _Field(l10n.dtSpeciesBreed, [enumLabel(l10n, animal.species), ?animal.breed].join(' · ')),
          if (animal.dateOfBirth != null) _Field(l10n.dtBorn, '${d(animal.dateOfBirth!)}${age != null ? ' ($age)' : ''}'),
          _Field(l10n.dtAcquired, [enumLabel(l10n, animal.acquisition), if (animal.acquisitionDate != null) d(animal.acquisitionDate!)].join(' · ')),
          if (animal.color != null) _Field(l10n.dtColor, animal.color!),
          if (animal.ownership != null) _Field(l10n.dtOwner, animal.ownership!),
          _ParentField(l10n.dtSire, animal.sire),
          _ParentField(l10n.dtDam, animal.dam),
          if (animal.dietaryRestrictions != null) _Field(l10n.dtDiet, animal.dietaryRestrictions!),
          if (animal.notes != null) _Field(l10n.commonNotes, animal.notes!),
          if (!animal.isActive)
            _Field(l10n.dtExit, [d(animal.exitDate!), ?animal.exitReason].join(' · ')),
          if (animal.offspring.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(l10n.dtOffspring(animal.offspring.length), style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final kid in animal.offspring)
                  ActionChip(label: Text(kid.label), onPressed: () => context.go('/goat-farm/animals/${kid.id}')),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ParentField extends StatelessWidget {
  const _ParentField(this.label, this.parent);
  final String label;
  final AnimalRef? parent;

  @override
  Widget build(BuildContext context) {
    if (parent == null) return _Field(label, context.l10n.commonUnknown);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(width: 140, child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
          InkWell(
            onTap: () => context.go('/goat-farm/animals/${parent!.id}'),
            child: Text(parent!.label, style: TextStyle(color: Theme.of(context).colorScheme.primary)),
          ),
        ],
      ),
    );
  }
}

class _FinanceCard extends ConsumerWidget {
  const _FinanceCard({required this.animalId});
  final String animalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ledger = ref.watch(animalLedgerProvider(animalId));
    return _Section(
      title: context.l10n.dtFinances,
      child: ledger.when(
        loading: () => const LinearProgressIndicator(),
        error: (error, _) => Text(apiErrorMessage(error, context.l10n.dtFinancesFailed)),
        data: (p) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Field(context.l10n.dtIncome, formatCurrency(p.income)),
            _Field(context.l10n.dtExpenses, formatCurrency(p.expense)),
            _Field(context.l10n.commonNet, formatCurrency(p.net)),
            const SizedBox(height: 4),
            Text(
              context.l10n.dtFinanceNote,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _WeightCard extends ConsumerWidget {
  const _WeightCard({required this.animal});
  final Animal animal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weights = ref.watch(weightsProvider(animal.id));
    return _Section(
      title: context.l10n.dtWeight,
      action: animal.isActive
          ? TextButton.icon(
              onPressed: () => showDialog<bool>(context: context, builder: (_) => AddWeightDialog(animalId: animal.id)),
              icon: const Icon(Icons.add_rounded),
              label: Text(context.l10n.dtRecord),
            )
          : null,
      child: weights.when(
        loading: () => const LinearProgressIndicator(),
        error: (error, _) => Text(apiErrorMessage(error, context.l10n.dtWeightsFailed)),
        data: (records) {
          if (records.isEmpty) return Text(context.l10n.dtNoWeights);
          return Column(
            children: [
              for (final record in records.reversed)
                _Field(formatDateL10n(context.l10n.localeName, record.recordDate), context.l10n.dtKgValue(trimDecimal(record.weightKg))),
            ],
          );
        },
      ),
    );
  }
}

class _HealthCard extends ConsumerWidget {
  const _HealthCard({required this.animal, required this.now});
  final Animal animal;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(healthRecordsProvider(animal.id));
    return _Section(
      title: context.l10n.dtHealthVet,
      action: animal.isActive
          ? TextButton.icon(
              onPressed: () => showDialog<bool>(context: context, builder: (_) => AddHealthRecordDialog(animalId: animal.id)),
              icon: const Icon(Icons.add_rounded),
              label: Text(context.l10n.commonAdd),
            )
          : null,
      child: records.when(
        loading: () => const LinearProgressIndicator(),
        error: (error, _) => Text(apiErrorMessage(error, context.l10n.dtHealthFailedLoad)),
        data: (list) {
          if (list.isEmpty) return Text(context.l10n.dtNoHealth);
          return Column(
            children: [
              for (final r in list)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  leading: const Icon(Icons.medical_services_outlined),
                  title: Text('${healthTypeLabel(context.l10n, r.type)} · ${formatDateL10n(context.l10n.localeName, r.recordDate)}'),
                  subtitle: Text([
                    r.description,
                    if (r.medication != null) '${r.medication}${r.dosage != null ? ' (${r.dosage})' : ''}',
                    if (r.veterinarian != null) context.l10n.dtVet(r.veterinarian!),
                    if (r.nextDueDate != null) context.l10n.dtNextDue(formatDateL10n(context.l10n.localeName, r.nextDueDate!), dueLabelL10n(context.l10n, r.nextDueDate!, now)),
                  ].join('\n')),
                ),
            ],
          );
        },
      ),
    );
  }
}

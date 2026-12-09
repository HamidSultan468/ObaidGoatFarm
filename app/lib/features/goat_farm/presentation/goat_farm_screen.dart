import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_error.dart';
import '../../../core/accounting/accounting_controller.dart';
import '../../../core/farm/farm_controller.dart';
import '../../../core/farm/farm_format.dart' show trimDecimal;
import '../../../core/farm/farm_models.dart';
import '../../../core/l10n/date_l10n.dart';
import '../../../core/l10n/domain_labels.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import 'widgets/animal_dialogs.dart';
import 'widgets/animal_photo_avatar.dart';
import 'widgets/breeding_dialogs.dart';
import '../../../core/widgets/error_retry_view.dart';
import '../../../core/widgets/chawli_3d.dart';
import '../../../core/theme/chawli_theme.dart';

/// Every section reachable from the Goat Farm dropdown, in the order they
/// appear in the menu. Herd and Breeding are the day-to-day roster/lifecycle
/// views; the rest are health/record categories, each with its own
/// notifications for what's due or upcoming.
enum _Section {
  herd(Icons.pets_rounded),
  breeding(Icons.favorite_rounded),
  vaccinations(Icons.vaccines_rounded),
  treatments(Icons.healing_rounded),
  kidding(Icons.child_friendly_rounded),
  deworming(Icons.bug_report_rounded),
  vetVisits(Icons.medical_services_rounded),
  medications(Icons.medication_rounded),
  kids(Icons.child_care_rounded),
  notes(Icons.sticky_note_2_rounded);

  const _Section(this.icon);
  final IconData icon;

  String label(AppLocalizations l) => switch (this) {
    herd => l.gfSectionHerd,
    breeding => l.gfSectionBreeding,
    vaccinations => l.gfSectionVaccinations,
    treatments => l.gfSectionTreatments,
    kidding => l.gfSectionKidding,
    deworming => l.gfSectionDeworming,
    vetVisits => l.gfSectionVetVisits,
    medications => l.gfSectionMedications,
    kids => l.gfSectionKids,
    notes => l.gfSectionNotes,
  };
}

/// A "kid" (baby goat) is an active animal under ~6 months old.
const _youngStockMaxAgeDays = 183;

class GoatFarmScreen extends ConsumerStatefulWidget {
  const GoatFarmScreen({super.key});

  @override
  ConsumerState<GoatFarmScreen> createState() => _GoatFarmScreenState();
}

class _GoatFarmScreenState extends ConsumerState<GoatFarmScreen> {
  _Section _section = _Section.herd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LayoutBuilder(
      builder: (context, constraints) {
        // On short (phone) screens the header, KPI tiles and section list
        // scroll together, and the section body keeps a usable height of its
        // own instead of being squeezed under the tiles.
        final compact = constraints.maxHeight < 900;
        final page = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Text(
                  l10n.navGoatFarm,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => showDialog<bool>(
                        context: context,
                        builder: (_) => const CreateBreedingDialog(),
                      ),
                      icon: const Icon(Icons.favorite_border_rounded),
                      label: Text(l10n.gfRecordMating),
                    ),
                    FilledButton.icon(
                      onPressed: () => showDialog<bool>(
                        context: context,
                        builder: (_) => const AddAnimalDialog(),
                      ),
                      icon: const Icon(Icons.add_rounded),
                      label: Text(l10n.gfAddAnimal),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            const _OverviewStrip(),
            const SizedBox(height: 12),
            Align(
              alignment: MediaQuery.sizeOf(context).width < 600
                  ? AlignmentDirectional.center
                  : AlignmentDirectional.centerStart,
              child: _SectionSelector(
                selected: _section,
                onChanged: (s) => setState(() => _section = s),
              ),
            ),
            const SizedBox(height: 8),
            if (compact)
              SizedBox(
                height: (constraints.maxHeight - 40).clamp(420.0, 900.0),
                child: _SectionBody(section: _section),
              )
            else
              Expanded(child: _SectionBody(section: _section)),
          ],
        );
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
          child: compact ? SingleChildScrollView(child: page) : page,
        );
      },
    );
  }
}

/// The arrow-triggered dropdown that replaced the old tab bar — every
/// section (Herd through Important Notes) lives behind this one control.
class _SectionSelector extends StatelessWidget {
  const _SectionSelector({required this.selected, required this.onChanged});
  final _Section selected;
  final ValueChanged<_Section> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopupMenuButton<_Section>(
      initialValue: selected,
      onSelected: onChanged,
      tooltip: l10n.gfChooseSection,
      itemBuilder: (context) => [
        for (final section in _Section.values)
          PopupMenuItem(
            value: section,
            child: Row(
              children: [
                Icon(
                  section.icon,
                  size: 20,
                  color: section == selected
                      ? Theme.of(context).colorScheme.primary
                      : null,
                ),
                const SizedBox(width: 12),
                Text(
                  section.label(l10n),
                  style: TextStyle(
                    fontWeight: section == selected ? FontWeight.w700 : null,
                  ),
                ),
              ],
            ),
          ),
      ],
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width < 600
              ? double.infinity
              : 300,
        ),
        child: InputDecorator(
          decoration: const InputDecoration(
            isDense: true,
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          ),
          child: Row(
            children: [
              Icon(selected.icon, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  selected.label(l10n),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              const SizedBox(width: 10),
              const Icon(Icons.keyboard_arrow_down_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionBody extends StatelessWidget {
  const _SectionBody({required this.section});
  final _Section section;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return switch (section) {
      _Section.herd => const _HerdTab(),
      _Section.breeding => const _BreedingTab(),
      _Section.vaccinations => _HealthCategoryTab(
        type: 'VACCINATION',
        icon: Icons.vaccines_rounded,
        emptyLabel: l10n.gfNoVaccinations,
      ),
      _Section.treatments => _HealthCategoryTab(
        type: 'TREATMENT',
        icon: Icons.healing_rounded,
        emptyLabel: l10n.gfNoTreatments,
      ),
      _Section.deworming => _HealthCategoryTab(
        type: 'DEWORMING',
        icon: Icons.bug_report_rounded,
        emptyLabel: l10n.gfNoDeworming,
      ),
      _Section.vetVisits => _HealthCategoryTab(
        type: 'CHECKUP',
        icon: Icons.medical_services_rounded,
        emptyLabel: l10n.gfNoVetVisits,
      ),
      _Section.medications => _HealthCategoryTab(
        type: 'MEDICATION',
        icon: Icons.medication_rounded,
        emptyLabel: l10n.gfNoMedications,
      ),
      _Section.kidding => const _KiddingRecordsTab(),
      _Section.kids => const _KidsTab(),
      _Section.notes => const _ImportantNotesTab(),
    };
  }
}

/// A compact alert block shown above a section's list — "various
/// notifications" (due/overdue follow-ups, upcoming kiddings). Collapses to
/// nothing when there is nothing to flag.
class _NotificationsCard extends StatelessWidget {
  const _NotificationsCard({required this.tiles});
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    if (tiles.isEmpty) return const SizedBox.shrink();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.navNotifications,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 4),
            ...tiles,
          ],
        ),
      ),
    );
  }
}

Widget _dueTile(BuildContext context, DueHealthItem item, DateTime now) {
  final scheme = Theme.of(context).colorScheme;
  return ListTile(
    dense: true,
    contentPadding: EdgeInsets.zero,
    leading: Icon(
      Icons.notifications_active_rounded,
      size: 20,
      color: item.overdue ? scheme.error : scheme.primary,
    ),
    title: Text(item.animal.label),
    subtitle: Text(item.description),
    trailing: Text(
      dueLabelL10n(context.l10n, item.nextDueDate, now),
      style: TextStyle(
        color: item.overdue ? scheme.error : null,
        fontWeight: item.overdue ? FontWeight.w600 : null,
      ),
    ),
    onTap: () => context.go('/goat-farm/animals/${item.animal.id}'),
  );
}

/// Shared by Vaccinations, Treatments, Deworming, Veterinary Visits and
/// Medications — same workspace-wide list + notifications shape, filtered by
/// [type] (an `AnimalHealthRecord.type` value, e.g. `VACCINATION`).
class _HealthCategoryTab extends ConsumerWidget {
  const _HealthCategoryTab({
    required this.type,
    required this.icon,
    required this.emptyLabel,
  });
  final String type;
  final IconData icon;
  final String emptyLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final records = ref.watch(workspaceHealthRecordsProvider(type));
    final overview = ref.watch(farmOverviewProvider);
    final now = DateTime.now();
    final dueTiles = overview.maybeWhen(
      data: (o) => [
        for (final item in o.dueHealth.where((d) => d.type == type))
          _dueTile(context, item, now),
      ],
      orElse: () => const <Widget>[],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FilledButton.tonalIcon(
            onPressed: () => showDialog<bool>(
              context: context,
              builder: (_) => AddHealthRecordDialog(initialType: type),
            ),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.gfAddRecord),
          ),
        ),
        const SizedBox(height: 8),
        _NotificationsCard(tiles: dueTiles),
        Expanded(
          child: records.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => ErrorRetryView(
              message: apiErrorMessage(error, l10n.gfCouldNotLoadRecords),
              onRetry: () =>
                  ref.invalidate(workspaceHealthRecordsProvider(type)),
              busy: records.isLoading,
            ),
            data: (list) {
              if (list.isEmpty) return Center(child: Text(emptyLabel));
              return ListView.separated(
                itemCount: list.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final r = list[index];
                  return ListTile(
                    leading: Icon(icon),
                    title: Text(r.animal?.label ?? '—'),
                    subtitle: Text(
                      [
                        '${formatDateL10n(l10n.localeName, r.recordDate)} · ${r.description}',
                        if (r.medication != null)
                          '${r.medication}${r.dosage != null ? ' (${r.dosage})' : ''}',
                        if (r.veterinarian != null) l10n.gfVet(r.veterinarian!),
                        if (r.nextDueDate != null)
                          l10n.gfNextDue(
                            formatDateL10n(l10n.localeName, r.nextDueDate!),
                            dueLabelL10n(l10n, r.nextDueDate!, now),
                          ),
                      ].join('\n'),
                    ),
                    onTap: r.animal == null
                        ? null
                        : () =>
                              context.go('/goat-farm/animals/${r.animal!.id}'),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Completed births (the "New Life" category) — the open/in-progress side of
/// the same data lives in Breeding; this is the history log, plus a
/// notification for kiddings expected soon.
class _KiddingRecordsTab extends ConsumerWidget {
  const _KiddingRecordsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final breeding = ref.watch(breedingProvider);
    final overview = ref.watch(farmOverviewProvider);
    final now = DateTime.now();
    final upcomingTiles = overview.maybeWhen(
      data: (o) => [
        for (final k in o.upcomingKiddings)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.child_friendly_rounded, size: 20),
            title: Text(k.dam.label),
            subtitle: Text(breedingStatusLabel(l10n, k.status)),
            trailing: Text(dueLabelL10n(l10n, k.expectedKiddingDate, now)),
            onTap: () => context.go('/goat-farm/animals/${k.dam.id}'),
          ),
      ],
      orElse: () => const <Widget>[],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        _NotificationsCard(tiles: upcomingTiles),
        Expanded(
          child: breeding.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => ErrorRetryView(
              message: apiErrorMessage(error, l10n.gfCouldNotLoadKidding),
              onRetry: () => ref.invalidate(breedingProvider),
              busy: breeding.isLoading,
            ),
            data: (records) {
              final kidded = records
                  .where((r) => r.status == 'KIDDED')
                  .toList();
              if (kidded.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(l10n.gfNoKiddings, textAlign: TextAlign.center),
                  ),
                );
              }
              return ListView.separated(
                itemCount: kidded.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final r = kidded[index];
                  return ListTile(
                    leading: const Icon(Icons.child_friendly_rounded),
                    title: Text(r.dam.label),
                    subtitle: Text(
                      l10n.gfKiddedSummary(
                        formatDateL10n(l10n.localeName, r.kiddingDate!),
                        r.kidsAlive ?? 0,
                        r.kidsBorn ?? 0,
                      ),
                    ),
                    onTap: () => context.go('/goat-farm/animals/${r.dam.id}'),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Active animals under ~6 months old — the current young-stock roster.
class _KidsTab extends ConsumerWidget {
  const _KidsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final animals = ref.watch(allAnimalsProvider);
    final now = DateTime.now();
    return animals.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => ErrorRetryView(
        message: apiErrorMessage(error, l10n.gfCouldNotLoadHerd),
        onRetry: () => ref.invalidate(allAnimalsProvider),
        busy: animals.isLoading,
      ),
      data: (list) {
        final kids = list.where((a) {
          final dob = a.dateOfBirth;
          return a.isActive &&
              dob != null &&
              now.difference(dob).inDays <= _youngStockMaxAgeDays;
        }).toList();
        if (kids.isEmpty) {
          return Center(child: Text(l10n.gfNoKids));
        }
        return ListView.separated(
          padding: const EdgeInsets.only(top: 8),
          itemCount: kids.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) =>
              _AnimalTile(animal: kids[index], now: now),
        );
      },
    );
  }
}

/// Every animal's own `notes` field, gathered into one farm-wide list.
class _ImportantNotesTab extends ConsumerWidget {
  const _ImportantNotesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final animals = ref.watch(allAnimalsProvider);
    return animals.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => ErrorRetryView(
        message: apiErrorMessage(error, l10n.gfCouldNotLoadNotes),
        onRetry: () => ref.invalidate(allAnimalsProvider),
        busy: animals.isLoading,
      ),
      data: (list) {
        final withNotes = list
            .where((a) => (a.notes ?? '').trim().isNotEmpty)
            .toList();
        if (withNotes.isEmpty) {
          return Center(child: Text(l10n.gfNoNotes));
        }
        return ListView.separated(
          padding: const EdgeInsets.only(top: 8),
          itemCount: withNotes.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final a = withNotes[index];
            return ListTile(
              leading: AnimalThumbnail(animal: a),
              title: Text(a.ref.label),
              subtitle: Text(a.notes!.trim()),
              onTap: () => context.go('/goat-farm/animals/${a.id}'),
            );
          },
        );
      },
    );
  }
}

class _OverviewStrip extends ConsumerWidget {
  const _OverviewStrip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final overview = ref.watch(farmOverviewProvider);
    return overview.when(
      loading: () => const LinearProgressIndicator(),
      error: (error, _) =>
          Text(apiErrorMessage(error, l10n.gfCouldNotLoadOverview)),
      data: (o) => LayoutBuilder(
        builder: (context, constraints) => _StatWidth(
          width: constraints.maxWidth < 600
              ? (constraints.maxWidth - 12) / 2
              : 180,
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _Stat(
                label: l10n.gfActiveAnimals,
                value: '${o.activeAnimals}',
                detail: l10n.gfFemalesMales(o.females, o.males),
                icon: Icons.pets_rounded,
              ),
              _Stat(
                label: l10n.gfNeedAttention,
                value: '${o.needsAttention}',
                detail: l10n.gfHealthyCount(o.healthy),
                icon: Icons.healing_rounded,
                alert: o.needsAttention > 0,
              ),
              _Stat(
                label: l10n.gfPregnant,
                value: '${o.pregnant}',
                detail: l10n.gfDueIn30(o.upcomingKiddings.length),
                icon: Icons.child_friendly_rounded,
              ),
              _Stat(
                label: l10n.gfHealthTasks,
                value: '${o.dueHealth.length}',
                detail: l10n.gfOverdueCount(
                  o.dueHealth.where((d) => d.overdue).length,
                ),
                icon: Icons.vaccines_rounded,
                alert: o.dueHealth.any((d) => d.overdue),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tells every [_Stat] below it how wide to be (two per row on a phone).
class _StatWidth extends InheritedWidget {
  const _StatWidth({required this.width, required super.child});
  final double width;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_StatWidth>()?.width ?? 180;

  @override
  bool updateShouldNotify(_StatWidth oldWidget) => width != oldWidget.width;
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    required this.detail,
    required this.icon,
    this.alert = false,
  });

  final String label;
  final String value;
  final String detail;
  final IconData icon;
  final bool alert;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: _StatWidth.of(context),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              alert
                  ? Icon(icon, size: 26, color: scheme.error)
                  : Chawli3DIcon(icon, size: 26),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    // Key label: up to two lines so long words ("Need
                    // attention", Urdu labels) are never cut.
                    Text(
                      label,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: ChawliColors.cream,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      detail,
                      style: Theme.of(context).textTheme.labelSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HerdTab extends ConsumerStatefulWidget {
  const _HerdTab();

  @override
  ConsumerState<_HerdTab> createState() => _HerdTabState();
}

class _HerdTabState extends ConsumerState<_HerdTab> {
  late final _search = TextEditingController(
    text: ref.read(herdFilterProvider).search,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final filter = ref.watch(herdFilterProvider);
    final herd = ref.watch(herdProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 600;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: narrow ? constraints.maxWidth : 280,
                  child: TextField(
                    controller: _search,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search_rounded),
                      hintText: l10n.gfSearchHint,
                      isDense: true,
                    ),
                    onSubmitted: (value) =>
                        ref.read(herdFilterProvider.notifier).setSearch(value),
                  ),
                ),
                SizedBox(
                  width: narrow ? constraints.maxWidth : null,
                  child: SegmentedButton<String>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: 'ACTIVE',
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            l10n.gfFilterActive,
                            maxLines: 1,
                            softWrap: false,
                          ),
                        ),
                      ),
                      ButtonSegment(
                        value: 'SOLD',
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            l10n.gfFilterSold,
                            maxLines: 1,
                            softWrap: false,
                          ),
                        ),
                      ),
                      ButtonSegment(
                        value: 'DECEASED',
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            l10n.gfFilterDeceased,
                            maxLines: 1,
                            softWrap: false,
                          ),
                        ),
                      ),
                      ButtonSegment(
                        value: 'ALL',
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            l10n.gfFilterAll,
                            maxLines: 1,
                            softWrap: false,
                          ),
                        ),
                      ),
                    ],
                    selected: {filter.status},
                    onSelectionChanged: (selection) => ref
                        .read(herdFilterProvider.notifier)
                        .setStatus(selection.first),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        Expanded(
          child: herd.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => ErrorRetryView(
              message: apiErrorMessage(error, l10n.gfCouldNotLoadAnimals),
              onRetry: () => ref.invalidate(herdProvider),
              busy: herd.isLoading,
            ),
            data: (animals) {
              if (animals.isEmpty) {
                final firstRun =
                    filter.search.isEmpty && filter.status == 'ACTIVE';
                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Chawli3DIcon(Icons.pets_rounded, size: 40),
                        const SizedBox(height: 12),
                        Text(
                          firstRun
                              ? l10n.gfNoAnimalsYet
                              : l10n.gfNoAnimalsMatch,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(color: ChawliColors.cream),
                        ),
                        if (firstRun) ...[
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: () => showDialog<bool>(
                              context: context,
                              builder: (_) => const AddAnimalDialog(),
                            ),
                            icon: const Icon(Icons.add_rounded),
                            label: Text(l10n.gfAddAnimal),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }
              final now = DateTime.now();
              return ListView.separated(
                itemCount: animals.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) =>
                    _AnimalTile(animal: animals[index], now: now),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _AnimalTile extends StatelessWidget {
  const _AnimalTile({required this.animal, required this.now});

  final Animal animal;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final age = ageLabelL10n(l10n, animal.dateOfBirth, now);
    final details = [
      sexLabel(l10n, animal.sex),
      ?animal.breed,
      ?age,
      if (animal.latestWeightKg != null)
        l10n.kgValue(trimDecimal(animal.latestWeightKg!)),
    ];
    return ListTile(
      leading: AnimalThumbnail(animal: animal),
      title: Text(animal.ref.label),
      subtitle: Text(details.join(' · ')),
      trailing: _StatusChip(animal: animal),
      onTap: () => context.go('/goat-farm/animals/${animal.id}'),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.animal});
  final Animal animal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final label = animal.isActive
        ? healthStatusLabel(l10n, animal.healthStatus)
        : animalStatusLabel(l10n, animal.status);
    final warn = animal.isActive && animal.healthStatus != 'HEALTHY';
    return Chip(
      label: Text(label),
      visualDensity: VisualDensity.compact,
      backgroundColor: warn ? scheme.errorContainer : null,
    );
  }
}

class _BreedingTab extends ConsumerWidget {
  const _BreedingTab();

  Future<void> _setStatus(
    BuildContext context,
    WidgetRef ref,
    BreedingRecord record,
    String status,
  ) async {
    final failureMessage = context.l10n.gfCouldNotUpdateRecord;
    try {
      await ref
          .read(farmRepositoryProvider)
          .updateBreedingStatus(
            requireWorkspaceIdFromWidget(ref),
            record.id,
            status,
          );
      invalidateFarm(ref, animalId: record.dam.id);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(apiErrorMessage(error, failureMessage))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final breeding = ref.watch(breedingProvider);
    return breeding.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => ErrorRetryView(
        message: apiErrorMessage(error, l10n.gfCouldNotLoadBreeding),
        onRetry: () => ref.invalidate(breedingProvider),
        busy: breeding.isLoading,
      ),
      data: (records) {
        if (records.isEmpty) return Center(child: Text(l10n.gfNoMatings));
        final now = DateTime.now();
        return ListView.separated(
          padding: const EdgeInsets.only(top: 8),
          itemCount: records.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final r = records[index];
            final subtitle = r.status == 'KIDDED'
                ? l10n.gfKiddedSummary(
                    formatDateL10n(l10n.localeName, r.kiddingDate!),
                    r.kidsAlive ?? 0,
                    r.kidsBorn ?? 0,
                  )
                : l10n.gfMatedSummary(
                    formatDateL10n(l10n.localeName, r.matingDate),
                    r.sire?.label ?? r.externalSire ?? l10n.unknown,
                    formatDateL10n(l10n.localeName, r.expectedKiddingDate),
                    r.isOpen
                        ? ' (${dueLabelL10n(l10n, r.expectedKiddingDate, now)})'
                        : '',
                  );
            return ListTile(
              leading: const Icon(Icons.favorite_rounded),
              title: Text(
                l10n.gfBreedingTitle(
                  r.dam.label,
                  breedingStatusLabel(l10n, r.status),
                ),
              ),
              subtitle: Text(subtitle),
              trailing: !r.isOpen
                  ? null
                  : PopupMenuButton<String>(
                      tooltip: l10n.gfUpdate,
                      onSelected: (action) {
                        if (action == 'KIDDING') {
                          showDialog<bool>(
                            context: context,
                            builder: (_) => RecordKiddingDialog(record: r),
                          );
                        } else {
                          _setStatus(context, ref, r, action);
                        }
                      },
                      itemBuilder: (_) => [
                        if (r.status == 'MATED')
                          PopupMenuItem(
                            value: 'PREGNANT',
                            child: Text(l10n.gfConfirmPregnant),
                          ),
                        if (r.status == 'MATED')
                          PopupMenuItem(
                            value: 'NOT_PREGNANT',
                            child: Text(l10n.gfNotPregnant),
                          ),
                        PopupMenuItem(
                          value: 'KIDDING',
                          child: Text(l10n.gfRecordKidding),
                        ),
                        PopupMenuItem(
                          value: 'ABORTED',
                          child: Text(l10n.gfAborted),
                        ),
                      ],
                    ),
            );
          },
        );
      },
    );
  }
}

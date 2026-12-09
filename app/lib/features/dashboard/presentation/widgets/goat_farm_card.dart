import 'package:flutter/material.dart';
import '../../../../core/widgets/brand_image.dart';
import '../../../../core/l10n/domain_labels.dart';
import '../../../../core/l10n/l10n_context.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/farm/farm_controller.dart';
import '../../../../core/widgets/farm_illustration.dart';

/// Dashboard widget (FR-4.6): live herd counts and the next few farm tasks.
class GoatFarmCard extends ConsumerWidget {
  const GoatFarmCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(farmOverviewProvider);
    final breeding = ref.watch(breedingProvider);
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final now = DateTime.now();
    final birthsThisMonth = breeding.whenOrNull(
      data: (records) => records.where((r) => r.kiddingDate != null && r.kiddingDate!.year == now.year && r.kiddingDate!.month == now.month).length,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.pets_rounded, size: 20, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(child: Text(l10n.navGoatFarm, style: Theme.of(context).textTheme.titleMedium)),
                TextButton(onPressed: () => context.go('/goat-farm'), child: Text(l10n.open)),
              ],
            ),
            const SizedBox(height: 4),
            overview.when(
              loading: () => const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
              error: (error, _) => Text(l10n.couldNotLoadFarmData, style: TextStyle(color: scheme.error)),
              data: (o) {
                final tasks = [
                  for (final d in o.dueHealth) (d.nextDueDate, '${healthTypeLabel(l10n, d.type)} · ${d.animal.label}', d.overdue),
                  for (final k in o.upcomingKiddings) (k.expectedKiddingDate, l10n.gfKiddingTask(k.dam.label), false),
                ]..sort((a, b) => a.$1.compareTo(b.$1));
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 92, width: 92, child: _GoatPhoto()),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(child: _Stat(label: l10n.gfStatTotal, value: '${o.activeAnimals}', color: scheme.primary)),
                                  Expanded(child: _Stat(label: l10n.gfStatHealthy, value: '${o.healthy}', color: const Color(0xFF22A559))),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: _Stat(
                                      label: l10n.gfStatAttention,
                                      value: '${o.needsAttention}',
                                      color: o.needsAttention > 0 ? const Color(0xFFE5484D) : scheme.onSurfaceVariant,
                                    ),
                                  ),
                                  Expanded(
                                    child: _Stat(
                                      label: l10n.gfStatBirths,
                                      value: birthsThisMonth != null ? '$birthsThisMonth' : '—',
                                      color: const Color(0xFF8B5CF6),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (tasks.isEmpty)
                      Text(l10n.gfNothingDue, style: Theme.of(context).textTheme.bodySmall)
                    else
                      for (final task in tasks.take(4))
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(task.$2, overflow: TextOverflow.ellipsis),
                          trailing: Text(
                            dueLabelL10n(l10n, task.$1, now),
                            style: TextStyle(color: task.$3 ? scheme.error : null),
                          ),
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

/// The client's `goat.jpg` (see assets/branding/README.txt), or the vector
/// farm scene until it is supplied.
class _GoatPhoto extends StatelessWidget {
  const _GoatPhoto();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: const BrandImage('goat.jpg', fallback: FarmIllustration(borderRadius: 14)),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: color)),
        const SizedBox(height: 2),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

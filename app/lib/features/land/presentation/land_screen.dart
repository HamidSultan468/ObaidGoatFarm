import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/accounting/money_format.dart';
import '../../../core/api/api_error.dart';
import '../../../core/l10n/domain_labels.dart';
import '../../../core/land/land.dart';
import 'widgets/add_parcel_dialog.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/widgets/error_retry_view.dart';

class LandScreen extends ConsumerWidget {
  const LandScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parcels = ref.watch(landParcelsProvider);
    final report = ref.watch(landProfitReportProvider).value;
    final status = ref.watch(landStatusFilterProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                context.l10n.lnTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              FilledButton.icon(
                onPressed: () => showDialog<bool>(
                  context: context,
                  builder: (_) => const AddParcelDialog(),
                ),
                icon: const Icon(Icons.add_rounded),
                label: Text(context.l10n.lnAdd),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (report != null)
            Text(
              context.l10n.lnAllLandSummary(
                formatCurrency(report.total.income),
                formatCurrency(report.total.expense),
                formatCurrency(report.total.net),
              ),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          const SizedBox(height: 12),
          // Four filters as chips that wrap to a second line on a narrow
          // phone (as on Invoices), instead of a strip cut off at the edge.
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (value, label) in [
                ('ACTIVE', context.l10n.lnFilterActive),
                ('LEASE_ENDED', context.l10n.lnFilterLeaseEnded),
                ('SOLD', context.l10n.lnFilterSold),
                ('ALL', context.l10n.commonAll),
              ])
                ChoiceChip(
                  label: Text(label, maxLines: 1, softWrap: false),
                  selected: status == value,
                  onSelected: (_) => ref.read(landStatusFilterProvider.notifier).set(value),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: parcels.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, context.l10n.lnCouldNotLoad), onRetry: () => ref.invalidate(landParcelsProvider), busy: parcels.isLoading),
              data: (list) {
                if (list.isEmpty) {
                  return Center(
                    child: Text(
                      status == 'ACTIVE'
                          ? context.l10n.lnEmpty
                          : context.l10n.lnNoMatch,
                    ),
                  );
                }
                return ListView.separated(
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final p = list[index];
                    final net = report?.rows[p.id]?.net;
                    return ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.landscape_rounded),
                      ),
                      title: Text(p.name),
                      subtitle: Text(
                        [
                          p.areaBreakdown.labelL10n(context.l10n),
                          enumLabel(context.l10n, p.tenure),
                          ?p.location,
                          ?p.landUse,
                        ].join(' · '),
                      ),
                      trailing: net == null
                          ? null
                          : Text(
                              context.l10n.lnNetValue(formatCurrency(net)),
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                      onTap: () => context.go('/land/parcels/${p.id}'),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

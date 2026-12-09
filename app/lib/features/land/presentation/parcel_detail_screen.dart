import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/accounting/accounting_controller.dart';
import '../../../core/accounting/money_format.dart';
import '../../../core/api/api_error.dart';
import '../../../core/farm/farm_format.dart';
import '../../../core/l10n/date_l10n.dart';
import '../../../core/l10n/domain_labels.dart';
import '../../../core/land/land.dart';
import '../../documents/presentation/widgets/attachments_card.dart';
import 'widgets/add_parcel_dialog.dart' show EditParcelDialog;
import 'widgets/set_parcel_location_dialog.dart';
import '../../../core/l10n/l10n_context.dart';

class ParcelDetailScreen extends ConsumerWidget {
  const ParcelDetailScreen({super.key, required this.parcelId});
  final String parcelId;

  Future<void> _setStatus(BuildContext context, WidgetRef ref, LandParcel parcel, String status) async {
    try {
      await ref
          .read(landRepositoryProvider)
          .update(requireWorkspaceIdFromWidget(ref), parcel.id, {'status': status}, ifMatch: parcel.updatedAt);
      invalidateLand(ref, parcelId: parcel.id);
    } on DioException catch (error) {
      if (!context.mounted) return;
      invalidateLand(ref, parcelId: parcel.id);
      final message = error.response?.statusCode == 412
          ? context.l10n.lnConflict
          : apiErrorMessage(error, context.l10n.lnStatusFailed);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiErrorMessage(error, context.l10n.lnStatusFailed))));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parcelAsync = ref.watch(landParcelProvider(parcelId));
    return parcelAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(apiErrorMessage(error, context.l10n.lnDetailFailed)),
            TextButton(onPressed: () => context.go('/land'), child: Text(context.l10n.lnBackToLand)),
          ],
        ),
      ),
      data: (p) => ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Row(
            children: [
              IconButton(tooltip: context.l10n.lnBackToLand, icon: const Icon(Icons.arrow_back_rounded), onPressed: () => context.go('/land')),
              const SizedBox(width: 8),
              Expanded(child: Text(p.name, style: Theme.of(context).textTheme.headlineSmall, overflow: TextOverflow.ellipsis)),
              IconButton(
                tooltip: context.l10n.commonEdit,
                icon: const Icon(Icons.edit_rounded),
                onPressed: () => showDialog<bool>(context: context, builder: (_) => EditParcelDialog(parcel: p)),
              ),
              PopupMenuButton<String>(
                tooltip: context.l10n.lnChangeStatus,
                onSelected: (status) => _setStatus(context, ref, p, status),
                itemBuilder: (_) => [
                  for (final s in const ['ACTIVE', 'LEASE_ENDED', 'SOLD'])
                    if (s != p.status) PopupMenuItem(value: s, child: Text(context.l10n.lnMarkStatus(enumLabel(context.l10n, s)))),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [Chip(label: Text(enumLabel(context.l10n, p.status))), Chip(label: Text(enumLabel(context.l10n, p.tenure)))]),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final left = [_DetailsCard(parcel: p), _LocationMapCard(parcel: p), _AreaCard(parcel: p)];
              final right = [_FinanceCard(parcelId: p.id), AttachmentsCard(module: 'LAND', recordId: p.id)];
              if (constraints.maxWidth < 900) return Column(children: [...left, ...right]);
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
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [Text(title, style: Theme.of(context).textTheme.titleMedium), const SizedBox(height: 8), ...children],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 150, child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.parcel});
  final LandParcel parcel;

  @override
  Widget build(BuildContext context) {
    final p = parcel;
    final l10n = context.l10n;
    String d(DateTime v) => formatDateL10n(l10n.localeName, v);
    return _Card(
      title: l10n.lnDetails,
      children: [
        if (p.location != null) _Row(l10n.lnLocation, p.location!),
        if (p.surveyNumber != null) _Row(l10n.lnSurveyShort, p.surveyNumber!),
        if (p.ownerName != null) _Row(l10n.lnOwner, p.ownerName!),
        if (p.landUse != null) _Row(l10n.lnLandUse, p.landUse!),
        if (p.acquisitionDate != null) _Row(l10n.lnAcquired, d(p.acquisitionDate!)),
        if (p.isLeased) ...[
          if (p.counterpartyName != null) _Row(p.tenure == 'LEASED_IN' ? l10n.dtLandlordShort : l10n.dtTenantShort, p.counterpartyName!),
          if (p.leaseStartDate != null || p.leaseEndDate != null)
            _Row(l10n.lnLeasePeriod, '${p.leaseStartDate != null ? d(p.leaseStartDate!) : '?'} – ${p.leaseEndDate != null ? d(p.leaseEndDate!) : '?'}'),
          if (p.leaseTerms != null) _Row(l10n.lnLeaseTermsShort, p.leaseTerms!),
        ],
        if (p.notes != null) _Row(l10n.commonNotes, p.notes!),
      ],
    );
  }
}

/// Shows the parcel's pin on a free OpenStreetMap tile layer (no API key)
/// when one is set, with a button to set/change it — either by dragging a
/// pin on the map or by typing latitude/longitude directly.
class _LocationMapCard extends ConsumerWidget {
  const _LocationMapCard({required this.parcel});
  final LandParcel parcel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _Card(
      title: context.l10n.lnLocationOnMap,
      children: [
        if (parcel.hasPin)
          SizedBox(
            height: 220,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: LatLng(double.parse(parcel.latitude!), double.parse(parcel.longitude!)),
                  initialZoom: 15,
                  interactionOptions: const InteractionOptions(flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag),
                ),
                children: [
                  TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.chawlismartfarms.app'),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: LatLng(double.parse(parcel.latitude!), double.parse(parcel.longitude!)),
                        width: 36,
                        height: 36,
                        child: Icon(Icons.location_on_rounded, color: Theme.of(context).colorScheme.error, size: 36),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )
        else
          Text(context.l10n.lnNoPin, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => showDialog<void>(context: context, builder: (_) => SetParcelLocationDialog(parcel: parcel)),
          icon: const Icon(Icons.edit_location_alt_rounded),
          label: Text(parcel.hasPin ? context.l10n.lnChangeLocation : context.l10n.lnSetLocation),
        ),
      ],
    );
  }
}

class _AreaCard extends StatelessWidget {
  const _AreaCard({required this.parcel});
  final LandParcel parcel;

  @override
  Widget build(BuildContext context) {
    final p = parcel;
    return _Card(
      title: context.l10n.lnArea,
      children: [
        _Row(context.l10n.lnAsRecorded, '${trimDecimal(p.areaValue)} ${areaUnitLabel(context.l10n, p.areaUnit)}'),
        _Row(context.l10n.lnBreakdown, p.areaBreakdown.labelL10n(context.l10n)),
        const Divider(),
        for (final unit in areaUnits)
          if (unit != p.areaUnit && p.areaConversions[unit] != null)
            _Row(areaUnitLabel(context.l10n, unit), trimDecimal(p.areaConversions[unit]!)),
        const SizedBox(height: 4),
        Text(context.l10n.lnMarlaNote, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _FinanceCard extends ConsumerWidget {
  const _FinanceCard({required this.parcelId});
  final String parcelId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ledger = ref.watch(landLedgerProvider(parcelId));
    return _Card(
      title: context.l10n.lnFinances,
      children: [
        ledger.when(
          loading: () => const LinearProgressIndicator(),
          error: (error, _) => Text(apiErrorMessage(error, context.l10n.dtFinancesFailed)),
          data: (p) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Row(context.l10n.dtIncome, formatCurrency(p.income)),
              _Row(context.l10n.dtExpenses, formatCurrency(p.expense)),
              _Row(context.l10n.commonNet, formatCurrency(p.net)),
              const SizedBox(height: 4),
              Text(
                context.l10n.lnFinancesNote,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

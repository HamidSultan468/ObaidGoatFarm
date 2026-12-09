import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/accounting/accounting_controller.dart';
import '../../../../core/land/land.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../../../../core/l10n/l10n_context.dart';

const _defaultCenter = LatLng(30.3753, 69.3451); // Pakistan, roughly centered — just a starting view, never saved on its own.

/// Set a parcel's map pin two ways, both real: tap/drag on a free
/// OpenStreetMap tile layer (no API key), or type latitude/longitude
/// directly — either one fills the same two fields that get saved.
class SetParcelLocationDialog extends ConsumerStatefulWidget {
  const SetParcelLocationDialog({super.key, required this.parcel});
  final LandParcel parcel;

  @override
  ConsumerState<SetParcelLocationDialog> createState() => _SetParcelLocationDialogState();
}

class _SetParcelLocationDialogState extends ConsumerState<SetParcelLocationDialog> {
  late LatLng? _pin = widget.parcel.hasPin ? LatLng(double.parse(widget.parcel.latitude!), double.parse(widget.parcel.longitude!)) : null;
  late final _lat = TextEditingController(text: widget.parcel.latitude ?? '');
  late final _lng = TextEditingController(text: widget.parcel.longitude ?? '');
  final _mapController = MapController();

  @override
  void dispose() {
    _lat.dispose();
    _lng.dispose();
    super.dispose();
  }

  void _setPin(LatLng point) {
    setState(() {
      _pin = point;
      _lat.text = point.latitude.toStringAsFixed(6);
      _lng.text = point.longitude.toStringAsFixed(6);
    });
  }

  void _applyManualEntry() {
    final lat = double.tryParse(_lat.text.trim());
    final lng = double.tryParse(_lng.text.trim());
    if (lat == null || lng == null || lat < -90 || lat > 90 || lng < -180 || lng > 180) return;
    final point = LatLng(lat, lng);
    setState(() => _pin = point);
    _mapController.move(point, 15);
  }

  @override
  Widget build(BuildContext context) {
    final workspaceId = requireWorkspaceIdFromWidget(ref);

    return FormDialog(
      title: context.l10n.lnSetLocationTitle(widget.parcel.name),
      validate: () {
        if (_pin == null) return context.l10n.lnTapMapOrType;
        return null;
      },
      onSubmit: () async {
        await ref.read(landRepositoryProvider).update(
          workspaceId,
          widget.parcel.id,
          {'latitude': _pin!.latitude.toStringAsFixed(6), 'longitude': _pin!.longitude.toStringAsFixed(6)},
          ifMatch: widget.parcel.updatedAt,
        );
        invalidateLand(ref, parcelId: widget.parcel.id);
      },
      children: [
        Text(context.l10n.lnTapMapShort, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        SizedBox(
          height: 260,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _pin ?? _defaultCenter,
                initialZoom: _pin != null ? 15 : 5,
                onTap: (tapPosition, point) => _setPin(point),
              ),
              children: [
                TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.chawlismartfarms.app'),
                if (_pin != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: _pin!,
                        width: 36,
                        height: 36,
                        child: Icon(Icons.location_on_rounded, color: Theme.of(context).colorScheme.error, size: 36),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final latField = TextField(controller: _lat, keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true), decoration: InputDecoration(labelText: context.l10n.lnLatitude));
            final lngField = TextField(controller: _lng, keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true), decoration: InputDecoration(labelText: context.l10n.lnLongitude));
            if (constraints.maxWidth < 360) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  latField,
                  const SizedBox(height: 8),
                  lngField,
                  const SizedBox(height: 8),
                  OutlinedButton.icon(onPressed: _applyManualEntry, icon: const Icon(Icons.check_circle_outline_rounded), label: Text(context.l10n.lnUseCoords)),
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: latField),
                const SizedBox(width: 8),
                Expanded(child: lngField),
                const SizedBox(width: 8),
                IconButton(tooltip: context.l10n.lnUseCoords, icon: const Icon(Icons.check_circle_outline_rounded), onPressed: _applyManualEntry),
              ],
            );
          },
        ),
      ],
    );
  }
}

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/design_system/design_system.dart';
import 'package:ojekkit_mobile/features/home/models/ride_models.dart';

class OjekMapView extends StatefulWidget {
  const OjekMapView({
    super.key,
    required this.pickup,
    this.destination,
    this.routePoints = const [],
    this.fleet = const [],
    this.bottomOverlayPadding = 0,
  });

  final LatLng pickup;
  final LatLng? destination;
  final List<LatLng> routePoints;
  final List<FleetMarker> fleet;
  final double bottomOverlayPadding;

  @override
  State<OjekMapView> createState() => _OjekMapViewState();
}

class _OjekMapViewState extends State<OjekMapView> {
  final _mapController = MapController();

  @override
  void didUpdateWidget(covariant OjekMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.destination != oldWidget.destination ||
        widget.pickup != oldWidget.pickup ||
        widget.routePoints.length != oldWidget.routePoints.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _fitToRoute());
    }
  }

  void _fitToRoute() {
    if (!mounted) return;
    final dest = widget.destination;
    if (dest == null) {
      _mapController.move(widget.pickup, 15.2);
      return;
    }
    final boundsPoints = widget.routePoints.isNotEmpty
        ? widget.routePoints
        : [widget.pickup, dest];
    final bounds = LatLngBounds.fromPoints(boundsPoints);
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: EdgeInsets.fromLTRB(48, 48, 48, 48 + widget.bottomOverlayPadding),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: widget.pickup,
            initialZoom: 15.2,
            minZoom: 4,
            maxZoom: 18,
          ),
          children: [
            TileLayer(
              urlTemplate: tileUrl,
              userAgentPackageName: 'org.ojekkit.ojekkit_mobile',
              evictErrorTileStrategy: EvictErrorTileStrategy.notVisible,
              tileBuilder: isDark ? _darkTileBuilder : null,
            ),
            if (widget.destination != null)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: widget.routePoints.isNotEmpty
                        ? widget.routePoints
                        : [widget.pickup, widget.destination!],
                    strokeWidth: 4.5,
                    color: colors.brandAccent,
                  ),
                ],
              ),
            MarkerLayer(
              markers: [
                ...widget.fleet.map(
                  (f) => Marker(
                    point: f.location,
                    width: 28,
                    height: 28,
                    child: Container(
                      decoration: BoxDecoration(
                        color: colors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: colors.borderSubtle),
                      ),
                      child: Icon(
                        f.vehicle == RideVehicle.motorbike
                            ? Icons.two_wheeler_rounded
                            : Icons.directions_car_rounded,
                        size: 14,
                        color: colors.inkPrimary,
                      ),
                    ),
                  ),
                ),
                Marker(
                  point: widget.pickup,
                  width: 22,
                  height: 22,
                  child: Container(
                    decoration: BoxDecoration(
                      color: colors.accentLive,
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.bgCanvas, width: 3),
                    ),
                  ),
                ),
                if (widget.destination != null)
                  Marker(
                    point: widget.destination!,
                    width: 34,
                    height: 34,
                    child: Icon(
                      Icons.location_on_rounded,
                      size: 32,
                      color: colors.danger,
                    ),
                  ),
              ],
            ),
          ],
        ),
        AnimatedPositioned(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutExpo,
          left: OjekSpacing.sm,
          bottom: OjekSpacing.sm + widget.bottomOverlayPadding,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: colors.surface.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(OjekRadius.sm),
              border: Border.all(color: colors.borderSubtle),
            ),
            child: Text(
              '© OpenStreetMap',
              style: OjekTypography.caption.copyWith(
                color: colors.inkSecondary,
                fontSize: 10,
              ),
            ),
          ),
        ),
        AnimatedPositioned(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutExpo,
          right: OjekSpacing.md,
          bottom: OjekSpacing.md + widget.bottomOverlayPadding,
          child: OjekIconButton(
            icon: Icons.my_location_rounded,
            inverted: true,
            tooltip: 'Re-center',
            onPressed: _fitToRoute,
          ),
        ),
      ],
    );
  }
}

// Inverts and softens standard OSM tiles so dark mode stays legible without a paid dark-tile key.
Widget _darkTileBuilder(BuildContext context, Widget tileWidget, TileImage tile) {
  return ColorFiltered(
    colorFilter: const ColorFilter.matrix(<double>[
      -0.85, 0, 0, 0, 225,
      0, -0.85, 0, 0, 230,
      0, 0, -0.80, 0, 235,
      0, 0, 0, 1, 0,
    ]),
    child: tileWidget,
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/healthcare_van.dart';
import '../../../data/repositories/van_repository.dart';
import 'van_marker.dart';

/// The one place in ArogyaPath that knows how a map is drawn.
///
/// Every screen talks to this widget in terms of vans and coordinates, never
/// in terms of a mapping SDK. Swapping the tile source for Google Maps means
/// rewriting this file and nothing else.
///
/// Tiles come from CARTO's Positron basemap, which is light enough to let the
/// van markers carry the colour. Attribution for CARTO and OpenStreetMap is
/// required and is rendered in the corner.
class VanMapView extends StatefulWidget {
  const VanMapView({
    super.key,
    required this.vans,
    this.selectedVanId,
    this.onVanTap,
    this.onMapTap,
    this.centre,
    this.zoom = 11.2,
    this.interactive = true,
    this.showUserLocation = true,
    this.userLocation,
    this.controller,
    this.padding = EdgeInsets.zero,
  });

  final List<HealthcareVan> vans;
  final String? selectedVanId;
  final ValueChanged<HealthcareVan>? onVanTap;
  final VoidCallback? onMapTap;

  /// Defaults to the centre of the coverage area.
  final LatLng? centre;
  final double zoom;

  /// False turns the map into a still preview — used on the home screen.
  final bool interactive;
  final bool showUserLocation;

  /// The person's real position. Falls back to the coverage centre when no
  /// fix is available.
  final LatLng? userLocation;
  final MapController? controller;

  /// Keeps attribution and controls clear of overlaying sheets.
  final EdgeInsets padding;

  static const LatLng defaultCentre = LatLng(
    VanRepository.defaultLatitude,
    VanRepository.defaultLongitude,
  );

  @override
  State<VanMapView> createState() => _VanMapViewState();
}

class _VanMapViewState extends State<VanMapView> {
  late final MapController _controller = widget.controller ?? MapController();

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Stack(
        children: [
          FlutterMap(
            mapController: _controller,
            options: MapOptions(
              initialCenter: widget.centre ?? VanMapView.defaultCentre,
              initialZoom: widget.zoom,
              minZoom: 8,
              maxZoom: 17,
              backgroundColor: AppColors.surfaceMuted,
              interactionOptions: InteractionOptions(
                flags: widget.interactive
                    ? InteractiveFlag.pinchZoom |
                          InteractiveFlag.drag |
                          InteractiveFlag.doubleTapZoom |
                          InteractiveFlag.flingAnimation
                    : InteractiveFlag.none,
              ),
              onTap: (_, _) => widget.onMapTap?.call(),
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
                retinaMode: RetinaMode.isHighDensity(context),
                userAgentPackageName: 'org.arogyapath.app',
              ),
              if (widget.showUserLocation)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: widget.userLocation ?? VanMapView.defaultCentre,
                      width: UserLocationMarker.size,
                      height: UserLocationMarker.size,
                      child: const UserLocationMarker(),
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  for (final van in widget.vans)
                    Marker(
                      point: LatLng(van.latitude, van.longitude),
                      width: VanMarker.width,
                      height: VanMarker.height,
                      // The stem sits at the bottom of the marker, so the
                      // coordinate is the marker's bottom edge.
                      alignment: Alignment.topCenter,
                      child: VanMarker(
                        van: van,
                        selected: van.id == widget.selectedVanId,
                        onTap: () => widget.onVanTap?.call(van),
                      ),
                    ),
                ],
              ),
            ],
          ),
          Positioned(
            right: 6 + widget.padding.right,
            bottom: 4 + widget.padding.bottom,
            child: const _Attribution(),
          ),
        ],
      ),
    );
  }

  /// Moves the camera to a van, keeping the current zoom unless one is given.
  void focusOn(HealthcareVan van, {double? zoom}) {
    _controller.move(
      LatLng(van.latitude, van.longitude),
      zoom ?? _controller.camera.zoom,
    );
  }
}

class _Attribution extends StatelessWidget {
  const _Attribution();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        child: Text(
          '© OpenStreetMap · CARTO',
          style: AppTypography.textTheme.bodySmall!.copyWith(
            fontSize: 9,
            color: AppColors.textTertiary,
          ),
        ),
      ),
    );
  }
}

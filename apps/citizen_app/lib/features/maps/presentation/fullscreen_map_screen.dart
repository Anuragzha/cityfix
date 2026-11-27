import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/utils/distance_utils.dart';
import '../../../core/utils/iterable_utils.dart';

/// Route 17: `/map/fullscreen` — Immersive full-screen India civic issue map.
class FullScreenMapScreen extends ConsumerStatefulWidget {
  const FullScreenMapScreen({super.key});

  @override
  ConsumerState<FullScreenMapScreen> createState() =>
      _FullScreenMapScreenState();
}

class _FullScreenMapScreenState extends ConsumerState<FullScreenMapScreen> {
  late final CityFixMapController _mapController;
  CivicIssue? _selectedIssue;

  @override
  void initState() {
    super.initState();
    final userCoords = ref.read(userLocationCoordinatesProvider);
    final preferredStyle = ref.read(settingsProvider).preferredMapStyle;
    final filterState = ref.read(mapFilterProvider);
    _mapController = CityFixMapController(
      initialCenter: userCoords ?? IndiaBounds.defaultCenter,
      initialZoom: userCoords != null ? 6.5 : 1.0,
      initialStyle: preferredStyle,
      initialLayers: CityFixMapLayerConfig(
        showHeatmap: filterState.showHeatmap,
        showMarkers: filterState.showMarkers,
        showClusters: filterState.showClusters,
      ),
      userLocation: userCoords,
    );

    ref.listenManual<LatLng?>(userLocationCoordinatesProvider, (_, next) {
      _mapController.setUserLocation(next);
    });
    ref.listenManual<MapFilterState>(mapFilterProvider, (_, next) {
      _mapController.updateLayers(
        _mapController.layers.copyWith(
          showHeatmap: next.showHeatmap,
          showMarkers: next.showMarkers,
          showClusters: next.showClusters,
        ),
      );
    });
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredIssues = ref.watch(filteredMapIssuesProvider);
    final filterState = ref.watch(mapFilterProvider);
    final userCoords = ref.watch(userLocationCoordinatesProvider);

    final activeIssue = _selectedIssue != null
        ? filteredIssues.where((i) => i.id == _selectedIssue!.id).firstOrNull
        : null;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: CityFixMapView(
                issues: filteredIssues,
                controller: _mapController,
                borderRadius: BorderRadius.zero,
                emptyMessage: 'No civic issues in current India map view',
                onIssueTap: (issue) => setState(() => _selectedIssue = issue),
                onMapTap: (_) {
                  if (_selectedIssue != null) {
                    setState(() => _selectedIssue = null);
                  }
                },
              ),
            ),
            Positioned(
              top: CityFixSpacing.sm,
              right: CityFixSpacing.sm,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  _FloatingMapAction(
                    icon: CityFixIcons.filter,
                    tooltip: 'Filters',
                    onTap: () => context.push('/map/filters'),
                  ),
                  const SizedBox(width: CityFixSpacing.xs),
                  _FloatingMapAction(
                    icon: CityFixIcons.close,
                    tooltip: 'Exit fullscreen',
                    onTap: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/map');
                      }
                    },
                  ),
                ],
              ),
            ),
            Positioned(
              left: CityFixSpacing.sm,
              top: 56,
              child: Wrap(
                spacing: CityFixSpacing.xs,
                children: <Widget>[
                  CityFixFilterChip(
                    label: 'Heatmap',
                    isSelected: filterState.showHeatmap,
                    onTap: () => ref
                        .read(mapFilterProvider.notifier)
                        .setLayers(showHeatmap: !filterState.showHeatmap),
                  ),
                  CityFixFilterChip(
                    label: 'Markers',
                    isSelected: filterState.showMarkers,
                    onTap: () => ref
                        .read(mapFilterProvider.notifier)
                        .setLayers(showMarkers: !filterState.showMarkers),
                  ),
                ],
              ),
            ),
            if (activeIssue != null)
              Positioned(
                left: CityFixSpacing.md,
                right: CityFixSpacing.md,
                bottom: CityFixSpacing.md,
                child: CityFixIssueCard(
                  issue: activeIssue,
                  compact: true,
                  distanceLabel: DistanceUtils.formatDistance(
                    userCoords,
                    activeIssue.location.coordinates,
                  ),
                  onTap: () => context.push('/issues/${activeIssue.id}'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FloatingMapAction extends StatelessWidget {
  const _FloatingMapAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: CityFixColors.sidebarBg.withValues(alpha: 0.94),
        borderRadius: CityFixRadii.badgeRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: CityFixRadii.badgeRadius,
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              borderRadius: CityFixRadii.badgeRadius,
              border: Border.all(color: CityFixColors.border),
            ),
            child: Icon(icon, size: 19, color: CityFixColors.textPrimary),
          ),
        ),
      ),
    );
  }
}

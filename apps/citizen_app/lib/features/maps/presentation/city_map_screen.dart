import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/models/citizen_models.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/utils/distance_utils.dart';
import '../../../core/utils/iterable_utils.dart';

/// Route 16: `/map` — Interactive India City Map with status filters & selected preview.
class CityMapScreen extends ConsumerStatefulWidget {
  const CityMapScreen({super.key});

  @override
  ConsumerState<CityMapScreen> createState() => _CityMapScreenState();
}

class _CityMapScreenState extends ConsumerState<CityMapScreen> {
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
      if (next != null) {
        _mapController.focusOn(next, zoom: 6.5);
      }
    });
    ref.listenManual<CitizenSettings>(settingsProvider, (_, next) {
      _mapController.setSurfaceStyle(next.preferredMapStyle);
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
    final allIssues = ref.watch(issuesProvider);
    final filteredIssues = ref.watch(filteredMapIssuesProvider);
    final filterState = ref.watch(mapFilterProvider);
    final userCoords = ref.watch(userLocationCoordinatesProvider);
    final profile = ref.watch(userProfileProvider);

    final pendingCount = allIssues.where((i) => i.status.isOpen).length;
    final inProgressCount = allIssues
        .where((i) => i.status == IssueStatus.inProgress)
        .length;
    final resolvedCount = allIssues.where((i) => i.status.isCompleted).length;

    final activeIssue = _selectedIssue != null
        ? filteredIssues.where((i) => i.id == _selectedIssue!.id).firstOrNull
        : null;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                CityFixSpacing.md,
                CityFixSpacing.sm,
                CityFixSpacing.sm,
                CityFixSpacing.xs,
              ),
              child: Row(
                children: <Widget>[
                  const Expanded(
                    child: CityFixBrandHeader(logoSize: 28, showTagline: false),
                  ),
                  IconButton(
                    tooltip: 'Search issues',
                    onPressed: () => context.push('/search'),
                    icon: const Icon(CityFixIcons.search),
                  ),
                  Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      IconButton(
                        tooltip: 'Map filters',
                        onPressed: () => context.push('/map/filters'),
                        icon: const Icon(CityFixIcons.filter),
                      ),
                      if (filterState.hasActiveFilters)
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: CityFixColors.primaryAccent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: CityFixSpacing.md,
                ),
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(right: CityFixSpacing.xs),
                    child: CityFixFilterChip(
                      label: 'All',
                      count: allIssues.length,
                      isSelected: filterState.selectedStatuses.isEmpty,
                      onTap: () => ref
                          .read(mapFilterProvider.notifier)
                          .setSingleStatusFilter(null),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: CityFixSpacing.xs),
                    child: CityFixFilterChip(
                      label: 'Pending',
                      count: pendingCount,
                      isSelected: filterState.selectedStatuses.contains(
                        IssueStatus.submitted,
                      ),
                      onTap: () => ref
                          .read(mapFilterProvider.notifier)
                          .setSingleStatusFilter(IssueStatus.submitted),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: CityFixSpacing.xs),
                    child: CityFixFilterChip(
                      label: 'In Progress',
                      count: inProgressCount,
                      isSelected: filterState.selectedStatuses.contains(
                        IssueStatus.inProgress,
                      ),
                      onTap: () => ref
                          .read(mapFilterProvider.notifier)
                          .setSingleStatusFilter(IssueStatus.inProgress),
                    ),
                  ),
                  CityFixFilterChip(
                    label: 'Resolved',
                    count: resolvedCount,
                    isSelected: filterState.selectedStatuses.contains(
                      IssueStatus.resolved,
                    ),
                    onTap: () => ref
                        .read(mapFilterProvider.notifier)
                        .setSingleStatusFilter(IssueStatus.resolved),
                  ),
                ],
              ),
            ),
            const SizedBox(height: CityFixSpacing.xs),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  CityFixSpacing.md,
                  0,
                  CityFixSpacing.md,
                  CityFixSpacing.md,
                ),
                child: Stack(
                  children: <Widget>[
                    CityFixMapView(
                      issues: filteredIssues,
                      controller: _mapController,
                      emptyMessage: profile?.city != null
                          ? 'No civic issues in ${profile!.city} view'
                          : 'No civic issues reported in this view',
                      onIssueTap: (issue) {
                        setState(() => _selectedIssue = issue);
                      },
                      onMapTap: (_) {
                        if (_selectedIssue != null) {
                          setState(() => _selectedIssue = null);
                        }
                      },
                    ),
                    Positioned(
                      top: CityFixSpacing.sm,
                      right: CityFixSpacing.sm,
                      child: Material(
                        color: CityFixColors.sidebarBg.withValues(alpha: 0.92),
                        borderRadius: CityFixRadii.badgeRadius,
                        child: InkWell(
                          onTap: () => context.push('/map/fullscreen'),
                          borderRadius: CityFixRadii.badgeRadius,
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              borderRadius: CityFixRadii.badgeRadius,
                              border: Border.all(color: CityFixColors.border),
                            ),
                            child: const Icon(
                              Icons.fullscreen_rounded,
                              size: 20,
                              color: CityFixColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (activeIssue != null)
                      Positioned(
                        left: CityFixSpacing.sm,
                        right: CityFixSpacing.sm,
                        bottom: CityFixSpacing.sm,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            CityFixIssueCard(
                              issue: activeIssue,
                              compact: true,
                              distanceLabel: DistanceUtils.formatDistance(
                                userCoords,
                                activeIssue.location.coordinates,
                              ),
                              onTap: () =>
                                  context.push('/issues/${activeIssue.id}'),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

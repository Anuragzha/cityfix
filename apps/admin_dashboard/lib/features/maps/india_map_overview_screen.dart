import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/admin_filter_state.dart';
import '../../core/providers/admin_providers.dart';
import '../../shared/widgets/admin_page_header.dart';
import '../../shared/widgets/global_filter_bar.dart';
import '../../shared/widgets/issue_assignment_dialog.dart';
import '../../shared/widgets/issue_status_dialog.dart';

/// Screen 3: India-Wide Map Overview (`/map`) — full India map command
/// interface with state/city/PIN/category/status filters and slide-over inspector.
class IndiaMapOverviewScreen extends ConsumerStatefulWidget {
  const IndiaMapOverviewScreen({super.key});

  @override
  ConsumerState<IndiaMapOverviewScreen> createState() =>
      _IndiaMapOverviewScreenState();
}

class _IndiaMapOverviewScreenState
    extends ConsumerState<IndiaMapOverviewScreen> {
  late final CityFixMapController _mapController;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(adminSettingsProvider);
    final filter = ref.read(adminFilterProvider);
    final target = resolveCameraTargetForFilter(filter);
    _mapController = CityFixMapController(
      initialCenter: target.center,
      initialZoom: target.zoom,
      initialStyle: settings.defaultMapStyle,
      initialLayers: CityFixMapLayerConfig(
        showHeatmap: filter.showHeatmap,
        showMarkers: filter.showMarkers,
        showClusters: filter.showClusters,
        showStateBoundaries: settings.showStateBoundaries,
        showCityLabels: settings.showCityLabels,
        showUserLocation: false,
      ),
    );
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(adminFilterProvider);
    final issues = ref.watch(filteredIssuesProvider);
    final selectedId = ref.watch(selectedMapIssueIdProvider);

    CivicIssue? selectedIssue;
    if (selectedId != null) {
      for (final item in issues) {
        if (item.id == selectedId) {
          selectedIssue = item;
          break;
        }
      }
    }

    ref.listen<AdminFilterState>(adminFilterProvider, (prev, next) {
      _mapController.updateLayers(
        _mapController.layers.copyWith(
          showHeatmap: next.showHeatmap,
          showMarkers: next.showMarkers,
          showClusters: next.showClusters,
        ),
      );
      if (!ref.read(adminSettingsProvider).autoFocusMapOnFilter) return;
      final target = resolveCameraTargetForFilter(
        next,
        filteredIssues: ref.read(filteredIssuesProvider),
      );
      _mapController.focusOn(target.center, zoom: target.zoom);
    });

    return SingleChildScrollView(
      padding: CityFixSpacing.pagePaddingDesktop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AdminPageHeader(
            title: 'India-Wide Map Overview',
            subtitle:
                'National civic command map bounded strictly within India',
            scopeLabel: filter.scopeLabel,
            actions: <Widget>[
              CityFixButton(
                label: 'Fit Issues',
                size: CityFixButtonSize.small,
                variant: CityFixButtonVariant.outlined,
                icon: Icons.fit_screen_rounded,
                onPressed: () => _mapController.fitIssues(issues),
              ),
              CityFixButton(
                label: 'Priority Intel',
                size: CityFixButtonSize.small,
                variant: CityFixButtonVariant.secondary,
                icon: CityFixIcons.intelligence,
                onPressed: () => context.go('/intelligence'),
              ),
            ],
          ),
          const SizedBox(height: CityFixSpacing.md),

          const GlobalFilterBar(showCategoryChips: true, showStatusChips: true),
          const SizedBox(height: CityFixSpacing.sm),

          // Layer controls bar
          CityFixCard(
            variant: CityFixCardVariant.subtle,
            padding: const EdgeInsets.symmetric(
              horizontal: CityFixSpacing.md,
              vertical: CityFixSpacing.xs,
            ),
            child: Wrap(
              spacing: CityFixSpacing.sm,
              runSpacing: CityFixSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                const Text('Layers:', style: CityFixTypography.labelMedium),
                CityFixFilterChip(
                  label: 'Markers',
                  isSelected: _mapController.layers.showMarkers,
                  onTap: () {
                    final next = !_mapController.layers.showMarkers;
                    _mapController.updateLayers(
                      _mapController.layers.copyWith(showMarkers: next),
                    );
                    ref
                        .read(adminFilterProvider.notifier)
                        .setLayerFlags(showMarkers: next);
                  },
                ),
                CityFixFilterChip(
                  label: 'Heatmap',
                  isSelected: _mapController.layers.showHeatmap,
                  onTap: () {
                    final next = !_mapController.layers.showHeatmap;
                    _mapController.updateLayers(
                      _mapController.layers.copyWith(showHeatmap: next),
                    );
                    ref
                        .read(adminFilterProvider.notifier)
                        .setLayerFlags(showHeatmap: next);
                  },
                ),
                CityFixFilterChip(
                  label: 'Clusters',
                  isSelected: _mapController.layers.showClusters,
                  onTap: () {
                    final next = !_mapController.layers.showClusters;
                    _mapController.updateLayers(
                      _mapController.layers.copyWith(showClusters: next),
                    );
                    ref
                        .read(adminFilterProvider.notifier)
                        .setLayerFlags(showClusters: next);
                  },
                ),
                CityFixFilterChip(
                  label: 'State Borders',
                  isSelected: _mapController.layers.showStateBoundaries,
                  onTap: () {
                    setState(() {
                      _mapController.updateLayers(
                        _mapController.layers.copyWith(
                          showStateBoundaries:
                              !_mapController.layers.showStateBoundaries,
                        ),
                      );
                    });
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: CityFixSpacing.md),

          // Map + Slide-over Inspector
          LayoutBuilder(
            builder: (context, constraints) {
              final isSplit = constraints.maxWidth >= 1020;

              final mapPanel = CityFixCard(
                padding: const EdgeInsets.all(CityFixSpacing.sm),
                child: CityFixMapView(
                  issues: issues,
                  controller: _mapController,
                  height: isSplit ? 540 : 420,
                  onIssueTap: (issue) {
                    ref
                        .read(selectedMapIssueIdProvider.notifier)
                        .select(issue.id);
                  },
                  onMapTap: (_) {
                    ref.read(selectedMapIssueIdProvider.notifier).select(null);
                  },
                ),
              );

              final inspector = _MapIssueInspectorCard(
                issues: issues,
                selectedIssue: selectedIssue,
                onSelectIssue: (issue) {
                  ref
                      .read(selectedMapIssueIdProvider.notifier)
                      .select(issue.id);
                  _mapController.selectIssue(issue.id);
                  _mapController.focusOn(issue.location.coordinates, zoom: 8.5);
                },
                onClearSelection: () {
                  ref.read(selectedMapIssueIdProvider.notifier).select(null);
                  _mapController.selectIssue(null);
                },
              );

              if (isSplit) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(flex: 13, child: mapPanel),
                    const SizedBox(width: CityFixSpacing.md),
                    SizedBox(width: 340, child: inspector),
                  ],
                );
              }

              return Column(
                children: <Widget>[
                  mapPanel,
                  const SizedBox(height: CityFixSpacing.md),
                  inspector,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MapIssueInspectorCard extends StatelessWidget {
  const _MapIssueInspectorCard({
    required this.issues,
    required this.selectedIssue,
    required this.onSelectIssue,
    required this.onClearSelection,
  });

  final List<CivicIssue> issues;
  final CivicIssue? selectedIssue;
  final ValueChanged<CivicIssue> onSelectIssue;
  final VoidCallback onClearSelection;

  @override
  Widget build(BuildContext context) {
    if (selectedIssue != null) {
      final issue = selectedIssue!;
      return CityFixCard(
        padding: const EdgeInsets.all(CityFixSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Expanded(
                  child: Text(
                    'Selected Issue Inspector',
                    style: CityFixTypography.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Clear selection',
                  onPressed: onClearSelection,
                  icon: const Icon(CityFixIcons.close, size: 18),
                ),
              ],
            ),
            const Divider(height: CityFixSpacing.md),
            Wrap(
              spacing: CityFixSpacing.xs,
              runSpacing: CityFixSpacing.xs,
              children: <Widget>[
                CityFixPriorityBadge(severity: issue.severity, compact: true),
                CityFixStatusBadge(status: issue.status, compact: true),
              ],
            ),
            const SizedBox(height: CityFixSpacing.sm),
            Text(issue.title, style: CityFixTypography.titleMedium),
            const SizedBox(height: CityFixSpacing.xxs),
            Text(issue.id, style: CityFixTypography.labelSmall),
            const SizedBox(height: CityFixSpacing.sm),
            Text(issue.description, style: CityFixTypography.bodySmall),
            const SizedBox(height: CityFixSpacing.md),
            _InspectorDetailLine(
              icon: CityFixIcons.location,
              label: issue.location.formattedSummary,
            ),
            const SizedBox(height: CityFixSpacing.xs),
            _InspectorDetailLine(
              icon: CityFixIcons.forCategory(issue.category),
              label:
                  '${issue.category.label} • ${issue.assignedDepartmentId ?? 'Unassigned'}',
            ),
            if (issue.assignedStaffId != null) ...<Widget>[
              const SizedBox(height: CityFixSpacing.xs),
              _InspectorDetailLine(
                icon: Icons.engineering_rounded,
                label: 'Officer: ${issue.assignedStaffId}',
              ),
            ],
            const SizedBox(height: CityFixSpacing.lg),
            CityFixButton(
              label: 'Inspect Full Details',
              isExpanded: true,
              size: CityFixButtonSize.small,
              onPressed: () => context.go('/issues/${issue.id}'),
            ),
            const SizedBox(height: CityFixSpacing.xs),
            Row(
              children: <Widget>[
                Expanded(
                  child: CityFixButton(
                    label: 'Assign',
                    size: CityFixButtonSize.small,
                    variant: CityFixButtonVariant.secondary,
                    onPressed: () => IssueAssignmentDialog.show(context, issue),
                  ),
                ),
                const SizedBox(width: CityFixSpacing.xs),
                Expanded(
                  child: CityFixButton(
                    label: 'Status',
                    size: CityFixButtonSize.small,
                    variant: CityFixButtonVariant.outlined,
                    onPressed: () => IssueStatusDialog.show(context, issue),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return CityFixCard(
      padding: const EdgeInsets.all(CityFixSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          CityFixSectionHeader(
            title: 'Map Markers',
            subtitle: issues.isEmpty
                ? 'Zero issues in current geographic filter'
                : '${issues.length} issue(s) plotted — select to inspect',
          ),
          const SizedBox(height: CityFixSpacing.md),
          if (issues.isEmpty)
            const CityFixEmptyState(
              compact: true,
              wrapInCard: false,
              icon: CityFixIcons.map,
              title: 'No markers in view',
              message:
                  'Reports submitted by citizens or loaded from Firestore will render here.',
            )
          else
            Column(
              children: issues.take(6).map((issue) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: CityFixSpacing.xs),
                  child: CityFixIssueCard(
                    issue: issue,
                    compact: true,
                    onTap: () => onSelectIssue(issue),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

class _InspectorDetailLine extends StatelessWidget {
  const _InspectorDetailLine({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 15, color: CityFixColors.primaryAccent),
        const SizedBox(width: CityFixSpacing.xs),
        Expanded(child: Text(label, style: CityFixTypography.bodySmall)),
      ],
    );
  }
}

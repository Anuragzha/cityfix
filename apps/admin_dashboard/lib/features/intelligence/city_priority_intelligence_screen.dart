import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/admin_analytics_summary.dart';
import '../../core/models/admin_filter_state.dart';
import '../../core/providers/admin_providers.dart';
import '../../shared/widgets/admin_page_header.dart';
import '../../shared/widgets/global_filter_bar.dart';

/// Screen 4: City Priority Intelligence (`/intelligence`) — SIGNATURE FEATURE.
/// Central large India/City priority map (>= 55-60% width on desktop) paired
/// with critical problem areas, concentration hotspots, category geographical
/// breakdown, city-wise & state-wise distribution, PIN filtering, and severity.
class CityPriorityIntelligenceScreen extends ConsumerStatefulWidget {
  const CityPriorityIntelligenceScreen({super.key});

  @override
  ConsumerState<CityPriorityIntelligenceScreen> createState() =>
      _CityPriorityIntelligenceScreenState();
}

class _CityPriorityIntelligenceScreenState
    extends ConsumerState<CityPriorityIntelligenceScreen> {
  late final CityFixMapController _mapController;
  bool _showCityTab = true;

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
        showHeatmap: true,
        showMarkers: true,
        showClusters: true,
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
    final summary = ref.watch(analyticsSummaryProvider);

    ref.listen<AdminFilterState>(adminFilterProvider, (prev, next) {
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
            title: 'City Priority Intelligence',
            subtitle:
                'Geospatial severity concentration, hotspot ranking, and regional triage matrix',
            scopeLabel: filter.scopeLabel,
            actions: <Widget>[
              CityFixButton(
                label: 'Fit Priority Zone',
                size: CityFixButtonSize.small,
                variant: CityFixButtonVariant.outlined,
                icon: Icons.center_focus_strong_rounded,
                onPressed: () => _mapController.fitIssues(issues),
              ),
              CityFixButton(
                label: 'Heatmap Studio',
                size: CityFixButtonSize.small,
                variant: CityFixButtonVariant.secondary,
                icon: Icons.layers_rounded,
                onPressed: () => context.go('/heatmap'),
              ),
            ],
          ),
          const SizedBox(height: CityFixSpacing.md),

          const GlobalFilterBar(showCategoryChips: true),
          const SizedBox(height: CityFixSpacing.xs),

          // Severity Threshold Quick Strip
          CityFixCard(
            variant: CityFixCardVariant.subtle,
            padding: const EdgeInsets.symmetric(
              horizontal: CityFixSpacing.md,
              vertical: CityFixSpacing.xs,
            ),
            child: Wrap(
              spacing: CityFixSpacing.xs,
              runSpacing: CityFixSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                const Text(
                  'Priority Focus:',
                  style: CityFixTypography.labelMedium,
                ),
                CityFixFilterChip(
                  label: 'All Severities',
                  isSelected: filter.selectedSeverities.isEmpty,
                  onTap: () => ref
                      .read(adminFilterProvider.notifier)
                      .setSeverities(const <IssueSeverity>{}),
                ),
                CityFixFilterChip(
                  label: 'High & Critical',
                  isSelected:
                      filter.selectedSeverities.length == 2 &&
                      filter.selectedSeverities.contains(IssueSeverity.high) &&
                      filter.selectedSeverities.contains(
                        IssueSeverity.critical,
                      ),
                  onTap: () => ref
                      .read(adminFilterProvider.notifier)
                      .setSeverities(const <IssueSeverity>{
                        IssueSeverity.high,
                        IssueSeverity.critical,
                      }),
                ),
                CityFixFilterChip(
                  label: 'Critical Only',
                  isSelected:
                      filter.selectedSeverities.length == 1 &&
                      filter.selectedSeverities.contains(
                        IssueSeverity.critical,
                      ),
                  onTap: () =>
                      ref.read(adminFilterProvider.notifier).setSeverities(
                        const <IssueSeverity>{IssueSeverity.critical},
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: CityFixSpacing.md),

          // Signature Split: >=60% Central Priority Map + 40% Intelligence Panel
          LayoutBuilder(
            builder: (context, constraints) {
              final isDesktopSplit = constraints.maxWidth >= 1060;

              final mapColumn = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  CityFixCard(
                    padding: const EdgeInsets.all(CityFixSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        CityFixSectionHeader(
                          title: 'Priority Concentration Map',
                          subtitle: issues.isEmpty
                              ? 'Severity heatmap & cluster view ready for live telemetry'
                              : '${summary.hotspots.length} concentration zone(s) • ${issues.length} issue(s)',
                          leadingIcon: CityFixIcons.intelligence,
                          actionLabel: 'Recenter India',
                          actionIcon: CityFixIcons.myLocation,
                          onActionTap: () => _mapController.focusOn(
                            IndiaBounds.defaultCenter,
                            zoom: 1.0,
                          ),
                        ),
                        const SizedBox(height: CityFixSpacing.sm),
                        CityFixMapView(
                          issues: issues,
                          controller: _mapController,
                          height: isDesktopSplit ? 520 : 390,
                          emptyMessage:
                              'No priority hotspots detected in selected scope',
                          onIssueTap: (issue) =>
                              context.go('/issues/${issue.id}'),
                        ),
                        const SizedBox(height: CityFixSpacing.sm),
                        _SeverityIndicatorsStrip(summary: summary),
                      ],
                    ),
                  ),
                ],
              );

              final intelligenceColumn = Column(
                children: <Widget>[
                  _CriticalHotspotsCard(
                    hotspots: summary.hotspots,
                    onFocusHotspot: (hotspot) {
                      _mapController.focusOn(hotspot.coordinates, zoom: 8.5);
                    },
                  ),
                  const SizedBox(height: CityFixSpacing.md),
                  _CategoryGeographicalBreakdownCard(summary: summary),
                  const SizedBox(height: CityFixSpacing.md),
                  _RegionalDistributionCard(
                    showCityTab: _showCityTab,
                    onToggleTab: (showCity) =>
                        setState(() => _showCityTab = showCity),
                    cityMetrics: summary.cityDistribution,
                    stateMetrics: summary.stateDistribution,
                    onSelectMetric: (metric, isCity) {
                      final notifier = ref.read(adminFilterProvider.notifier);
                      if (isCity) {
                        notifier.setCityName(metric.name);
                      } else {
                        notifier.setStateFilter(metric.code);
                      }
                      _mapController.focusOn(metric.coordinates, zoom: 6.5);
                    },
                  ),
                ],
              );

              if (isDesktopSplit) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // >=60% width dedicated to Central Priority Map
                    Expanded(
                      key: const ValueKey<String>(
                        'intelligence_priority_map_pane',
                      ),
                      flex: 62,
                      child: mapColumn,
                    ),
                    const SizedBox(width: CityFixSpacing.md),
                    Expanded(flex: 38, child: intelligenceColumn),
                  ],
                );
              }

              return Column(
                children: <Widget>[
                  mapColumn,
                  const SizedBox(height: CityFixSpacing.md),
                  intelligenceColumn,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SeverityIndicatorsStrip extends StatelessWidget {
  const _SeverityIndicatorsStrip({required this.summary});

  final AdminAnalyticsSummary summary;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: CityFixSpacing.xs,
      runSpacing: CityFixSpacing.xs,
      children: IssueSeverity.values.reversed.map((severity) {
        final count = summary.severityCounts[severity] ?? 0;
        final color = CityFixIcons.colorForSeverity(severity);
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: CityFixSpacing.sm,
            vertical: CityFixSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: CityFixColors.secondaryBg,
            borderRadius: CityFixRadii.badgeRadius,
            border: Border.all(color: CityFixColors.borderTint(color, 0.35)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(CityFixIcons.forSeverity(severity), size: 14, color: color),
              const SizedBox(width: 6),
              Text(
                '${severity.label}: ',
                style: CityFixTypography.labelSmall.copyWith(
                  color: CityFixColors.textSecondary,
                ),
              ),
              Text(
                '$count',
                style: CityFixTypography.numericLabel.copyWith(color: color),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _CriticalHotspotsCard extends StatelessWidget {
  const _CriticalHotspotsCard({
    required this.hotspots,
    required this.onFocusHotspot,
  });

  final List<RegionalHotspotMetric> hotspots;
  final ValueChanged<RegionalHotspotMetric> onFocusHotspot;

  @override
  Widget build(BuildContext context) {
    final visible = hotspots.take(5).toList();

    return CityFixCard(
      padding: const EdgeInsets.all(CityFixSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const CityFixSectionHeader(
            title: 'Critical Problem Areas',
            subtitle: 'Ranked concentration hotspots (click to focus)',
            leadingIcon: Icons.local_fire_department_rounded,
          ),
          const SizedBox(height: CityFixSpacing.sm),
          if (visible.isEmpty)
            const CityFixEmptyState(
              compact: true,
              wrapInCard: false,
              icon: Icons.radar_rounded,
              title: 'No critical hotspots',
              message:
                  'Hotspot clusters rank automatically when civic issues accumulate in a ward or PIN.',
            )
          else
            Column(
              children: visible.map((hotspot) {
                final color = CityFixIcons.colorForSeverity(
                  hotspot.highestSeverity,
                );
                return Padding(
                  padding: const EdgeInsets.only(bottom: CityFixSpacing.xs),
                  child: InkWell(
                    onTap: () => onFocusHotspot(hotspot),
                    borderRadius: CityFixRadii.inputRadius,
                    child: Container(
                      padding: const EdgeInsets.all(CityFixSpacing.sm),
                      decoration: BoxDecoration(
                        color: CityFixColors.secondaryBg,
                        borderRadius: CityFixRadii.inputRadius,
                        border: Border.all(color: CityFixColors.border),
                      ),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: CityFixColors.tint(color, 0.16),
                              borderRadius: CityFixRadii.badgeRadius,
                            ),
                            child: Center(
                              child: Text(
                                '${hotspot.totalCount}',
                                style: CityFixTypography.numericLabel.copyWith(
                                  color: color,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: CityFixSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  hotspot.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: CityFixTypography.titleSmall,
                                ),
                                Text(
                                  '${hotspot.subtitle} • ${hotspot.openCount} open',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: CityFixTypography.labelSmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: CityFixSpacing.xs),
                          CityFixPriorityBadge(
                            severity: hotspot.highestSeverity,
                            compact: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

class _CategoryGeographicalBreakdownCard extends StatelessWidget {
  const _CategoryGeographicalBreakdownCard({required this.summary});

  final AdminAnalyticsSummary summary;

  @override
  Widget build(BuildContext context) {
    final total = summary.totalIssues;

    return CityFixCard(
      padding: const EdgeInsets.all(CityFixSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const CityFixSectionHeader(
            title: 'Category Geographical Breakdown',
            subtitle: 'Share within current map & region filters',
          ),
          const SizedBox(height: CityFixSpacing.sm),
          ...CategoryConfig.defaults.map((config) {
            final count = summary.categoryCounts[config.category] ?? 0;
            final ratio = total > 0 ? count / total : 0.0;
            return Padding(
              padding: const EdgeInsets.only(bottom: CityFixSpacing.xs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(config.icon, size: 15, color: config.color),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          config.label,
                          style: CityFixTypography.bodySmall.copyWith(
                            color: CityFixColors.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        '$count (${(ratio * 100).round()}%)',
                        style: CityFixTypography.numericLabel,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: CityFixRadii.badgeRadius,
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 6,
                      backgroundColor: CityFixColors.divider,
                      valueColor: AlwaysStoppedAnimation<Color>(config.color),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _RegionalDistributionCard extends StatelessWidget {
  const _RegionalDistributionCard({
    required this.showCityTab,
    required this.onToggleTab,
    required this.cityMetrics,
    required this.stateMetrics,
    required this.onSelectMetric,
  });

  final bool showCityTab;
  final ValueChanged<bool> onToggleTab;
  final List<RegionalDistributionMetric> cityMetrics;
  final List<RegionalDistributionMetric> stateMetrics;
  final void Function(RegionalDistributionMetric metric, bool isCity)
  onSelectMetric;

  @override
  Widget build(BuildContext context) {
    final activeList = showCityTab ? cityMetrics : stateMetrics;
    final maxTotal = activeList.fold<int>(
      1,
      (prev, item) => item.totalCount > prev ? item.totalCount : prev,
    );

    return CityFixCard(
      padding: const EdgeInsets.all(CityFixSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Expanded(
                child: Text(
                  'Regional Distribution',
                  style: CityFixTypography.titleMedium,
                ),
              ),
              CityFixFilterChip(
                label: 'City',
                isSelected: showCityTab,
                onTap: () => onToggleTab(true),
              ),
              const SizedBox(width: CityFixSpacing.xs),
              CityFixFilterChip(
                label: 'State',
                isSelected: !showCityTab,
                onTap: () => onToggleTab(false),
              ),
            ],
          ),
          const SizedBox(height: CityFixSpacing.sm),
          if (activeList.isEmpty)
            const CityFixEmptyState(
              compact: true,
              wrapInCard: false,
              icon: Icons.bar_chart_rounded,
              title: 'No regional telemetry yet',
              message:
                  'City-wise and state-wise distributions populate once reports arrive.',
            )
          else
            Column(
              children: activeList.take(6).map((item) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: CityFixSpacing.xs),
                  child: InkWell(
                    onTap: () => onSelectMetric(item, showCityTab),
                    borderRadius: CityFixRadii.inputRadius,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: CityFixTypography.labelMedium,
                              ),
                            ),
                            Text(
                              '${item.totalCount} (${item.openCount} open)',
                              style: CityFixTypography.numericLabel.copyWith(
                                color: CityFixColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: CityFixRadii.badgeRadius,
                          child: LinearProgressIndicator(
                            value: item.totalCount / maxTotal,
                            minHeight: 6,
                            backgroundColor: CityFixColors.divider,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              CityFixColors.primaryAccent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

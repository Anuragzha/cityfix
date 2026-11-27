import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/models/admin_analytics_summary.dart';
import '../../core/models/admin_filter_state.dart';
import '../../core/providers/admin_providers.dart';
import '../../shared/widgets/admin_page_header.dart';
import '../../shared/widgets/global_region_filter_drawer.dart';

/// Screen 2: Main Dashboard (`/dashboard`) — 4 KPI cards, large interactive
/// India map + heatmap card, Issues by Category donut card, Recent Activities,
/// and Date/State/City/PIN quick filters.
class DashboardOverviewScreen extends ConsumerStatefulWidget {
  const DashboardOverviewScreen({super.key});

  @override
  ConsumerState<DashboardOverviewScreen> createState() =>
      _DashboardOverviewScreenState();
}

class _DashboardOverviewScreenState
    extends ConsumerState<DashboardOverviewScreen> {
  late final CityFixMapController _mapController;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(adminSettingsProvider);
    _mapController = CityFixMapController(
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
    final activities = ref.watch(adminActivitiesProvider);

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
            title: 'Dashboard',
            subtitle: 'Overview of civic issues and resolutions',
            scopeLabel: filter.scopeLabel,
            actions: <Widget>[
              SizedBox(
                width: 184,
                child: DropdownButtonHideUnderline(
                  child: DropdownButtonFormField<DateRangePreset>(
                    key: ValueKey<DateRangePreset>(filter.dateRange.preset),
                    initialValue: filter.dateRange.preset,
                    isExpanded: true,
                    isDense: true,
                    dropdownColor: CityFixColors.cardBg,
                    decoration: const InputDecoration(
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: CityFixSpacing.sm,
                        vertical: 10,
                      ),
                      prefixIcon: Icon(CityFixIcons.calendar, size: 16),
                    ),
                    items: const <DropdownMenuItem<DateRangePreset>>[
                      DropdownMenuItem(
                        value: DateRangePreset.allTime,
                        child: Text('All Time'),
                      ),
                      DropdownMenuItem(
                        value: DateRangePreset.last7Days,
                        child: Text('Last 7 Days'),
                      ),
                      DropdownMenuItem(
                        value: DateRangePreset.last30Days,
                        child: Text('Last 30 Days'),
                      ),
                      DropdownMenuItem(
                        value: DateRangePreset.last90Days,
                        child: Text('Last 90 Days'),
                      ),
                    ],
                    onChanged: (preset) {
                      if (preset == null) return;
                      ref
                          .read(adminFilterProvider.notifier)
                          .setDateRange(DateRangeFilter(preset: preset));
                    },
                  ),
                ),
              ),
              CityFixButton(
                label: 'Region & PIN',
                size: CityFixButtonSize.small,
                variant: CityFixButtonVariant.outlined,
                icon: CityFixIcons.location,
                onPressed: () => GlobalRegionFilterDrawer.show(context),
              ),
              if (filter.hasActiveFilters)
                CityFixButton(
                  label: 'Reset',
                  size: CityFixButtonSize.small,
                  variant: CityFixButtonVariant.ghost,
                  icon: CityFixIcons.close,
                  onPressed: () =>
                      ref.read(adminFilterProvider.notifier).resetAll(),
                ),
            ],
          ),
          const SizedBox(height: CityFixSpacing.lg),

          // 4 KPI Cards Row
          _DashboardKpiRow(summary: summary),
          const SizedBox(height: CityFixSpacing.lg),

          // Primary Visualization Row: Interactive Map + Donut + Recent Activities
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;

              if (width >= 1040) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      flex: 11,
                      child: _DashboardMapCard(
                        issues: issues,
                        controller: _mapController,
                        onOpenFullMap: () => context.go('/map'),
                        onOpenIntelligence: () => context.go('/intelligence'),
                        onSelectIssue: (issue) =>
                            context.go('/issues/${issue.id}'),
                      ),
                    ),
                    const SizedBox(width: CityFixSpacing.md),
                    Expanded(
                      flex: 6,
                      child: _DashboardCategoryCard(summary: summary),
                    ),
                    const SizedBox(width: CityFixSpacing.md),
                    Expanded(
                      flex: 6,
                      child: _DashboardRecentActivitiesCard(
                        activities: activities,
                        onViewAll: () => context.go('/issues'),
                        onTapActivity: (item) {
                          if (item.issueId != null) {
                            context.go('/issues/${item.issueId}');
                          }
                        },
                      ),
                    ),
                  ],
                );
              }

              if (width >= 760) {
                return Column(
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          flex: 12,
                          child: _DashboardMapCard(
                            issues: issues,
                            controller: _mapController,
                            onOpenFullMap: () => context.go('/map'),
                            onOpenIntelligence: () =>
                                context.go('/intelligence'),
                            onSelectIssue: (issue) =>
                                context.go('/issues/${issue.id}'),
                          ),
                        ),
                        const SizedBox(width: CityFixSpacing.md),
                        Expanded(
                          flex: 9,
                          child: _DashboardCategoryCard(summary: summary),
                        ),
                      ],
                    ),
                    const SizedBox(height: CityFixSpacing.md),
                    _DashboardRecentActivitiesCard(
                      activities: activities,
                      onViewAll: () => context.go('/issues'),
                      onTapActivity: (item) {
                        if (item.issueId != null) {
                          context.go('/issues/${item.issueId}');
                        }
                      },
                    ),
                  ],
                );
              }

              return Column(
                children: <Widget>[
                  _DashboardMapCard(
                    issues: issues,
                    controller: _mapController,
                    onOpenFullMap: () => context.go('/map'),
                    onOpenIntelligence: () => context.go('/intelligence'),
                    onSelectIssue: (issue) => context.go('/issues/${issue.id}'),
                  ),
                  const SizedBox(height: CityFixSpacing.md),
                  _DashboardCategoryCard(summary: summary),
                  const SizedBox(height: CityFixSpacing.md),
                  _DashboardRecentActivitiesCard(
                    activities: activities,
                    onViewAll: () => context.go('/issues'),
                    onTapActivity: (item) {
                      if (item.issueId != null) {
                        context.go('/issues/${item.issueId}');
                      }
                    },
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: CityFixSpacing.lg),

          // Quick Operations Navigation Strip
          CityFixCard(
            variant: CityFixCardVariant.subtle,
            padding: const EdgeInsets.all(CityFixSpacing.md),
            child: Wrap(
              spacing: CityFixSpacing.sm,
              runSpacing: CityFixSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                const Text(
                  'Command Quick Links:',
                  style: CityFixTypography.labelMedium,
                ),
                IntrinsicWidth(
                  child: CityFixButton(
                    label: 'City Priority Intelligence',
                    size: CityFixButtonSize.small,
                    variant: CityFixButtonVariant.secondary,
                    icon: CityFixIcons.intelligence,
                    onPressed: () => context.go('/intelligence'),
                  ),
                ),
                IntrinsicWidth(
                  child: CityFixButton(
                    label: 'Heatmap Studio',
                    size: CityFixButtonSize.small,
                    variant: CityFixButtonVariant.outlined,
                    icon: Icons.layers_rounded,
                    onPressed: () => context.go('/heatmap'),
                  ),
                ),
                IntrinsicWidth(
                  child: CityFixButton(
                    label: 'Browse 36 States & UTs',
                    size: CityFixButtonSize.small,
                    variant: CityFixButtonVariant.outlined,
                    icon: Icons.public_rounded,
                    onPressed: () => context.go('/filters/region'),
                  ),
                ),
                IntrinsicWidth(
                  child: CityFixButton(
                    label: 'PIN Code Filters',
                    size: CityFixButtonSize.small,
                    variant: CityFixButtonVariant.outlined,
                    icon: CityFixIcons.pinCode,
                    onPressed: () => context.go('/filters/pincode'),
                  ),
                ),
                IntrinsicWidth(
                  child: CityFixButton(
                    label: 'Reports & Export',
                    size: CityFixButtonSize.small,
                    variant: CityFixButtonVariant.outlined,
                    icon: Icons.description_rounded,
                    onPressed: () => context.go('/reports'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardKpiRow extends StatelessWidget {
  const _DashboardKpiRow({required this.summary});

  final AdminAnalyticsSummary summary;

  static final NumberFormat _intFmt = NumberFormat.decimalPattern();

  @override
  Widget build(BuildContext context) {
    final cards = <Widget>[
      CityFixKpiCard(
        label: 'Total Issues',
        value: _intFmt.format(summary.totalIssues),
        icon: CityFixIcons.issues,
        accentColor: CityFixColors.secondaryAccent,
        caption: summary.totalIssues == 0
            ? 'No active reports in scope'
            : '${summary.hotspots.length} active locations',
        onTap: () => context.go('/issues'),
      ),
      CityFixKpiCard(
        label: 'Pending',
        value: _intFmt.format(summary.pendingCount),
        icon: Icons.schedule_rounded,
        accentColor: CityFixColors.warning,
        caption: 'Submitted & triaged',
        onTap: () => context.go('/issues'),
      ),
      CityFixKpiCard(
        label: 'In Progress',
        value: _intFmt.format(summary.inProgressCount),
        icon: Icons.sync_rounded,
        accentColor: CityFixColors.secondaryAccent,
        caption: 'Field crews dispatched',
        onTap: () => context.go('/issues'),
      ),
      CityFixKpiCard(
        label: 'Resolved',
        value: _intFmt.format(summary.resolvedCount),
        icon: CityFixIcons.check,
        accentColor: CityFixColors.success,
        caption: summary.resolvedCount == 0
            ? 'Awaiting completed tickets'
            : '${summary.slaCompliancePercent.round()}% within SLA',
        onTap: () => context.go('/analytics'),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 960) {
          return Row(
            children: <Widget>[
              for (var i = 0; i < cards.length; i++) ...<Widget>[
                Expanded(child: cards[i]),
                if (i < cards.length - 1)
                  const SizedBox(width: CityFixSpacing.md),
              ],
            ],
          );
        }

        if (constraints.maxWidth >= 560) {
          return Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(child: cards[0]),
                  const SizedBox(width: CityFixSpacing.md),
                  Expanded(child: cards[1]),
                ],
              ),
              const SizedBox(height: CityFixSpacing.md),
              Row(
                children: <Widget>[
                  Expanded(child: cards[2]),
                  const SizedBox(width: CityFixSpacing.md),
                  Expanded(child: cards[3]),
                ],
              ),
            ],
          );
        }

        return Column(
          children: <Widget>[
            for (var i = 0; i < cards.length; i++) ...<Widget>[
              cards[i],
              if (i < cards.length - 1)
                const SizedBox(height: CityFixSpacing.sm),
            ],
          ],
        );
      },
    );
  }
}

class _DashboardMapCard extends StatelessWidget {
  const _DashboardMapCard({
    required this.issues,
    required this.controller,
    required this.onOpenFullMap,
    required this.onOpenIntelligence,
    required this.onSelectIssue,
  });

  final List<CivicIssue> issues;
  final CityFixMapController controller;
  final VoidCallback onOpenFullMap;
  final VoidCallback onOpenIntelligence;
  final ValueChanged<CivicIssue> onSelectIssue;

  @override
  Widget build(BuildContext context) {
    return CityFixCard(
      padding: const EdgeInsets.all(CityFixSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          CityFixSectionHeader(
            title: 'India Issue Map & Heatmap',
            subtitle: issues.isEmpty
                ? 'Live geospatial view ready for incoming citizen reports'
                : '${issues.length} matching issue(s) plotted',
            actionLabel: 'Full Map',
            onActionTap: onOpenFullMap,
          ),
          const SizedBox(height: CityFixSpacing.sm),
          CityFixMapView(
            issues: issues,
            controller: controller,
            height: 332,
            onIssueTap: onSelectIssue,
          ),
          const SizedBox(height: CityFixSpacing.xs),
          Row(
            children: <Widget>[
              const Icon(
                CityFixIcons.intelligence,
                size: 14,
                color: CityFixColors.primaryAccent,
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Switch Map / Satellite or inspect regional priority hotspots.',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: CityFixTypography.labelSmall,
                ),
              ),
              TextButton(
                onPressed: onOpenIntelligence,
                child: const Text('Priority Intel'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DashboardCategoryCard extends StatelessWidget {
  const _DashboardCategoryCard({required this.summary});

  final AdminAnalyticsSummary summary;

  @override
  Widget build(BuildContext context) {
    return CityFixCard(
      padding: const EdgeInsets.all(CityFixSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const CityFixSectionHeader(
            title: 'Issues by Category',
            subtitle: 'Breakdown across civic divisions',
          ),
          const SizedBox(height: CityFixSpacing.md),
          CityFixDonutChart(
            segments: summary.categoryDonutSegments,
            centerLabel: 'Total',
            size: 132,
            strokeWidth: 20,
            showLegend: true,
            showPercentages: true,
          ),
          const SizedBox(height: CityFixSpacing.sm),
          Text(
            summary.totalIssues == 0
                ? 'Zero reports recorded yet; percentages initialize at 0%.'
                : 'Showing share across ${summary.totalIssues} filtered issue(s).',
            style: CityFixTypography.labelSmall,
          ),
        ],
      ),
    );
  }
}

class _DashboardRecentActivitiesCard extends StatelessWidget {
  const _DashboardRecentActivitiesCard({
    required this.activities,
    required this.onViewAll,
    required this.onTapActivity,
  });

  final List<ActivityLogItem> activities;
  final VoidCallback onViewAll;
  final ValueChanged<ActivityLogItem> onTapActivity;

  static final DateFormat _timeFmt = DateFormat('MMM d • h:mm a');

  @override
  Widget build(BuildContext context) {
    final visible = activities.take(6).toList();

    return CityFixCard(
      padding: const EdgeInsets.all(CityFixSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          CityFixSectionHeader(
            title: 'Recent Activities',
            actionLabel: 'View All',
            onActionTap: onViewAll,
          ),
          const SizedBox(height: CityFixSpacing.sm),
          if (visible.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: CityFixSpacing.lg),
              child: CityFixEmptyState(
                compact: true,
                wrapInCard: false,
                icon: Icons.history_rounded,
                title: 'No recent activity',
                message:
                    'Issue triage, assignments, and status resolutions appear here automatically.',
              ),
            )
          else
            Column(
              children: visible.map((item) {
                final color = item.status != null
                    ? CityFixIcons.colorForStatus(item.status!)
                    : CityFixColors.primaryAccent;
                final icon = item.status != null
                    ? CityFixIcons.forStatus(item.status!)
                    : CityFixIcons.issues;

                return InkWell(
                  onTap: () => onTapActivity(item),
                  borderRadius: CityFixRadii.inputRadius,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: CityFixSpacing.xs,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: CityFixColors.tint(color, 0.16),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: CityFixColors.borderTint(color, 0.35),
                            ),
                          ),
                          child: Icon(icon, size: 15, color: color),
                        ),
                        const SizedBox(width: CityFixSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: CityFixTypography.titleSmall.copyWith(
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${item.subtitle} • ${_timeFmt.format(item.timestamp)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: CityFixTypography.labelSmall,
                              ),
                            ],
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

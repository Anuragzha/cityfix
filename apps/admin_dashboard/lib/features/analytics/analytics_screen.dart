import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/admin_providers.dart';
import '../../shared/widgets/admin_page_header.dart';
import '../../shared/widgets/global_filter_bar.dart';

/// Screen 15: Analytics (`/analytics`) — KPI row, trend chart, category donut &
/// bar charts, severity breakdown, state/city comparison, and SLA readout.
class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(adminFilterProvider);
    final summary = ref.watch(analyticsSummaryProvider);
    final settings = ref.watch(adminSettingsProvider);

    final resolutionLabel = summary.resolvedCount == 0
        ? '0h'
        : '${summary.averageResolutionHours.toStringAsFixed(1)}h';
    final slaLabel = '${summary.slaCompliancePercent.round()}%';

    return SingleChildScrollView(
      padding: CityFixSpacing.pagePaddingDesktop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AdminPageHeader(
            title: 'Analytics',
            subtitle:
                'Operational throughput, resolution velocity, and geographic SLA compliance',
            scopeLabel: filter.scopeLabel,
            actions: <Widget>[
              CityFixButton(
                label: 'Generate Report',
                size: CityFixButtonSize.small,
                icon: Icons.description_rounded,
                onPressed: () => context.go('/reports'),
              ),
            ],
          ),
          const SizedBox(height: CityFixSpacing.md),

          const GlobalFilterBar(showCategoryChips: true),
          const SizedBox(height: CityFixSpacing.lg),

          // KPI Row
          LayoutBuilder(
            builder: (context, constraints) {
              final kpis = <Widget>[
                CityFixKpiCard(
                  label: 'Total Reports',
                  value: '${summary.totalIssues}',
                  icon: CityFixIcons.issues,
                  accentColor: CityFixColors.secondaryAccent,
                ),
                CityFixKpiCard(
                  label: 'Active Backlog',
                  value: '${summary.pendingCount + summary.inProgressCount}',
                  icon: Icons.pending_actions_rounded,
                  accentColor: CityFixColors.warning,
                ),
                CityFixKpiCard(
                  label: 'Avg Resolution Time',
                  value: resolutionLabel,
                  icon: Icons.timer_rounded,
                  accentColor: CityFixColors.primaryAccent,
                  caption: summary.resolvedCount == 0
                      ? 'No resolved issues yet'
                      : 'Across ${summary.resolvedCount} resolved',
                ),
                CityFixKpiCard(
                  label: 'SLA Compliance',
                  value: slaLabel,
                  icon: CityFixIcons.check,
                  accentColor: CityFixColors.success,
                  caption: 'Target triage ${settings.defaultTriageSlaHours}h',
                ),
              ];

              if (constraints.maxWidth >= 960) {
                return Row(
                  children: <Widget>[
                    for (var i = 0; i < kpis.length; i++) ...<Widget>[
                      Expanded(child: kpis[i]),
                      if (i < kpis.length - 1)
                        const SizedBox(width: CityFixSpacing.md),
                    ],
                  ],
                );
              }

              return Wrap(
                spacing: CityFixSpacing.md,
                runSpacing: CityFixSpacing.md,
                children: kpis
                    .map(
                      (card) => SizedBox(
                        width: (constraints.maxWidth - CityFixSpacing.md) / 2,
                        child: card,
                      ),
                    )
                    .toList(),
              );
            },
          ),
          const SizedBox(height: CityFixSpacing.lg),

          // Trend + Category Donut
          LayoutBuilder(
            builder: (context, constraints) {
              final isSplit = constraints.maxWidth >= 960;

              final trendCard = CityFixCard(
                padding: const EdgeInsets.all(CityFixSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const CityFixSectionHeader(
                      title: 'Issue Intake Trend',
                      subtitle: 'Daily volume across active window',
                    ),
                    const SizedBox(height: CityFixSpacing.md),
                    CityFixTrendChart(
                      points: summary.trendPoints,
                      height: 210,
                      emptyLabel: 'No trend data recorded yet',
                    ),
                  ],
                ),
              );

              final donutCard = CityFixCard(
                padding: const EdgeInsets.all(CityFixSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const CityFixSectionHeader(
                      title: 'Category Share',
                      subtitle: 'Proportional breakdown',
                    ),
                    const SizedBox(height: CityFixSpacing.md),
                    CityFixDonutChart(
                      segments: summary.categoryDonutSegments,
                      size: 148,
                      strokeWidth: 22,
                    ),
                  ],
                ),
              );

              if (isSplit) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(flex: 13, child: trendCard),
                    const SizedBox(width: CityFixSpacing.md),
                    Expanded(flex: 9, child: donutCard),
                  ],
                );
              }

              return Column(
                children: <Widget>[
                  trendCard,
                  const SizedBox(height: CityFixSpacing.md),
                  donutCard,
                ],
              );
            },
          ),
          const SizedBox(height: CityFixSpacing.lg),

          // Category Bar + Severity Breakdown + State/City Comparison
          LayoutBuilder(
            builder: (context, constraints) {
              final isSplit = constraints.maxWidth >= 980;

              final barCard = CityFixCard(
                padding: const EdgeInsets.all(CityFixSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const CityFixSectionHeader(
                      title: 'Category Volume Comparison',
                      subtitle: 'Bar readout by civic division',
                    ),
                    const SizedBox(height: CityFixSpacing.md),
                    CityFixBarChart(
                      entries: summary.categoryBars,
                      height: 190,
                      emptyLabel: 'No category volume recorded yet',
                    ),
                  ],
                ),
              );

              final severityCard = CityFixCard(
                padding: const EdgeInsets.all(CityFixSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const CityFixSectionHeader(
                      title: 'Severity & SLA Readout',
                      subtitle: 'Priority distribution and escalation guard',
                    ),
                    const SizedBox(height: CityFixSpacing.md),
                    ...IssueSeverity.values.reversed.map((sev) {
                      final count = summary.severityCounts[sev] ?? 0;
                      final ratio = summary.totalIssues > 0
                          ? count / summary.totalIssues
                          : 0.0;
                      final color = CityFixIcons.colorForSeverity(sev);
                      return Padding(
                        padding: const EdgeInsets.only(
                          bottom: CityFixSpacing.sm,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Text(
                                  sev.label,
                                  style: CityFixTypography.bodySmall,
                                ),
                                Text(
                                  '$count',
                                  style: CityFixTypography.numericLabel
                                      .copyWith(color: color),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: CityFixRadii.badgeRadius,
                              child: LinearProgressIndicator(
                                value: ratio,
                                minHeight: 7,
                                backgroundColor: CityFixColors.divider,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  color,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              );

              final regionalCard = CityFixCard(
                padding: const EdgeInsets.all(CityFixSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const CityFixSectionHeader(
                      title: 'State & City Comparison',
                      subtitle: 'Top jurisdictions by report volume',
                    ),
                    const SizedBox(height: CityFixSpacing.md),
                    if (summary.stateDistribution.isEmpty)
                      const CityFixEmptyState(
                        compact: true,
                        wrapInCard: false,
                        icon: Icons.public_rounded,
                        title: 'No regional metrics yet',
                        message:
                            'Regional comparisons appear once issues are logged in any Indian State or UT.',
                      )
                    else
                      Column(
                        children: summary.stateDistribution.take(5).map((st) {
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: CityFixSpacing.xs,
                            ),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    st.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: CityFixTypography.labelMedium,
                                  ),
                                ),
                                Text(
                                  '${st.totalCount} total • ${st.resolvedCount} resolved',
                                  style: CityFixTypography.numericLabel
                                      .copyWith(
                                        color: CityFixColors.textSecondary,
                                      ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                ),
              );

              if (isSplit) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(flex: 9, child: barCard),
                    const SizedBox(width: CityFixSpacing.md),
                    Expanded(flex: 7, child: severityCard),
                    const SizedBox(width: CityFixSpacing.md),
                    Expanded(flex: 7, child: regionalCard),
                  ],
                );
              }

              return Column(
                children: <Widget>[
                  barCard,
                  const SizedBox(height: CityFixSpacing.md),
                  severityCard,
                  const SizedBox(height: CityFixSpacing.md),
                  regionalCard,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

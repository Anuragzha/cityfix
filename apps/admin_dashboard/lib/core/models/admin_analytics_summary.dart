import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

/// Priority concentration hotspot computed strictly from existing civic issues.
@immutable
class RegionalHotspotMetric {
  const RegionalHotspotMetric({
    required this.key,
    required this.title,
    required this.subtitle,
    required this.coordinates,
    required this.totalCount,
    required this.openCount,
    required this.criticalOrHighCount,
    required this.priorityScore,
    required this.dominantCategory,
    required this.highestSeverity,
    this.cityName,
    this.stateName,
    this.pinCode,
  });

  final String key;
  final String title;
  final String subtitle;
  final LatLng coordinates;
  final int totalCount;
  final int openCount;
  final int criticalOrHighCount;
  final double priorityScore;
  final IssueCategory dominantCategory;
  final IssueSeverity highestSeverity;
  final String? cityName;
  final String? stateName;
  final String? pinCode;
}

/// Distribution row for State-wise or City-wise issue comparison.
@immutable
class RegionalDistributionMetric {
  const RegionalDistributionMetric({
    required this.name,
    required this.code,
    required this.totalCount,
    required this.openCount,
    required this.resolvedCount,
    required this.criticalOrHighCount,
    required this.coordinates,
  });

  final String name;
  final String code;
  final int totalCount;
  final int openCount;
  final int resolvedCount;
  final int criticalOrHighCount;
  final LatLng coordinates;
}

/// Deterministic dashboard, intelligence, and analytics telemetry derived
/// strictly from real in-session or backend [CivicIssue] records.
@immutable
class AdminAnalyticsSummary {
  const AdminAnalyticsSummary({
    required this.totalIssues,
    required this.pendingCount,
    required this.inProgressCount,
    required this.resolvedCount,
    required this.rejectedCount,
    required this.averageResolutionHours,
    required this.slaCompliancePercent,
    required this.categoryCounts,
    required this.severityCounts,
    required this.categoryDonutSegments,
    required this.categoryBars,
    required this.trendPoints,
    required this.hotspots,
    required this.stateDistribution,
    required this.cityDistribution,
  });

  /// Empty baseline summary representing zero civic reports.
  factory AdminAnalyticsSummary.empty() {
    return AdminAnalyticsSummary(
      totalIssues: 0,
      pendingCount: 0,
      inProgressCount: 0,
      resolvedCount: 0,
      rejectedCount: 0,
      averageResolutionHours: 0,
      slaCompliancePercent: 0,
      categoryCounts: <IssueCategory, int>{
        for (final c in IssueCategory.values) c: 0,
      },
      severityCounts: <IssueSeverity, int>{
        for (final s in IssueSeverity.values) s: 0,
      },
      categoryDonutSegments: <ChartSegment>[
        for (final config in CategoryConfig.defaults)
          ChartSegment(label: config.label, value: 0, color: config.color),
      ],
      categoryBars: const <BarChartEntry>[],
      trendPoints: const <TrendChartPoint>[],
      hotspots: const <RegionalHotspotMetric>[],
      stateDistribution: const <RegionalDistributionMetric>[],
      cityDistribution: const <RegionalDistributionMetric>[],
    );
  }

  final int totalIssues;
  final int pendingCount;
  final int inProgressCount;
  final int resolvedCount;
  final int rejectedCount;
  final double averageResolutionHours;
  final double slaCompliancePercent;
  final Map<IssueCategory, int> categoryCounts;
  final Map<IssueSeverity, int> severityCounts;
  final List<ChartSegment> categoryDonutSegments;
  final List<BarChartEntry> categoryBars;
  final List<TrendChartPoint> trendPoints;
  final List<RegionalHotspotMetric> hotspots;
  final List<RegionalDistributionMetric> stateDistribution;
  final List<RegionalDistributionMetric> cityDistribution;
}

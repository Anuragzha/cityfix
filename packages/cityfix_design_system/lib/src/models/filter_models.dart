import 'package:flutter/foundation.dart';

import 'issue_models.dart';

/// Preset date window selections for Admin and Map analytics filters.
enum DateRangePreset {
  last7Days('Last 7 Days', 7),
  last30Days('Last 30 Days', 30),
  last90Days('Last 90 Days', 90),
  allTime('All Time', null),
  custom('Custom Range', null);

  const DateRangePreset(this.label, this.days);

  final String label;
  final int? days;
}

/// Immutable date range filter applied to issue lists and dashboards.
@immutable
class DateRangeFilter {
  const DateRangeFilter({required this.preset, this.startDate, this.endDate});

  const DateRangeFilter.last7Days() : this(preset: DateRangePreset.last7Days);

  const DateRangeFilter.last30Days() : this(preset: DateRangePreset.last30Days);

  const DateRangeFilter.last90Days() : this(preset: DateRangePreset.last90Days);

  const DateRangeFilter.allTime() : this(preset: DateRangePreset.allTime);

  const DateRangeFilter.custom({
    required DateTime startDate,
    required DateTime endDate,
  }) : this(
         preset: DateRangePreset.custom,
         startDate: startDate,
         endDate: endDate,
       );

  final DateRangePreset preset;
  final DateTime? startDate;
  final DateTime? endDate;

  String get label => preset.label;

  /// Evaluates whether [timestamp] falls inside this filter relative to [now].
  bool contains(DateTime timestamp, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    switch (preset) {
      case DateRangePreset.allTime:
        return true;
      case DateRangePreset.last7Days:
      case DateRangePreset.last30Days:
      case DateRangePreset.last90Days:
        final days = preset.days ?? 30;
        final cutoff = reference.subtract(Duration(days: days));
        return !timestamp.isBefore(cutoff);
      case DateRangePreset.custom:
        if (startDate != null && timestamp.isBefore(startDate!)) {
          return false;
        }
        if (endDate != null && timestamp.isAfter(endDate!)) {
          return false;
        }
        return true;
    }
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is DateRangeFilter &&
            other.preset == preset &&
            other.startDate == startDate &&
            other.endDate == endDate;
  }

  @override
  int get hashCode => Object.hash(preset, startDate, endDate);
}

/// Immutable filter and layer state shared across interactive maps and queues.
@immutable
class MapFilterState {
  MapFilterState({
    Set<IssueCategory> selectedCategories = const <IssueCategory>{},
    Set<IssueStatus> selectedStatuses = const <IssueStatus>{},
    Set<IssueSeverity> selectedSeverities = const <IssueSeverity>{},
    this.searchQuery = '',
    this.selectedStateCode,
    this.selectedPinCode,
    this.dateRange,
    this.showHeatmap = true,
    this.showMarkers = true,
    this.showClusters = true,
  }) : selectedCategories = Set<IssueCategory>.unmodifiable(selectedCategories),
       selectedStatuses = Set<IssueStatus>.unmodifiable(selectedStatuses),
       selectedSeverities = Set<IssueSeverity>.unmodifiable(selectedSeverities);

  final Set<IssueCategory> selectedCategories;
  final Set<IssueStatus> selectedStatuses;
  final Set<IssueSeverity> selectedSeverities;
  final String searchQuery;
  final String? selectedStateCode;
  final String? selectedPinCode;
  final DateRangeFilter? dateRange;
  final bool showHeatmap;
  final bool showMarkers;
  final bool showClusters;

  bool get hasActiveFilters =>
      selectedCategories.isNotEmpty ||
      selectedStatuses.isNotEmpty ||
      selectedSeverities.isNotEmpty ||
      searchQuery.trim().isNotEmpty ||
      (selectedStateCode != null && selectedStateCode!.trim().isNotEmpty) ||
      (selectedPinCode != null && selectedPinCode!.trim().isNotEmpty) ||
      (dateRange != null && dateRange!.preset != DateRangePreset.allTime);

  /// Applies active criteria to [issues], returning matching items without mutating input.
  List<CivicIssue> apply(List<CivicIssue> issues, {DateTime? now}) {
    final query = searchQuery.trim().toLowerCase();
    final stateFilter = selectedStateCode?.trim().toLowerCase();
    final pinFilter = selectedPinCode?.trim();

    return issues.where((issue) {
      if (selectedCategories.isNotEmpty &&
          !selectedCategories.contains(issue.category)) {
        return false;
      }
      if (selectedStatuses.isNotEmpty &&
          !selectedStatuses.contains(issue.status)) {
        return false;
      }
      if (selectedSeverities.isNotEmpty &&
          !selectedSeverities.contains(issue.severity)) {
        return false;
      }
      if (dateRange != null &&
          !dateRange!.contains(issue.createdAt, now: now)) {
        return false;
      }
      if (stateFilter != null && stateFilter.isNotEmpty) {
        final issueState = issue.location.state?.trim().toLowerCase() ?? '';
        if (issueState != stateFilter && !issueState.contains(stateFilter)) {
          return false;
        }
      }
      if (pinFilter != null && pinFilter.isNotEmpty) {
        final issuePin = issue.location.pinCode?.trim() ?? '';
        if (!issuePin.startsWith(pinFilter)) {
          return false;
        }
      }
      if (query.isNotEmpty) {
        final haystack = <String>[
          issue.id,
          issue.title,
          issue.description,
          issue.category.label,
          issue.location.formattedSummary,
        ].join(' ').toLowerCase();
        if (!haystack.contains(query)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  MapFilterState copyWith({
    Set<IssueCategory>? selectedCategories,
    Set<IssueStatus>? selectedStatuses,
    Set<IssueSeverity>? selectedSeverities,
    String? searchQuery,
    String? selectedStateCode,
    bool clearSelectedStateCode = false,
    String? selectedPinCode,
    bool clearSelectedPinCode = false,
    DateRangeFilter? dateRange,
    bool clearDateRange = false,
    bool? showHeatmap,
    bool? showMarkers,
    bool? showClusters,
  }) {
    return MapFilterState(
      selectedCategories: selectedCategories ?? this.selectedCategories,
      selectedStatuses: selectedStatuses ?? this.selectedStatuses,
      selectedSeverities: selectedSeverities ?? this.selectedSeverities,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedStateCode: clearSelectedStateCode
          ? null
          : (selectedStateCode ?? this.selectedStateCode),
      selectedPinCode: clearSelectedPinCode
          ? null
          : (selectedPinCode ?? this.selectedPinCode),
      dateRange: clearDateRange ? null : (dateRange ?? this.dateRange),
      showHeatmap: showHeatmap ?? this.showHeatmap,
      showMarkers: showMarkers ?? this.showMarkers,
      showClusters: showClusters ?? this.showClusters,
    );
  }

  MapFilterState clear() {
    return MapFilterState(
      showHeatmap: showHeatmap,
      showMarkers: showMarkers,
      showClusters: showClusters,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is MapFilterState &&
            setEquals(other.selectedCategories, selectedCategories) &&
            setEquals(other.selectedStatuses, selectedStatuses) &&
            setEquals(other.selectedSeverities, selectedSeverities) &&
            other.searchQuery == searchQuery &&
            other.selectedStateCode == selectedStateCode &&
            other.selectedPinCode == selectedPinCode &&
            other.dateRange == dateRange &&
            other.showHeatmap == showHeatmap &&
            other.showMarkers == showMarkers &&
            other.showClusters == showClusters;
  }

  @override
  int get hashCode => Object.hash(
    Object.hashAll(selectedCategories),
    Object.hashAll(selectedStatuses),
    Object.hashAll(selectedSeverities),
    searchQuery,
    selectedStateCode,
    selectedPinCode,
    dateRange,
    showHeatmap,
    showMarkers,
    showClusters,
  );
}

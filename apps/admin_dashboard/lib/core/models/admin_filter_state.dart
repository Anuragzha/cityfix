import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/foundation.dart';

/// Application-wide operational filter state shared across the Admin Dashboard,
/// India Map, Priority Intelligence, Heatmap Studio, Issues, and Reports.
@immutable
class AdminFilterState {
  AdminFilterState({
    Set<IssueCategory> selectedCategories = const <IssueCategory>{},
    Set<IssueStatus> selectedStatuses = const <IssueStatus>{},
    Set<IssueSeverity> selectedSeverities = const <IssueSeverity>{},
    this.searchQuery = '',
    this.selectedStateCode,
    this.selectedCityName,
    List<String> selectedPinCodes = const <String>[],
    this.dateRange = const DateRangeFilter.allTime(),
    this.showHeatmap = true,
    this.showMarkers = true,
    this.showClusters = true,
  }) : selectedCategories = Set<IssueCategory>.unmodifiable(selectedCategories),
       selectedStatuses = Set<IssueStatus>.unmodifiable(selectedStatuses),
       selectedSeverities = Set<IssueSeverity>.unmodifiable(selectedSeverities),
       selectedPinCodes = List<String>.unmodifiable(selectedPinCodes);

  final Set<IssueCategory> selectedCategories;
  final Set<IssueStatus> selectedStatuses;
  final Set<IssueSeverity> selectedSeverities;
  final String searchQuery;
  final String? selectedStateCode;
  final String? selectedCityName;
  final List<String> selectedPinCodes;
  final DateRangeFilter dateRange;
  final bool showHeatmap;
  final bool showMarkers;
  final bool showClusters;

  static const OfflineIndiaPinLookupService _pinLookup =
      OfflineIndiaPinLookupService();

  bool get hasActiveFilters =>
      selectedCategories.isNotEmpty ||
      selectedStatuses.isNotEmpty ||
      selectedSeverities.isNotEmpty ||
      searchQuery.trim().isNotEmpty ||
      (selectedStateCode != null && selectedStateCode!.trim().isNotEmpty) ||
      (selectedCityName != null && selectedCityName!.trim().isNotEmpty) ||
      selectedPinCodes.isNotEmpty ||
      dateRange.preset != DateRangePreset.allTime;

  int get activeFilterCount {
    var count = 0;
    if (selectedCategories.isNotEmpty) count++;
    if (selectedStatuses.isNotEmpty) count++;
    if (selectedSeverities.isNotEmpty) count++;
    if (searchQuery.trim().isNotEmpty) count++;
    if (selectedStateCode != null && selectedStateCode!.trim().isNotEmpty) {
      count++;
    }
    if (selectedCityName != null && selectedCityName!.trim().isNotEmpty) {
      count++;
    }
    if (selectedPinCodes.isNotEmpty) count++;
    if (dateRange.preset != DateRangePreset.allTime) count++;
    return count;
  }

  /// Human-readable active jurisdiction label for headers and status chips.
  String get scopeLabel {
    final parts = <String>[];
    if (selectedCityName != null && selectedCityName!.trim().isNotEmpty) {
      parts.add(selectedCityName!.trim());
    }
    if (selectedStateCode != null && selectedStateCode!.trim().isNotEmpty) {
      final state = OfflineIndiaPinLookupService.stateByCode(
        selectedStateCode!,
      );
      parts.add(state?.name ?? selectedStateCode!);
    }
    if (selectedPinCodes.isNotEmpty) {
      parts.add('PIN ${selectedPinCodes.join(', ')}');
    }
    if (parts.isEmpty) {
      return 'All India';
    }
    return parts.join(' • ');
  }

  MapFilterState toMapFilterState() {
    return MapFilterState(
      selectedCategories: selectedCategories,
      selectedStatuses: selectedStatuses,
      selectedSeverities: selectedSeverities,
      searchQuery: searchQuery,
      selectedStateCode: selectedStateCode,
      selectedPinCode: selectedPinCodes.isNotEmpty
          ? selectedPinCodes.first
          : null,
      dateRange: dateRange,
      showHeatmap: showHeatmap,
      showMarkers: showMarkers,
      showClusters: showClusters,
    );
  }

  /// Applies active region, PIN, date, search, category, status, and severity
  /// filters without mutating [issues].
  List<CivicIssue> apply(List<CivicIssue> issues, {DateTime? now}) {
    final query = searchQuery.trim().toLowerCase();
    final stateCode = selectedStateCode?.trim().toUpperCase();
    final resolvedState = stateCode != null && stateCode.isNotEmpty
        ? OfflineIndiaPinLookupService.stateByCode(stateCode)
        : null;
    final stateNameLower = resolvedState?.name.toLowerCase();
    final cityFilter = selectedCityName?.trim().toLowerCase();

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
      if (!dateRange.contains(issue.createdAt, now: now)) {
        return false;
      }

      if (stateCode != null && stateCode.isNotEmpty) {
        final rawState = issue.location.state?.trim().toLowerCase() ?? '';
        final pinStateCode = issue.location.pinCode != null
            ? _pinLookup.resolvePinSync(issue.location.pinCode!)?.state.code
            : null;
        final matchesCode = rawState == stateCode.toLowerCase();
        final matchesName =
            stateNameLower != null &&
            (rawState == stateNameLower || rawState.contains(stateNameLower));
        final matchesPinState = pinStateCode == stateCode;
        if (!matchesCode && !matchesName && !matchesPinState) {
          return false;
        }
      }

      if (cityFilter != null && cityFilter.isNotEmpty) {
        final rawCity = issue.location.city?.trim().toLowerCase() ?? '';
        final rawAddress =
            issue.location.addressLabel?.trim().toLowerCase() ?? '';
        if (rawCity != cityFilter &&
            !rawCity.contains(cityFilter) &&
            !rawAddress.contains(cityFilter)) {
          return false;
        }
      }

      if (selectedPinCodes.isNotEmpty) {
        final issuePin = issue.location.pinCode?.trim() ?? '';
        final matchesAnyPin = selectedPinCodes.any(
          (tag) => tag.isNotEmpty && issuePin.startsWith(tag.trim()),
        );
        if (!matchesAnyPin) {
          return false;
        }
      }

      if (query.isNotEmpty) {
        final haystack = <String>[
          issue.id,
          issue.title,
          issue.description,
          issue.category.label,
          issue.status.label,
          issue.severity.label,
          issue.location.formattedSummary,
          if (issue.reporterName != null) issue.reporterName!,
          if (issue.assignedDepartmentId != null) issue.assignedDepartmentId!,
          if (issue.assignedStaffId != null) issue.assignedStaffId!,
        ].join(' ').toLowerCase();
        if (!haystack.contains(query)) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  AdminFilterState copyWith({
    Set<IssueCategory>? selectedCategories,
    Set<IssueStatus>? selectedStatuses,
    Set<IssueSeverity>? selectedSeverities,
    String? searchQuery,
    String? selectedStateCode,
    bool clearSelectedStateCode = false,
    String? selectedCityName,
    bool clearSelectedCityName = false,
    List<String>? selectedPinCodes,
    DateRangeFilter? dateRange,
    bool? showHeatmap,
    bool? showMarkers,
    bool? showClusters,
  }) {
    return AdminFilterState(
      selectedCategories: selectedCategories ?? this.selectedCategories,
      selectedStatuses: selectedStatuses ?? this.selectedStatuses,
      selectedSeverities: selectedSeverities ?? this.selectedSeverities,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedStateCode: clearSelectedStateCode
          ? null
          : (selectedStateCode ?? this.selectedStateCode),
      selectedCityName: clearSelectedCityName
          ? null
          : (selectedCityName ?? this.selectedCityName),
      selectedPinCodes: selectedPinCodes ?? this.selectedPinCodes,
      dateRange: dateRange ?? this.dateRange,
      showHeatmap: showHeatmap ?? this.showHeatmap,
      showMarkers: showMarkers ?? this.showMarkers,
      showClusters: showClusters ?? this.showClusters,
    );
  }

  AdminFilterState clearAll() {
    return AdminFilterState(
      showHeatmap: showHeatmap,
      showMarkers: showMarkers,
      showClusters: showClusters,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AdminFilterState &&
            setEquals(other.selectedCategories, selectedCategories) &&
            setEquals(other.selectedStatuses, selectedStatuses) &&
            setEquals(other.selectedSeverities, selectedSeverities) &&
            other.searchQuery == searchQuery &&
            other.selectedStateCode == selectedStateCode &&
            other.selectedCityName == selectedCityName &&
            listEquals(other.selectedPinCodes, selectedPinCodes) &&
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
    selectedCityName,
    Object.hashAll(selectedPinCodes),
    dateRange,
    showHeatmap,
    showMarkers,
    showClusters,
  );
}

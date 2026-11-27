import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/foundation.dart';

/// Heatmap weighting modes exposed in Heatmap Studio and Settings.
enum HeatmapWeightMode {
  severity('Severity Weighted'),
  frequency('Issue Density'),
  slaRisk('Open & SLA Risk'),
  upvotes('Community Upvotes');

  const HeatmapWeightMode(this.label);
  final String label;
}

/// Persisted-in-session Admin Command Center UI preferences.
@immutable
class AdminSettingsState {
  const AdminSettingsState({
    this.collapseSidebarByDefault = false,
    this.autoFocusMapOnFilter = true,
    this.showCityLabels = true,
    this.showStateBoundaries = true,
    this.defaultMapStyle = MapSurfaceStyle.darkVector,
    this.defaultStateCode,
    this.defaultHeatmapRadius = 46.0,
    this.defaultHeatmapIntensity = 0.85,
    this.defaultHeatmapWeightMode = HeatmapWeightMode.severity,
    this.defaultTriageSlaHours = 24,
    this.escalationThresholdHours = 48,
  });

  final bool collapseSidebarByDefault;
  final bool autoFocusMapOnFilter;
  final bool showCityLabels;
  final bool showStateBoundaries;
  final MapSurfaceStyle defaultMapStyle;
  final String? defaultStateCode;
  final double defaultHeatmapRadius;
  final double defaultHeatmapIntensity;
  final HeatmapWeightMode defaultHeatmapWeightMode;
  final int defaultTriageSlaHours;
  final int escalationThresholdHours;

  AdminSettingsState copyWith({
    bool? collapseSidebarByDefault,
    bool? autoFocusMapOnFilter,
    bool? showCityLabels,
    bool? showStateBoundaries,
    MapSurfaceStyle? defaultMapStyle,
    String? defaultStateCode,
    bool clearDefaultStateCode = false,
    double? defaultHeatmapRadius,
    double? defaultHeatmapIntensity,
    HeatmapWeightMode? defaultHeatmapWeightMode,
    int? defaultTriageSlaHours,
    int? escalationThresholdHours,
  }) {
    return AdminSettingsState(
      collapseSidebarByDefault:
          collapseSidebarByDefault ?? this.collapseSidebarByDefault,
      autoFocusMapOnFilter: autoFocusMapOnFilter ?? this.autoFocusMapOnFilter,
      showCityLabels: showCityLabels ?? this.showCityLabels,
      showStateBoundaries: showStateBoundaries ?? this.showStateBoundaries,
      defaultMapStyle: defaultMapStyle ?? this.defaultMapStyle,
      defaultStateCode: clearDefaultStateCode
          ? null
          : (defaultStateCode ?? this.defaultStateCode),
      defaultHeatmapRadius: defaultHeatmapRadius ?? this.defaultHeatmapRadius,
      defaultHeatmapIntensity:
          defaultHeatmapIntensity ?? this.defaultHeatmapIntensity,
      defaultHeatmapWeightMode:
          defaultHeatmapWeightMode ?? this.defaultHeatmapWeightMode,
      defaultTriageSlaHours:
          defaultTriageSlaHours ?? this.defaultTriageSlaHours,
      escalationThresholdHours:
          escalationThresholdHours ?? this.escalationThresholdHours,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AdminSettingsState &&
            other.collapseSidebarByDefault == collapseSidebarByDefault &&
            other.autoFocusMapOnFilter == autoFocusMapOnFilter &&
            other.showCityLabels == showCityLabels &&
            other.showStateBoundaries == showStateBoundaries &&
            other.defaultMapStyle == defaultMapStyle &&
            other.defaultStateCode == defaultStateCode &&
            other.defaultHeatmapRadius == defaultHeatmapRadius &&
            other.defaultHeatmapIntensity == defaultHeatmapIntensity &&
            other.defaultHeatmapWeightMode == defaultHeatmapWeightMode &&
            other.defaultTriageSlaHours == defaultTriageSlaHours &&
            other.escalationThresholdHours == escalationThresholdHours;
  }

  @override
  int get hashCode => Object.hash(
    collapseSidebarByDefault,
    autoFocusMapOnFilter,
    showCityLabels,
    showStateBoundaries,
    defaultMapStyle,
    defaultStateCode,
    defaultHeatmapRadius,
    defaultHeatmapIntensity,
    defaultHeatmapWeightMode,
    defaultTriageSlaHours,
    escalationThresholdHours,
  );
}

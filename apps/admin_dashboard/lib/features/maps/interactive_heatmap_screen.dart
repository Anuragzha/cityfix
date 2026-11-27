import 'dart:math' as math;

import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../core/models/admin_filter_state.dart';
import '../../core/models/admin_settings_state.dart';
import '../../core/providers/admin_providers.dart';
import '../../shared/widgets/admin_page_header.dart';

/// Screen 5: Interactive Issue Heatmap (`/heatmap`) — Dedicated Heatmap Studio
/// with radius/intensity/weighting controls, Red->Orange->Yellow->Blue/Green
/// legend, Map/Satellite toggle, and State/City/PIN drill-down.
class InteractiveHeatmapScreen extends ConsumerStatefulWidget {
  const InteractiveHeatmapScreen({super.key});

  @override
  ConsumerState<InteractiveHeatmapScreen> createState() =>
      _InteractiveHeatmapScreenState();
}

class _InteractiveHeatmapScreenState
    extends ConsumerState<InteractiveHeatmapScreen> {
  late final CityFixMapController _mapController;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(adminSettingsProvider);
    final studio = ref.read(heatmapStudioConfigProvider);
    final filter = ref.read(adminFilterProvider);
    final target = resolveCameraTargetForFilter(filter);

    _mapController = CityFixMapController(
      initialCenter: target.center,
      initialZoom: target.zoom,
      initialStyle: settings.defaultMapStyle,
      initialLayers: CityFixMapLayerConfig(
        // Base map renders India landmass/borders/markers; studio painter draws
        // radius/intensity/weight-calibrated density overlay in sync.
        showHeatmap: false,
        showMarkers: studio.showMarkers,
        showClusters: true,
        showStateBoundaries: studio.showStateBoundaries,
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
    final studio = ref.watch(heatmapStudioConfigProvider);
    final studioNotifier = ref.read(heatmapStudioConfigProvider.notifier);

    ref.listen<AdminFilterState>(adminFilterProvider, (prev, next) {
      if (!ref.read(adminSettingsProvider).autoFocusMapOnFilter) return;
      final target = resolveCameraTargetForFilter(
        next,
        filteredIssues: ref.read(filteredIssuesProvider),
      );
      _mapController.focusOn(target.center, zoom: target.zoom);
    });

    const states = OfflineIndiaPinLookupService.allStates;
    final cities = filter.selectedStateCode != null
        ? OfflineIndiaPinLookupService.citiesForState(filter.selectedStateCode!)
        : OfflineIndiaPinLookupService.majorCities;

    return SingleChildScrollView(
      padding: CityFixSpacing.pagePaddingDesktop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AdminPageHeader(
            title: 'Interactive Issue Heatmap',
            subtitle:
                'Calibrate density radius, intensity, and weighting across Indian regions',
            scopeLabel: filter.scopeLabel,
            actions: <Widget>[
              CityFixButton(
                label: 'Reset Controls',
                size: CityFixButtonSize.small,
                variant: CityFixButtonVariant.outlined,
                onPressed: studioNotifier.resetToDefaults,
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
          const SizedBox(height: CityFixSpacing.lg),

          LayoutBuilder(
            builder: (context, constraints) {
              final isSplit = constraints.maxWidth >= 1040;

              final controlsPanel = CityFixCard(
                padding: const EdgeInsets.all(CityFixSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const CityFixSectionHeader(
                      title: 'Heatmap Studio Controls',
                      subtitle: 'Adjust density kernel & weighting',
                      leadingIcon: Icons.tune_rounded,
                    ),
                    const SizedBox(height: CityFixSpacing.md),

                    // Radius slider
                    Row(
                      children: <Widget>[
                        const Expanded(
                          child: Text(
                            'Kernel Radius',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: CityFixTypography.labelMedium,
                          ),
                        ),
                        const SizedBox(width: CityFixSpacing.xs),
                        Text(
                          '${studio.radius.round()} px',
                          style: CityFixTypography.numericLabel.copyWith(
                            color: CityFixColors.primaryAccent,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: studio.radius,
                      min: 24,
                      max: 96,
                      divisions: 12,
                      activeColor: CityFixColors.primaryAccent,
                      onChanged: studioNotifier.setRadius,
                    ),

                    // Intensity slider
                    Row(
                      children: <Widget>[
                        const Expanded(
                          child: Text(
                            'Heat Intensity',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: CityFixTypography.labelMedium,
                          ),
                        ),
                        const SizedBox(width: CityFixSpacing.xs),
                        Text(
                          '${(studio.intensity * 100).round()}%',
                          style: CityFixTypography.numericLabel.copyWith(
                            color: CityFixColors.primaryAccent,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: studio.intensity,
                      min: 0.3,
                      max: 1.5,
                      divisions: 12,
                      activeColor: CityFixColors.primaryAccent,
                      onChanged: studioNotifier.setIntensity,
                    ),
                    const SizedBox(height: CityFixSpacing.sm),

                    // Weighting mode
                    const Text(
                      'Weighting Model',
                      style: CityFixTypography.labelMedium,
                    ),
                    const SizedBox(height: CityFixSpacing.xs),
                    Wrap(
                      spacing: CityFixSpacing.xs,
                      runSpacing: CityFixSpacing.xs,
                      children: HeatmapWeightMode.values.map((mode) {
                        return CityFixFilterChip(
                          label: mode.label,
                          isSelected: studio.weightMode == mode,
                          onTap: () => studioNotifier.setWeightMode(mode),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: CityFixSpacing.md),
                    const Divider(height: 1),
                    const SizedBox(height: CityFixSpacing.sm),

                    // Layer switches
                    Row(
                      children: <Widget>[
                        const Expanded(
                          child: Text(
                            'Show Issue Markers',
                            style: CityFixTypography.bodyMedium,
                          ),
                        ),
                        Switch(
                          value: studio.showMarkers,
                          activeThumbColor: CityFixColors.primaryAccent,
                          onChanged: (value) {
                            studioNotifier.setShowMarkers(value);
                            _mapController.updateLayers(
                              _mapController.layers.copyWith(
                                showMarkers: value,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: CityFixSpacing.xxs),
                    Row(
                      children: <Widget>[
                        const Expanded(
                          child: Text(
                            'Show State Boundaries',
                            style: CityFixTypography.bodyMedium,
                          ),
                        ),
                        Switch(
                          value: studio.showStateBoundaries,
                          activeThumbColor: CityFixColors.primaryAccent,
                          onChanged: (value) {
                            studioNotifier.setShowStateBoundaries(value);
                            _mapController.updateLayers(
                              _mapController.layers.copyWith(
                                showStateBoundaries: value,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: CityFixSpacing.xs),
                    const Divider(height: 1),
                    const SizedBox(height: CityFixSpacing.md),

                    // Drill-down controls
                    const Text(
                      'State / City Drill-Down',
                      style: CityFixTypography.labelMedium,
                    ),
                    const SizedBox(height: CityFixSpacing.xs),
                    DropdownButtonFormField<String?>(
                      key: ValueKey<String?>(filter.selectedStateCode),
                      initialValue: filter.selectedStateCode,
                      isExpanded: true,
                      dropdownColor: CityFixColors.cardBg,
                      items: <DropdownMenuItem<String?>>[
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('All States & UTs'),
                        ),
                        ...states.map(
                          (s) => DropdownMenuItem<String?>(
                            value: s.code,
                            child: Text(
                              '${s.name} (${s.code})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: ref
                          .read(adminFilterProvider.notifier)
                          .setStateFilter,
                    ),
                    const SizedBox(height: CityFixSpacing.xs),
                    DropdownButtonFormField<String?>(
                      key: ValueKey<String?>(
                        'hm_${filter.selectedStateCode}_${filter.selectedCityName}',
                      ),
                      initialValue:
                          cities.any((c) => c.name == filter.selectedCityName)
                          ? filter.selectedCityName
                          : null,
                      isExpanded: true,
                      dropdownColor: CityFixColors.cardBg,
                      items: <DropdownMenuItem<String?>>[
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('All Cities'),
                        ),
                        ...cities.map(
                          (c) => DropdownMenuItem<String?>(
                            value: c.name,
                            child: Text('${c.name} (${c.stateCode})'),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        if (value == null) {
                          ref
                              .read(adminFilterProvider.notifier)
                              .setCityFilter(null);
                          return;
                        }
                        final match = cities.firstWhere((c) => c.name == value);
                        ref
                            .read(adminFilterProvider.notifier)
                            .setCityFilter(match);
                      },
                    ),
                    const SizedBox(height: CityFixSpacing.sm),
                    CityFixButton(
                      label: 'PIN Code Drill-Down',
                      isExpanded: true,
                      size: CityFixButtonSize.small,
                      variant: CityFixButtonVariant.outlined,
                      icon: CityFixIcons.pinCode,
                      onPressed: () => context.go('/filters/pincode'),
                    ),
                  ],
                ),
              );

              final heatmapCanvas = CityFixCard(
                padding: const EdgeInsets.all(CityFixSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    CityFixSectionHeader(
                      title: 'Geospatial Density Viewport',
                      subtitle: issues.isEmpty
                          ? 'Clean India baseline — zero heatmap hotspots recorded'
                          : '${issues.length} issue(s) weighted by ${studio.weightMode.label}',
                    ),
                    const SizedBox(height: CityFixSpacing.sm),
                    SizedBox(
                      height: isSplit ? 500 : 390,
                      child: Stack(
                        children: <Widget>[
                          CityFixMapView(
                            issues: issues,
                            controller: _mapController,
                            emptyMessage:
                                'No heatmap density data in selected scope',
                            onIssueTap: (issue) =>
                                context.go('/issues/${issue.id}'),
                          ),
                          if (issues.isNotEmpty)
                            Positioned.fill(
                              child: IgnorePointer(
                                child: ClipRRect(
                                  borderRadius: CityFixRadii.mapPanelRadius,
                                  child: AnimatedBuilder(
                                    animation: _mapController,
                                    builder: (context, child) {
                                      return CustomPaint(
                                        painter: _StudioHeatmapOverlayPainter(
                                          issues: issues,
                                          center: _mapController.center,
                                          zoom: _mapController.zoom,
                                          radius: studio.radius,
                                          intensity: studio.intensity,
                                          weightMode: studio.weightMode,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: CityFixSpacing.md),
                    const _HeatmapSpectrumLegend(),
                  ],
                ),
              );

              if (isSplit) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SizedBox(width: 330, child: controlsPanel),
                    const SizedBox(width: CityFixSpacing.md),
                    Expanded(child: heatmapCanvas),
                  ],
                );
              }

              return Column(
                children: <Widget>[
                  controlsPanel,
                  const SizedBox(height: CityFixSpacing.md),
                  heatmapCanvas,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HeatmapSpectrumLegend extends StatelessWidget {
  const _HeatmapSpectrumLegend();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(CityFixSpacing.sm),
      decoration: BoxDecoration(
        color: CityFixColors.secondaryBg,
        borderRadius: CityFixRadii.inputRadius,
        border: Border.all(color: CityFixColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'Heat Intensity Spectrum',
            style: CityFixTypography.labelMedium,
          ),
          const SizedBox(height: CityFixSpacing.xs),
          Container(
            height: 10,
            decoration: const BoxDecoration(
              borderRadius: CityFixRadii.badgeRadius,
              gradient: LinearGradient(
                colors: <Color>[
                  CityFixColors.secondaryAccent,
                  CityFixColors.success,
                  CityFixColors.warning,
                  CityFixColors.orangeHeat,
                  CityFixColors.critical,
                ],
              ),
            ),
          ),
          const SizedBox(height: CityFixSpacing.xxs),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text('Low / Resolved', style: CityFixTypography.labelSmall),
              Text('Moderate', style: CityFixTypography.labelSmall),
              Text('Elevated', style: CityFixTypography.labelSmall),
              Text('Critical Density', style: CityFixTypography.labelSmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _StudioHeatmapOverlayPainter extends CustomPainter {
  const _StudioHeatmapOverlayPainter({
    required this.issues,
    required this.center,
    required this.zoom,
    required this.radius,
    required this.intensity,
    required this.weightMode,
  });

  final List<CivicIssue> issues;
  final LatLng center;
  final double zoom;
  final double radius;
  final double intensity;
  final HeatmapWeightMode weightMode;

  @override
  void paint(Canvas canvas, Size size) {
    if (issues.isEmpty) return;

    final scaledRadius = (radius + math.min(24.0, zoom * 1.8)).clamp(
      20.0,
      120.0,
    );

    for (final issue in issues) {
      final pos = IndiaMapProjection.latLngToScreen(
        issue.location.coordinates,
        center: center,
        zoom: zoom,
        viewport: size,
      );
      if (pos.dx < -scaledRadius ||
          pos.dy < -scaledRadius ||
          pos.dx > size.width + scaledRadius ||
          pos.dy > size.height + scaledRadius) {
        continue;
      }

      final baseWeight = switch (weightMode) {
        HeatmapWeightMode.severity => switch (issue.severity) {
          IssueSeverity.critical => 1.0,
          IssueSeverity.high => 0.85,
          IssueSeverity.medium => 0.65,
          IssueSeverity.low => 0.45,
        },
        HeatmapWeightMode.frequency => 0.72,
        HeatmapWeightMode.slaRisk => issue.status.isCompleted ? 0.25 : 0.95,
        HeatmapWeightMode.upvotes =>
          (0.45 + math.min(0.55, issue.upvoteCount / 100.0)),
      };

      final alphaScale = (baseWeight * intensity).clamp(0.15, 1.0);

      final colors = issue.status.isCompleted
          ? <Color>[
              CityFixColors.success.withValues(alpha: 0.42 * alphaScale),
              CityFixColors.secondaryAccent.withValues(
                alpha: 0.22 * alphaScale,
              ),
              Colors.transparent,
            ]
          : <Color>[
              CityFixColors.critical.withValues(alpha: 0.52 * alphaScale),
              CityFixColors.orangeHeat.withValues(alpha: 0.36 * alphaScale),
              CityFixColors.warning.withValues(alpha: 0.22 * alphaScale),
              CityFixColors.success.withValues(alpha: 0.10 * alphaScale),
              Colors.transparent,
            ];

      final stops = issue.status.isCompleted
          ? const <double>[0.0, 0.55, 1.0]
          : const <double>[0.0, 0.28, 0.55, 0.80, 1.0];

      final paint = Paint()
        ..shader = RadialGradient(
          colors: colors,
          stops: stops,
        ).createShader(Rect.fromCircle(center: pos, radius: scaledRadius));

      canvas.drawCircle(pos, scaledRadius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _StudioHeatmapOverlayPainter oldDelegate) =>
      oldDelegate.issues != issues ||
      oldDelegate.center != center ||
      oldDelegate.zoom != zoom ||
      oldDelegate.radius != radius ||
      oldDelegate.intensity != intensity ||
      oldDelegate.weightMode != weightMode;
}

import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '../icons/cityfix_icons.dart';
import '../models/india_location.dart';
import '../models/issue_models.dart';
import '../tokens/cityfix_colors.dart';
import '../tokens/cityfix_spacing.dart';
import '../typography/cityfix_typography.dart';
import 'cityfix_map_controller.dart';
import 'india_geo_data.dart';

/// Screen-space placement result for a single non-overlapping city label.
@immutable
class PlacedCityLabel {
  const PlacedCityLabel({
    required this.city,
    required this.dotOffset,
    required this.labelOffset,
    required this.bounds,
  });

  final IndiaCity city;
  final Offset dotOffset;
  final Offset labelOffset;
  final Rect bounds;
}

/// Priority-ordered, collision-free screen-space placer for Indian city labels.
abstract final class CityFixMapLabelLayout {
  static const Set<String> _overviewHubs = <String>{
    'New Delhi',
    'Mumbai',
    'Bengaluru',
    'Hyderabad',
    'Chennai',
    'Kolkata',
    'Bhopal',
    'Jaipur',
    'Ahmedabad',
    'Guwahati',
    'Srinagar',
  };

  static const Set<String> _primaryRegionalHubs = <String>{
    ..._overviewHubs,
    'Pune',
    'Lucknow',
    'Chandigarh',
    'Patna',
    'Bhubaneswar',
    'Thiruvananthapuram',
    'Ranchi',
    'Raipur',
    'Dehradun',
    'Shimla',
    'Panaji',
    'Leh',
    'Gangtok',
    'Itanagar',
    'Shillong',
    'Imphal',
    'Aizawl',
    'Kohima',
    'Agartala',
    'Puducherry',
    'Kavaratti',
    'Sri Vijaya Puram',
  };

  static final TextStyle labelTextStyle = CityFixTypography.labelSmall.copyWith(
    fontSize: 9.5,
    color: CityFixColors.textMuted.withValues(alpha: 0.90),
  );

  static int _priorityFor(IndiaCity city) {
    if (_overviewHubs.contains(city.name)) return 0;
    if (_primaryRegionalHubs.contains(city.name)) return 1;
    if (city.isCapital) return 2;
    return 3;
  }

  /// Computes non-overlapping screen-space labels for [viewport], prioritizing
  /// major national/regional hubs and capitals before secondary cities.
  static List<PlacedCityLabel> computeVisibleLabels({
    required LatLng center,
    required double zoom,
    required Size viewport,
    List<IndiaCity> cities = OfflineIndiaPinLookupService.majorCities,
  }) {
    if (viewport.width < 80 || viewport.height < 80) {
      return const <PlacedCityLabel>[];
    }

    final candidates = List<IndiaCity>.from(cities)
      ..sort((a, b) => _priorityFor(a).compareTo(_priorityFor(b)));

    final placed = <PlacedCityLabel>[];
    final collisionRects = <Rect>[];

    for (final city in candidates) {
      if (zoom < 2.6 && !_overviewHubs.contains(city.name)) {
        continue;
      }

      final dot = IndiaMapProjection.latLngToScreen(
        city.coordinates,
        center: center,
        zoom: zoom,
        viewport: viewport,
      );

      if (dot.dx < 6 ||
          dot.dy < 6 ||
          dot.dx > viewport.width - 6 ||
          dot.dy > viewport.height - 6) {
        continue;
      }

      final tp = TextPainter(
        text: TextSpan(text: city.name, style: labelTextStyle),
        textDirection: TextDirection.ltr,
      )..layout();

      final labelOffset = Offset(dot.dx + 5, dot.dy - tp.height / 2);
      final visualBounds = Rect.fromLTWH(
        dot.dx - 2,
        labelOffset.dy,
        7 + tp.width,
        tp.height,
      );

      if (visualBounds.left < 4 ||
          visualBounds.top < 4 ||
          visualBounds.right > viewport.width - 4 ||
          visualBounds.bottom > viewport.height - 4) {
        continue;
      }

      final collisionRect = Rect.fromLTRB(
        visualBounds.left - 3,
        visualBounds.top - 2,
        visualBounds.right + 5,
        visualBounds.bottom + 2,
      );

      final overlaps = collisionRects.any((r) => r.overlaps(collisionRect));
      if (overlaps) continue;

      collisionRects.add(collisionRect);
      placed.add(
        PlacedCityLabel(
          city: city,
          dotOffset: dot,
          labelOffset: labelOffset,
          bounds: visualBounds,
        ),
      );
    }

    return placed;
  }
}

/// Interactive India geographical map supporting dark vector and satellite
/// terrain surfaces, heatmap density overlays, priority markers, and clustering.
class CityFixMapView extends StatefulWidget {
  const CityFixMapView({
    required this.issues,
    super.key,
    this.controller,
    this.compactPreview = false,
    this.height,
    this.borderRadius = CityFixRadii.mapPanelRadius,
    this.emptyMessage = 'No civic issues reported in this view',
    this.onIssueTap,
    this.onMapTap,
    this.onExpandTap,
    this.showSurfaceToggle = true,
    this.showZoomControls = true,
  });

  final List<CivicIssue> issues;
  final CityFixMapController? controller;
  final bool compactPreview;
  final double? height;
  final BorderRadius borderRadius;
  final String emptyMessage;
  final ValueChanged<CivicIssue>? onIssueTap;
  final ValueChanged<LatLng>? onMapTap;
  final VoidCallback? onExpandTap;
  final bool showSurfaceToggle;
  final bool showZoomControls;

  @override
  State<CityFixMapView> createState() => _CityFixMapViewState();
}

class _CityFixMapViewState extends State<CityFixMapView> {
  late CityFixMapController _controller;
  late bool _ownsController;
  Offset? _lastFocalPoint;
  double _startZoom = 1.0;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? CityFixMapController();
    _controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant CityFixMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _controller.removeListener(_onControllerChanged);
      if (_ownsController) {
        _controller.dispose();
      }
      _ownsController = widget.controller == null;
      _controller = widget.controller ?? CityFixMapController();
      _controller.addListener(_onControllerChanged);
    }
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  List<_MapRenderCluster> _computeClusters(Size viewport) {
    if (widget.issues.isEmpty || !_controller.layers.showMarkers) {
      return const <_MapRenderCluster>[];
    }

    final useClustering =
        _controller.layers.showClusters && _controller.zoom < 14.0;
    const clusterRadiusPx = 36.0;
    final clusters = <_MapRenderCluster>[];

    for (final issue in widget.issues) {
      final pos = IndiaMapProjection.latLngToScreen(
        issue.location.coordinates,
        center: _controller.center,
        zoom: _controller.zoom,
        viewport: viewport,
      );

      // Skip far off-screen points cleanly
      if (pos.dx < -60 ||
          pos.dy < -60 ||
          pos.dx > viewport.width + 60 ||
          pos.dy > viewport.height + 60) {
        continue;
      }

      if (!useClustering) {
        clusters.add(
          _MapRenderCluster(screenPos: pos, issues: <CivicIssue>[issue]),
        );
        continue;
      }

      _MapRenderCluster? target;
      for (final existing in clusters) {
        if ((existing.screenPos - pos).distance <= clusterRadiusPx) {
          target = existing;
          break;
        }
      }
      if (target != null) {
        target.issues.add(issue);
      } else {
        clusters.add(
          _MapRenderCluster(screenPos: pos, issues: <CivicIssue>[issue]),
        );
      }
    }

    return clusters;
  }

  void _handleTap(Offset localPosition, Size viewport) {
    final clusters = _computeClusters(viewport);
    for (final cluster in clusters.reversed) {
      final hitRadius = cluster.isCluster ? 22.0 : 20.0;
      if ((cluster.screenPos - localPosition).distance <= hitRadius) {
        if (cluster.isCluster) {
          var latSum = 0.0;
          var lngSum = 0.0;
          for (final item in cluster.issues) {
            latSum += item.location.coordinates.latitude;
            lngSum += item.location.coordinates.longitude;
          }
          final targetCenter = LatLng(
            latSum / cluster.issues.length,
            lngSum / cluster.issues.length,
          );
          _controller.focusOn(targetCenter, zoom: _controller.zoom + 2.4);
          return;
        }
        final tappedIssue = cluster.issues.first;
        _controller.selectIssue(tappedIssue.id);
        widget.onIssueTap?.call(tappedIssue);
        return;
      }
    }

    if (widget.compactPreview && widget.onExpandTap != null) {
      widget.onExpandTap!.call();
      return;
    }

    final geoPoint = IndiaMapProjection.screenToLatLng(
      localPosition,
      center: _controller.center,
      zoom: _controller.zoom,
      viewport: viewport,
    );
    _controller.selectIssue(null);
    widget.onMapTap?.call(geoPoint);
  }

  @override
  Widget build(BuildContext context) {
    final content = LayoutBuilder(
      builder: (context, constraints) {
        final viewport = Size(
          constraints.maxWidth.isFinite ? constraints.maxWidth : 320,
          constraints.maxHeight.isFinite
              ? constraints.maxHeight
              : (widget.compactPreview ? 190 : 340),
        );
        final clusters = _computeClusters(viewport);

        return ClipRRect(
          borderRadius: widget.borderRadius,
          child: Container(
            width: viewport.width,
            height: viewport.height,
            decoration: BoxDecoration(
              color: _controller.surfaceStyle == MapSurfaceStyle.darkVector
                  ? CityFixColors.mapOceanDark
                  : CityFixColors.mapSatelliteOcean,
              borderRadius: widget.borderRadius,
              border: Border.all(color: CityFixColors.border),
            ),
            child: Stack(
              children: <Widget>[
                Listener(
                  onPointerSignal: (event) {
                    if (event is PointerScrollEvent && !widget.compactPreview) {
                      if (event.scrollDelta.dy < 0) {
                        _controller.zoomIn(0.8);
                      } else if (event.scrollDelta.dy > 0) {
                        _controller.zoomOut(0.8);
                      }
                    }
                  },
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (details) =>
                        _handleTap(details.localPosition, viewport),
                    onScaleStart: (details) {
                      _lastFocalPoint = details.localFocalPoint;
                      _startZoom = _controller.zoom;
                    },
                    onScaleUpdate: (details) {
                      final last = _lastFocalPoint;
                      if (last != null) {
                        final delta = details.localFocalPoint - last;
                        _controller.panByScreenDelta(delta, viewport);
                      }
                      _lastFocalPoint = details.localFocalPoint;

                      if ((details.scale - 1.0).abs() > 0.02) {
                        final nextZoom =
                            _startZoom +
                            (math.log(details.scale) / math.ln2) * 1.4;
                        _controller.setZoom(nextZoom);
                      }
                    },
                    onScaleEnd: (_) => _lastFocalPoint = null,
                    child: CustomPaint(
                      size: viewport,
                      painter: _IndiaMapPainter(
                        center: _controller.center,
                        zoom: _controller.zoom,
                        surfaceStyle: _controller.surfaceStyle,
                        layers: _controller.layers,
                        issues: widget.issues,
                        clusters: clusters,
                        selectedIssueId: _controller.selectedIssueId,
                        userLocation: _controller.userLocation,
                      ),
                    ),
                  ),
                ),

                // Top-left Map/Satellite segmented toggle or Live badge
                if (widget.compactPreview)
                  Positioned(
                    top: CityFixSpacing.xs,
                    left: CityFixSpacing.xs,
                    child: _MapHudChip(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: CityFixColors.success,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Live Map',
                            style: CityFixTypography.labelSmall.copyWith(
                              color: CityFixColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (widget.showSurfaceToggle)
                  Positioned(
                    top: CityFixSpacing.sm,
                    left: CityFixSpacing.sm,
                    child: _SurfaceToggleBar(
                      style: _controller.surfaceStyle,
                      onChanged: _controller.setSurfaceStyle,
                    ),
                  ),

                // Bottom-right zoom + recenter HUD
                if (widget.showZoomControls)
                  Positioned(
                    right: widget.compactPreview
                        ? CityFixSpacing.xs
                        : CityFixSpacing.sm,
                    bottom: widget.compactPreview
                        ? CityFixSpacing.xs
                        : CityFixSpacing.sm,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (!widget.compactPreview) ...<Widget>[
                          _MapHudButton(
                            icon: Icons.add_rounded,
                            tooltip: 'Zoom in',
                            onTap: () => _controller.zoomIn(),
                          ),
                          const SizedBox(height: 6),
                          _MapHudButton(
                            icon: Icons.remove_rounded,
                            tooltip: 'Zoom out',
                            onTap: () => _controller.zoomOut(),
                          ),
                          const SizedBox(height: 6),
                        ],
                        _MapHudButton(
                          icon: CityFixIcons.myLocation,
                          tooltip: 'Recenter map',
                          onTap: _controller.recenter,
                        ),
                      ],
                    ),
                  ),

                // Clean, non-blocking empty overlay when zero issues exist
                if (widget.issues.isEmpty)
                  Positioned(
                    left: CityFixSpacing.sm,
                    right: widget.showZoomControls ? 54 : CityFixSpacing.sm,
                    bottom: widget.compactPreview
                        ? CityFixSpacing.xs
                        : CityFixSpacing.sm,
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: _MapHudChip(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(
                              CityFixIcons.location,
                              size: 14,
                              color: CityFixColors.primaryAccent,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                widget.emptyMessage,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: CityFixTypography.labelSmall.copyWith(
                                  color: CityFixColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );

    if (widget.height != null) {
      return SizedBox(height: widget.height, child: content);
    }
    return content;
  }
}

class _SurfaceToggleBar extends StatelessWidget {
  const _SurfaceToggleBar({required this.style, required this.onChanged});

  final MapSurfaceStyle style;
  final ValueChanged<MapSurfaceStyle> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: CityFixColors.sidebarBg.withValues(alpha: 0.92),
        borderRadius: CityFixRadii.badgeRadius,
        border: Border.all(color: CityFixColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: MapSurfaceStyle.values.map((option) {
          final isSelected = option == style;
          return InkWell(
            onTap: () => onChanged(option),
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: CityFixSpacing.sm,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? CityFixColors.primaryAccent
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                option.label,
                style: CityFixTypography.labelSmall.copyWith(
                  color: isSelected
                      ? CityFixColors.textOnAccent
                      : CityFixColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _MapHudChip extends StatelessWidget {
  const _MapHudChip({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: CityFixSpacing.sm - 2,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: CityFixColors.sidebarBg.withValues(alpha: 0.92),
        borderRadius: CityFixRadii.badgeRadius,
        border: Border.all(color: CityFixColors.border),
      ),
      child: child,
    );
  }
}

class _MapHudButton extends StatelessWidget {
  const _MapHudButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: CityFixColors.cardBg.withValues(alpha: 0.94),
        borderRadius: CityFixRadii.badgeRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: CityFixRadii.badgeRadius,
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              borderRadius: CityFixRadii.badgeRadius,
              border: Border.all(color: CityFixColors.border),
            ),
            child: Icon(icon, size: 18, color: CityFixColors.textPrimary),
          ),
        ),
      ),
    );
  }
}

class _MapRenderCluster {
  _MapRenderCluster({required this.screenPos, required this.issues});

  final Offset screenPos;
  final List<CivicIssue> issues;

  bool get isCluster => issues.length > 1;
}

class _IndiaMapPainter extends CustomPainter {
  const _IndiaMapPainter({
    required this.center,
    required this.zoom,
    required this.surfaceStyle,
    required this.layers,
    required this.issues,
    required this.clusters,
    required this.selectedIssueId,
    required this.userLocation,
  });

  final LatLng center;
  final double zoom;
  final MapSurfaceStyle surfaceStyle;
  final CityFixMapLayerConfig layers;
  final List<CivicIssue> issues;
  final List<_MapRenderCluster> clusters;
  final String? selectedIssueId;
  final LatLng? userLocation;

  Offset _project(LatLng point, Size size) {
    return IndiaMapProjection.latLngToScreen(
      point,
      center: center,
      zoom: zoom,
      viewport: size,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final isSatellite = surfaceStyle == MapSurfaceStyle.satelliteTerrain;

    // 1. Graticule / Coordinate grid lines
    final gridPaint = Paint()
      ..color =
          (isSatellite ? const Color(0xFF132E36) : CityFixColors.mapGridLine)
              .withValues(alpha: 0.65)
      ..strokeWidth = 0.75;

    for (var lat = 8.0; lat <= 36.0; lat += 4.0) {
      final p1 = _project(LatLng(lat, 66.0), size);
      final p2 = _project(LatLng(lat, 99.0), size);
      canvas.drawLine(p1, p2, gridPaint);
    }
    for (var lng = 68.0; lng <= 96.0; lng += 4.0) {
      final p1 = _project(LatLng(5.0, lng), size);
      final p2 = _project(LatLng(38.0, lng), size);
      canvas.drawLine(p1, p2, gridPaint);
    }

    // 2. Mainland & Island Landmass Fill
    final landPath = Path();
    for (var i = 0; i < IndiaGeoData.mainlandPolygon.length; i++) {
      final pt = _project(IndiaGeoData.mainlandPolygon[i], size);
      if (i == 0) {
        landPath.moveTo(pt.dx, pt.dy);
      } else {
        landPath.lineTo(pt.dx, pt.dy);
      }
    }
    landPath.close();

    final islandPaths = <Path>[];
    for (final island in IndiaGeoData.islandPolygons) {
      final p = Path();
      for (var i = 0; i < island.length; i++) {
        final pt = _project(island[i], size);
        if (i == 0) {
          p.moveTo(pt.dx, pt.dy);
        } else {
          p.lineTo(pt.dx, pt.dy);
        }
      }
      p.close();
      islandPaths.add(p);
    }

    if (isSatellite) {
      // Subtle bathymetry coastal halo
      canvas.drawPath(
        landPath,
        Paint()
          ..color = const Color(0xFF0E2931)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6.0
          ..strokeJoin = StrokeJoin.round,
      );
    }

    final landFill = Paint()
      ..color = isSatellite
          ? CityFixColors.mapSatelliteLand
          : CityFixColors.mapLandDark
      ..style = PaintingStyle.fill;
    canvas.drawPath(landPath, landFill);
    for (final p in islandPaths) {
      canvas.drawPath(p, landFill);
    }

    for (final pt in IndiaGeoData.lakshadweepIslands) {
      canvas.drawCircle(_project(pt, size), 2.5, landFill);
    }

    // Clip interior terrain / arterial / state boundaries inside India landmass
    canvas.save();
    canvas.clipPath(landPath);

    if (isSatellite) {
      // Subtle terrain elevation bands (Deccan & Himalayan foothills feel)
      final deccanCenter = _project(const LatLng(19.5, 76.5), size);
      canvas.drawCircle(
        deccanCenter,
        size.shortestSide * 0.25 * IndiaMapProjection.zoomMultiplier(zoom),
        Paint()
          ..color = CityFixColors.mapSatelliteElevationLow.withValues(
            alpha: 0.45,
          )
          ..style = PaintingStyle.fill,
      );
      final himalayanCenter = _project(const LatLng(31.8, 77.5), size);
      canvas.drawCircle(
        himalayanCenter,
        size.shortestSide * 0.14 * IndiaMapProjection.zoomMultiplier(zoom),
        Paint()
          ..color = CityFixColors.mapSatelliteElevationHigh.withValues(
            alpha: 0.55,
          )
          ..style = PaintingStyle.fill,
      );
    }

    // 3. Internal state boundary lines
    if (layers.showStateBoundaries) {
      final stateBorderPaint = Paint()
        ..color =
            (isSatellite
                    ? CityFixColors.mapSatelliteBorder
                    : CityFixColors.mapStateBorder)
                .withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..strokeJoin = StrokeJoin.round;

      for (final polyline in IndiaGeoData.stateBorderLines) {
        final path = Path();
        for (var i = 0; i < polyline.length; i++) {
          final pt = _project(polyline[i], size);
          if (i == 0) {
            path.moveTo(pt.dx, pt.dy);
          } else {
            path.lineTo(pt.dx, pt.dy);
          }
        }
        canvas.drawPath(path, stateBorderPaint);
      }
    }

    canvas.restore();

    // Crisp outer India coastline border
    final outerBorderPaint = Paint()
      ..color = isSatellite
          ? CityFixColors.primaryAccent.withValues(alpha: 0.48)
          : CityFixColors.mapStateBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(landPath, outerBorderPaint);
    for (final p in islandPaths) {
      canvas.drawPath(p, outerBorderPaint);
    }

    // 4. City nodes and labels — painted AFTER restore() so border-city labels
    //    (e.g. Guwahati, Shillong, Agartala) are never clipped by the land polygon.
    if (layers.showCityLabels) {
      _paintCities(canvas, size, isSatellite);
    }

    // 5. Heatmap density blobs (Red -> Orange -> Yellow -> Green/Blue)
    if (layers.showHeatmap && issues.isNotEmpty) {
      _paintHeatmap(canvas, size);
    }

    // 6. Optional user location indicator
    if (layers.showUserLocation && userLocation != null) {
      final uPos = _project(userLocation!, size);
      canvas.drawCircle(
        uPos,
        14,
        Paint()..color = CityFixColors.secondaryAccent.withValues(alpha: 0.20),
      );
      canvas.drawCircle(
        uPos,
        6,
        Paint()..color = CityFixColors.secondaryAccent,
      );
      canvas.drawCircle(
        uPos,
        6,
        Paint()
          ..color = CityFixColors.textPrimary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
    }

    // 7. Priority markers and cluster badges
    if (layers.showMarkers) {
      for (final cluster in clusters) {
        if (cluster.isCluster) {
          _paintClusterBadge(canvas, cluster);
        } else {
          final issue = cluster.issues.first;
          _paintIssuePin(
            canvas,
            cluster.screenPos,
            issue,
            isSelected: issue.id == selectedIssueId,
          );
        }
      }
    }
  }

  void _paintCities(Canvas canvas, Size size, bool isSatellite) {
    final dotPaint = Paint()
      ..color =
          (isSatellite ? const Color(0xFF38BDF8) : CityFixColors.primaryAccent)
              .withValues(alpha: 0.60);

    final placedLabels = CityFixMapLabelLayout.computeVisibleLabels(
      center: center,
      zoom: zoom,
      viewport: size,
    );

    final labelStyle = CityFixMapLabelLayout.labelTextStyle.copyWith(
      color: isSatellite
          ? const Color(0xFFE2E8F0).withValues(alpha: 0.88)
          : CityFixColors.textSecondary.withValues(alpha: 0.92),
    );

    for (final placed in placedLabels) {
      canvas.drawCircle(
        placed.dotOffset,
        placed.city.isCapital ? 2.2 : 1.6,
        dotPaint,
      );

      final tp = TextPainter(
        text: TextSpan(text: placed.city.name, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, placed.labelOffset);
    }
  }

  void _paintHeatmap(Canvas canvas, Size size) {
    final blobRadius = (36.0 + math.min(26.0, zoom * 2.4)).clamp(30.0, 68.0);

    for (final issue in issues) {
      final pos = _project(issue.location.coordinates, size);
      if (pos.dx < -blobRadius ||
          pos.dy < -blobRadius ||
          pos.dx > size.width + blobRadius ||
          pos.dy > size.height + blobRadius) {
        continue;
      }

      final weightFactor = switch (issue.severity) {
        IssueSeverity.critical => 1.0,
        IssueSeverity.high => 0.88,
        IssueSeverity.medium => 0.72,
        IssueSeverity.low => 0.56,
      };

      final colors = issue.status.isCompleted
          ? <Color>[
              CityFixColors.success.withValues(alpha: 0.45),
              CityFixColors.secondaryAccent.withValues(alpha: 0.22),
              Colors.transparent,
            ]
          : <Color>[
              CityFixColors.critical.withValues(alpha: 0.55 * weightFactor),
              CityFixColors.orangeHeat.withValues(alpha: 0.40 * weightFactor),
              CityFixColors.warning.withValues(alpha: 0.24 * weightFactor),
              CityFixColors.success.withValues(alpha: 0.10),
              Colors.transparent,
            ];

      final stops = issue.status.isCompleted
          ? const <double>[0.0, 0.55, 1.0]
          : const <double>[0.0, 0.30, 0.58, 0.82, 1.0];

      final paint = Paint()
        ..shader = RadialGradient(
          colors: colors,
          stops: stops,
        ).createShader(Rect.fromCircle(center: pos, radius: blobRadius));

      canvas.drawCircle(pos, blobRadius, paint);
    }
  }

  void _paintClusterBadge(Canvas canvas, _MapRenderCluster cluster) {
    var highestSeverity = IssueSeverity.low;
    for (final issue in cluster.issues) {
      if (issue.severity.weight > highestSeverity.weight) {
        highestSeverity = issue.severity;
      }
    }
    final accent = CityFixIcons.colorForSeverity(highestSeverity);
    final pos = cluster.screenPos;

    canvas.drawCircle(pos, 19, Paint()..color = accent.withValues(alpha: 0.22));
    canvas.drawCircle(pos, 14, Paint()..color = CityFixColors.cardBg);
    canvas.drawCircle(
      pos,
      14,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final tp = TextPainter(
      text: TextSpan(
        text: '${cluster.issues.length}',
        style: CityFixTypography.numericLabel.copyWith(
          color: CityFixColors.textPrimary,
          fontSize: 11,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2));
  }

  void _paintIssuePin(
    Canvas canvas,
    Offset tip,
    CivicIssue issue, {
    required bool isSelected,
  }) {
    final Color color;
    if (issue.status.isCompleted) {
      color = CityFixColors.success;
    } else if (issue.severity == IssueSeverity.critical ||
        issue.severity == IssueSeverity.high) {
      color = CityFixColors.critical;
    } else if (issue.status == IssueStatus.inProgress) {
      color = CityFixColors.secondaryAccent;
    } else {
      color = CityFixColors.warning;
    }

    if (isSelected) {
      canvas.drawCircle(
        Offset(tip.dx, tip.dy - 14),
        18,
        Paint()..color = CityFixColors.primaryAccent.withValues(alpha: 0.26),
      );
    }

    const r = 9.5;
    final cy = tip.dy - 15;
    final pinPath = Path()
      ..moveTo(tip.dx, tip.dy)
      ..cubicTo(tip.dx - 4, tip.dy - 6, tip.dx - r, cy + 4, tip.dx - r, cy)
      ..arcToPoint(
        Offset(tip.dx + r, cy),
        radius: const Radius.circular(r),
        clockwise: true,
      )
      ..cubicTo(tip.dx + r, cy + 4, tip.dx + 4, tip.dy - 6, tip.dx, tip.dy)
      ..close();

    canvas.drawPath(
      pinPath,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      pinPath,
      Paint()
        ..color = isSelected
            ? CityFixColors.textPrimary
            : CityFixColors.primaryBg.withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? 1.8 : 1.0,
    );

    // Crisp inner indicator glyph (! for urgent, check for resolved, dot for in-progress)
    final symbol = issue.status.isCompleted
        ? '✓'
        : (issue.severity == IssueSeverity.critical ||
              issue.severity == IssueSeverity.high)
        ? '!'
        : '•';
    final tp = TextPainter(
      text: TextSpan(
        text: symbol,
        style: CityFixTypography.labelSmall.copyWith(
          color: CityFixColors.textOnAccent,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(tip.dx - tp.width / 2, cy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _IndiaMapPainter oldDelegate) =>
      oldDelegate.center != center ||
      oldDelegate.zoom != zoom ||
      oldDelegate.surfaceStyle != surfaceStyle ||
      oldDelegate.layers != layers ||
      oldDelegate.issues != issues ||
      oldDelegate.selectedIssueId != selectedIssueId ||
      oldDelegate.userLocation != userLocation;
}

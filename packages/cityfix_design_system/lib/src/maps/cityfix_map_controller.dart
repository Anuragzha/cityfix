import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show Offset, Size;
import 'package:latlong2/latlong.dart' show LatLng;

import '../models/issue_models.dart';
import 'india_geo_data.dart';

/// Visual rendering mode for [CityFixMapView].
enum MapSurfaceStyle {
  darkVector('Map'),
  satelliteTerrain('Satellite');

  const MapSurfaceStyle(this.label);
  final String label;
}

/// Layer toggle configuration for [CityFixMapController].
@immutable
class CityFixMapLayerConfig {
  const CityFixMapLayerConfig({
    this.showHeatmap = true,
    this.showMarkers = true,
    this.showClusters = true,
    this.showStateBoundaries = true,
    this.showCityLabels = true,
    this.showUserLocation = true,
  });

  final bool showHeatmap;
  final bool showMarkers;
  final bool showClusters;
  final bool showStateBoundaries;
  final bool showCityLabels;
  final bool showUserLocation;

  CityFixMapLayerConfig copyWith({
    bool? showHeatmap,
    bool? showMarkers,
    bool? showClusters,
    bool? showStateBoundaries,
    bool? showCityLabels,
    bool? showUserLocation,
  }) {
    return CityFixMapLayerConfig(
      showHeatmap: showHeatmap ?? this.showHeatmap,
      showMarkers: showMarkers ?? this.showMarkers,
      showClusters: showClusters ?? this.showClusters,
      showStateBoundaries: showStateBoundaries ?? this.showStateBoundaries,
      showCityLabels: showCityLabels ?? this.showCityLabels,
      showUserLocation: showUserLocation ?? this.showUserLocation,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CityFixMapLayerConfig &&
          other.showHeatmap == showHeatmap &&
          other.showMarkers == showMarkers &&
          other.showClusters == showClusters &&
          other.showStateBoundaries == showStateBoundaries &&
          other.showCityLabels == showCityLabels &&
          other.showUserLocation == showUserLocation;

  @override
  int get hashCode => Object.hash(
    showHeatmap,
    showMarkers,
    showClusters,
    showStateBoundaries,
    showCityLabels,
    showUserLocation,
  );
}

/// Extensible adapter contract for future external tile providers
/// (Google Maps, Mapbox, or OpenStreetMap raster/vector tiles).
abstract interface class MapTileProviderAdapter {
  String get providerId;
  String get displayName;
  bool get requiresNetwork;
  String? buildTileUrl(int z, int x, int y, MapSurfaceStyle style);
}

/// Offline vector tile adapter representing CityFix's built-in India map canvas.
class LocalVectorMapTileAdapter implements MapTileProviderAdapter {
  const LocalVectorMapTileAdapter();

  @override
  String get providerId => 'cityfix_local_vector';

  @override
  String get displayName => 'CityFix Offline India Vector';

  @override
  bool get requiresNetwork => false;

  @override
  String? buildTileUrl(int z, int x, int y, MapSurfaceStyle style) => null;
}

/// Reactive map camera, layer, and selection state controller.
class CityFixMapController extends ChangeNotifier {
  CityFixMapController({
    LatLng initialCenter = IndiaBounds.defaultCenter,
    double initialZoom = 1.0,
    MapSurfaceStyle initialStyle = MapSurfaceStyle.darkVector,
    CityFixMapLayerConfig initialLayers = const CityFixMapLayerConfig(),
    MapTileProviderAdapter? tileProvider,
    LatLng? userLocation,
  }) : _initialCenter = IndiaBounds.clamp(initialCenter),
       _initialZoom = initialZoom.clamp(minZoom, maxZoom),
       _center = IndiaBounds.clamp(initialCenter),
       _zoom = initialZoom.clamp(minZoom, maxZoom),
       _surfaceStyle = initialStyle,
       _layers = initialLayers,
       _tileProvider = tileProvider ?? const LocalVectorMapTileAdapter(),
       _userLocation = userLocation != null
           ? IndiaBounds.clamp(userLocation)
           : null;

  static const double minZoom = 1.0;
  static const double maxZoom = 18.0;

  final LatLng _initialCenter;
  final double _initialZoom;
  LatLng _center;
  double _zoom;
  MapSurfaceStyle _surfaceStyle;
  CityFixMapLayerConfig _layers;
  MapTileProviderAdapter _tileProvider;
  String? _selectedIssueId;
  LatLng? _userLocation;

  LatLng get center => _center;
  double get zoom => _zoom;
  MapSurfaceStyle get surfaceStyle => _surfaceStyle;
  CityFixMapLayerConfig get layers => _layers;
  MapTileProviderAdapter get tileProvider => _tileProvider;
  String? get selectedIssueId => _selectedIssueId;
  LatLng? get userLocation => _userLocation;

  void zoomIn([double step = 1.5]) => setZoom(_zoom + step);

  void zoomOut([double step = 1.5]) => setZoom(_zoom - step);

  void setZoom(double nextZoom) {
    final clamped = nextZoom.clamp(minZoom, maxZoom);
    if (clamped == _zoom) return;
    _zoom = clamped;
    notifyListeners();
  }

  void focusOn(LatLng target, {double? zoom}) {
    final nextCenter = IndiaBounds.clamp(target);
    final nextZoom = zoom != null ? zoom.clamp(minZoom, maxZoom) : _zoom;
    if (nextCenter == _center && nextZoom == _zoom) return;
    _center = nextCenter;
    _zoom = nextZoom;
    notifyListeners();
  }

  void panByScreenDelta(Offset delta, Size viewport) {
    if (viewport.isEmpty || delta == Offset.zero) return;
    final nextCenter = IndiaMapProjection.panCenterByScreenDelta(
      currentCenter: _center,
      screenDelta: delta,
      zoom: _zoom,
      viewport: viewport,
    );
    if (nextCenter == _center) return;
    _center = nextCenter;
    notifyListeners();
  }

  void recenter() {
    if (_userLocation != null) {
      focusOn(_userLocation!, zoom: math.max(_zoom, 6.0));
      return;
    }
    focusOn(_initialCenter, zoom: _initialZoom);
  }

  void setSurfaceStyle(MapSurfaceStyle style) {
    if (style == _surfaceStyle) return;
    _surfaceStyle = style;
    notifyListeners();
  }

  void updateLayers(CityFixMapLayerConfig nextLayers) {
    if (nextLayers == _layers) return;
    _layers = nextLayers;
    notifyListeners();
  }

  void selectIssue(String? issueId) {
    if (issueId == _selectedIssueId) return;
    _selectedIssueId = issueId;
    notifyListeners();
  }

  void setUserLocation(LatLng? location) {
    final clamped = location != null ? IndiaBounds.clamp(location) : null;
    if (clamped == _userLocation) return;
    _userLocation = clamped;
    notifyListeners();
  }

  void setTileProvider(MapTileProviderAdapter provider) {
    _tileProvider = provider;
    notifyListeners();
  }

  /// Fits camera center and approximate zoom to frame [issues] inside India.
  void fitIssues(List<CivicIssue> issues) {
    if (issues.isEmpty) {
      focusOn(IndiaBounds.defaultCenter, zoom: 1.0);
      return;
    }
    if (issues.length == 1) {
      focusOn(issues.first.location.coordinates, zoom: 8.0);
      return;
    }
    var minLat = 90.0;
    var maxLat = -90.0;
    var minLng = 180.0;
    var maxLng = -180.0;
    for (final issue in issues) {
      final p = IndiaBounds.clamp(issue.location.coordinates);
      minLat = math.min(minLat, p.latitude);
      maxLat = math.max(maxLat, p.latitude);
      minLng = math.min(minLng, p.longitude);
      maxLng = math.max(maxLng, p.longitude);
    }
    final mid = LatLng((minLat + maxLat) / 2, (minLng + maxLng) / 2);
    final span = math.max(maxLat - minLat, maxLng - minLng);
    final estimatedZoom = span <= 0.1
        ? 11.0
        : span <= 1.0
        ? 8.0
        : span <= 4.0
        ? 5.0
        : span <= 12.0
        ? 2.8
        : 1.2;
    focusOn(mid, zoom: estimatedZoom);
  }
}

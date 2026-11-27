import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

/// Geographic bounding limits and center for India-only CityFix mapping.
abstract final class IndiaBounds {
  static const double minLat = 6.4;
  static const double maxLat = 37.2;
  static const double minLng = 68.0;
  static const double maxLng = 97.5;

  /// Geographic center of India (Nagpur region).
  static const LatLng defaultCenter = LatLng(22.5937, 78.9629);

  static bool contains(LatLng point) {
    return point.latitude >= minLat &&
        point.latitude <= maxLat &&
        point.longitude >= minLng &&
        point.longitude <= maxLng;
  }

  static LatLng clamp(LatLng point) {
    return LatLng(
      point.latitude.clamp(minLat, maxLat),
      point.longitude.clamp(minLng, maxLng),
    );
  }
}

/// Web Mercator (EPSG:3857) projection utilities aligned with India bounds
/// and future Z/X/Y tile provider integrations.
abstract final class IndiaMapProjection {
  static double _latToMercatorY(double lat) {
    final clampedLat = lat.clamp(-85.0511, 85.0511);
    final rad = clampedLat * math.pi / 180.0;
    final sinLat = math.sin(rad);
    final y = 0.5 - math.log((1 + sinLat) / (1 - sinLat)) / (4 * math.pi);
    return y;
  }

  static double _mercatorYToLat(double y) {
    final n = math.pi - 2.0 * math.pi * y;
    final latRad = math.atan(0.5 * (math.exp(n) - math.exp(-n)));
    return latRad * 180.0 / math.pi;
  }

  static double _lngToMercatorX(double lng) => (lng + 180.0) / 360.0;

  static double _mercatorXToLng(double x) => x * 360.0 - 180.0;

  static final double _minX = _lngToMercatorX(IndiaBounds.minLng);
  static final double _maxX = _lngToMercatorX(IndiaBounds.maxLng);
  static final double _minY = _latToMercatorY(IndiaBounds.maxLat);
  static final double _maxY = _latToMercatorY(IndiaBounds.minLat);

  static double get _spanX => _maxX - _minX;
  static double get _spanY => _maxY - _minY;

  /// Base pixels-per-world-unit at `zoom == 1.0` fitting India inside [viewport].
  static double baseWorldScale(Size viewport) {
    final usableW = math.max(1.0, viewport.width * 0.88);
    final usableH = math.max(1.0, viewport.height * 0.88);
    return math.min(usableW / _spanX, usableH / _spanY);
  }

  /// Exponential zoom multiplier from logical map zoom (`1.0` .. `18.0`).
  static double zoomMultiplier(double zoom) =>
      math.pow(1.36, zoom.clamp(1.0, 18.0) - 1.0).toDouble();

  /// Converts geographic [point] into screen coordinates inside [viewport].
  static Offset latLngToScreen(
    LatLng point, {
    required LatLng center,
    required double zoom,
    required Size viewport,
  }) {
    final pxPerUnit = baseWorldScale(viewport) * zoomMultiplier(zoom);
    final centerX = _lngToMercatorX(center.longitude);
    final centerY = _latToMercatorY(center.latitude);
    final pointX = _lngToMercatorX(point.longitude);
    final pointY = _latToMercatorY(point.latitude);

    return Offset(
      viewport.width / 2 + (pointX - centerX) * pxPerUnit,
      viewport.height / 2 + (pointY - centerY) * pxPerUnit,
    );
  }

  /// Converts screen [offset] inside [viewport] back into geographic [LatLng].
  static LatLng screenToLatLng(
    Offset offset, {
    required LatLng center,
    required double zoom,
    required Size viewport,
  }) {
    final pxPerUnit = baseWorldScale(viewport) * zoomMultiplier(zoom);
    final centerX = _lngToMercatorX(center.longitude);
    final centerY = _latToMercatorY(center.latitude);

    final pointX = centerX + (offset.dx - viewport.width / 2) / pxPerUnit;
    final pointY = centerY + (offset.dy - viewport.height / 2) / pxPerUnit;

    return LatLng(
      _mercatorYToLat(pointY.clamp(0.001, 0.999)),
      _mercatorXToLng(pointX.clamp(0.0, 1.0)),
    );
  }

  /// Computes a new [LatLng] center after dragging by [screenDelta].
  static LatLng panCenterByScreenDelta({
    required LatLng currentCenter,
    required Offset screenDelta,
    required double zoom,
    required Size viewport,
  }) {
    final pxPerUnit = baseWorldScale(viewport) * zoomMultiplier(zoom);
    final nextX =
        _lngToMercatorX(currentCenter.longitude) - screenDelta.dx / pxPerUnit;
    final nextY =
        _latToMercatorY(currentCenter.latitude) - screenDelta.dy / pxPerUnit;
    return IndiaBounds.clamp(
      LatLng(
        _mercatorYToLat(nextY.clamp(0.001, 0.999)),
        _mercatorXToLng(nextX.clamp(0.0, 1.0)),
      ),
    );
  }
}

/// Simplified vector geographic dataset for India (mainland, islands, borders).
abstract final class IndiaGeoData {
  /// Simplified closed polygon of India mainland coastline & international border.
  static const List<LatLng> mainlandPolygon = <LatLng>[
    LatLng(23.70, 68.50),
    LatLng(24.30, 68.85),
    LatLng(24.65, 70.95),
    LatLng(26.90, 70.20),
    LatLng(28.00, 71.80),
    LatLng(29.90, 73.88),
    LatLng(30.90, 74.55),
    LatLng(31.65, 74.55),
    LatLng(32.65, 74.60),
    LatLng(34.05, 73.75),
    LatLng(34.65, 74.50),
    LatLng(35.85, 75.50),
    LatLng(36.95, 75.20),
    LatLng(35.50, 77.70),
    LatLng(34.55, 78.90),
    LatLng(33.15, 79.10),
    LatLng(32.25, 78.65),
    LatLng(31.40, 78.95),
    LatLng(30.25, 80.35),
    LatLng(29.00, 80.15),
    LatLng(28.45, 81.15),
    LatLng(27.45, 83.25),
    LatLng(27.35, 84.95),
    LatLng(26.55, 87.95),
    LatLng(27.15, 88.05),
    LatLng(28.05, 88.62),
    LatLng(27.20, 88.90),
    LatLng(26.85, 89.80),
    LatLng(26.95, 92.10),
    LatLng(27.80, 91.65),
    LatLng(29.25, 94.90),
    LatLng(28.25, 97.25),
    LatLng(27.35, 97.10),
    LatLng(26.75, 95.30),
    LatLng(25.70, 94.75),
    LatLng(24.45, 94.65),
    LatLng(23.70, 93.40),
    LatLng(22.00, 93.15),
    LatLng(22.95, 92.35),
    LatLng(23.90, 92.25),
    LatLng(23.00, 91.55),
    LatLng(23.85, 91.22),
    LatLng(24.95, 92.45),
    LatLng(25.18, 91.35),
    LatLng(25.85, 89.90),
    LatLng(26.30, 88.85),
    LatLng(25.05, 88.70),
    LatLng(24.15, 88.65),
    LatLng(22.95, 88.90),
    LatLng(21.65, 88.90),
    LatLng(21.55, 87.50),
    LatLng(20.70, 87.05),
    LatLng(19.35, 85.05),
    LatLng(17.70, 83.35),
    LatLng(16.55, 82.30),
    LatLng(15.50, 80.25),
    LatLng(13.10, 80.30),
    LatLng(11.75, 79.80),
    LatLng(10.30, 79.88),
    LatLng(9.28, 79.32),
    LatLng(8.08, 77.54),
    LatLng(8.50, 76.90),
    LatLng(9.95, 76.22),
    LatLng(11.25, 75.76),
    LatLng(12.90, 74.82),
    LatLng(15.45, 73.78),
    LatLng(17.00, 73.25),
    LatLng(19.05, 72.82),
    LatLng(20.40, 72.80),
    LatLng(21.70, 72.55),
    LatLng(22.30, 72.25),
    LatLng(20.72, 70.95),
    LatLng(21.65, 69.60),
    LatLng(22.45, 69.05),
    LatLng(22.85, 69.35),
  ];

  /// Andaman & Nicobar island chain simplified polygons.
  static const List<List<LatLng>> islandPolygons = <List<LatLng>>[
    <LatLng>[
      LatLng(13.50, 92.85),
      LatLng(13.10, 93.05),
      LatLng(12.10, 92.85),
      LatLng(11.50, 92.65),
      LatLng(11.65, 92.48),
      LatLng(12.95, 92.68),
    ],
    <LatLng>[
      LatLng(9.20, 92.75),
      LatLng(8.25, 93.45),
      LatLng(6.95, 93.85),
      LatLng(7.05, 93.58),
      LatLng(8.65, 92.95),
    ],
  ];

  /// Lakshadweep archipelago reference points.
  static const List<LatLng> lakshadweepIslands = <LatLng>[
    LatLng(11.22, 72.78),
    LatLng(10.85, 72.18),
    LatLng(10.57, 72.64),
    LatLng(10.10, 73.63),
  ];

  /// Simplified internal state & regional boundary polylines across India.
  static const List<List<LatLng>> stateBorderLines = <List<LatLng>>[
    // J&K / Ladakh / Himachal / Punjab
    <LatLng>[LatLng(32.55, 74.60), LatLng(33.15, 76.25), LatLng(32.90, 78.60)],
    <LatLng>[LatLng(34.30, 75.50), LatLng(32.90, 76.60)],
    <LatLng>[LatLng(32.30, 75.80), LatLng(31.10, 76.60), LatLng(30.40, 77.55)],
    // Punjab / Haryana / Rajasthan / Delhi
    <LatLng>[LatLng(30.90, 74.55), LatLng(29.80, 75.95), LatLng(30.40, 77.55)],
    <LatLng>[
      LatLng(29.90, 73.88),
      LatLng(29.10, 75.80),
      LatLng(28.00, 76.95),
      LatLng(26.85, 77.80),
    ],
    <LatLng>[LatLng(28.85, 76.95), LatLng(28.40, 77.35)],
    // Uttarakhand / UP / Bihar / Jharkhand / WB
    <LatLng>[LatLng(30.40, 77.55), LatLng(29.75, 78.65), LatLng(29.00, 80.15)],
    <LatLng>[
      LatLng(26.85, 77.80),
      LatLng(25.10, 78.80),
      LatLng(24.45, 81.20),
      LatLng(24.20, 83.40),
      LatLng(25.40, 84.35),
      LatLng(27.35, 84.95),
    ],
    <LatLng>[LatLng(24.20, 83.40), LatLng(24.55, 86.20), LatLng(25.25, 87.60)],
    <LatLng>[
      LatLng(26.55, 87.95),
      LatLng(25.25, 87.60),
      LatLng(23.80, 86.95),
      LatLng(22.15, 86.75),
    ],
    // Rajasthan / Gujarat / MP / Maharashtra
    <LatLng>[
      LatLng(24.65, 70.95),
      LatLng(24.55, 73.20),
      LatLng(23.60, 74.45),
      LatLng(25.15, 76.60),
      LatLng(26.85, 77.80),
    ],
    <LatLng>[LatLng(23.60, 74.45), LatLng(21.95, 74.20), LatLng(20.40, 72.80)],
    <LatLng>[
      LatLng(21.95, 74.20),
      LatLng(21.45, 76.80),
      LatLng(21.55, 80.20),
      LatLng(22.60, 81.80),
      LatLng(24.20, 83.40),
    ],
    // Chhattisgarh / Odisha / Telangana / AP
    <LatLng>[
      LatLng(22.60, 81.80),
      LatLng(22.15, 84.20),
      LatLng(20.60, 82.60),
      LatLng(18.70, 81.90),
      LatLng(17.95, 80.95),
    ],
    <LatLng>[LatLng(22.15, 84.20), LatLng(22.15, 86.75)],
    <LatLng>[
      LatLng(21.55, 80.20),
      LatLng(19.70, 79.95),
      LatLng(18.70, 78.10),
      LatLng(16.90, 77.40),
    ],
    <LatLng>[
      LatLng(16.90, 77.40),
      LatLng(16.10, 79.60),
      LatLng(17.95, 80.95),
      LatLng(17.70, 83.35),
    ],
    // Maharashtra / Karnataka / Goa / Kerala / Tamil Nadu
    <LatLng>[
      LatLng(15.70, 73.75),
      LatLng(16.90, 75.40),
      LatLng(17.85, 77.35),
      LatLng(16.90, 77.40),
    ],
    <LatLng>[LatLng(15.70, 73.75), LatLng(14.80, 74.35)],
    <LatLng>[LatLng(16.10, 79.60), LatLng(14.20, 77.95), LatLng(13.10, 80.30)],
    <LatLng>[
      LatLng(12.90, 74.82),
      LatLng(11.95, 76.10),
      LatLng(10.50, 76.95),
      LatLng(8.08, 77.54),
    ],
    <LatLng>[LatLng(11.95, 76.10), LatLng(12.80, 77.90), LatLng(13.10, 80.30)],
    // Northeast state lines
    <LatLng>[
      LatLng(26.85, 89.80),
      LatLng(26.10, 90.00),
      LatLng(25.85, 92.20),
      LatLng(26.75, 95.30),
    ],
    <LatLng>[LatLng(25.85, 92.20), LatLng(24.95, 92.45)],
    <LatLng>[LatLng(24.95, 92.45), LatLng(24.80, 93.60), LatLng(23.70, 93.40)],
  ];
}

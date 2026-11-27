import 'package:latlong2/latlong.dart';

/// Utilities for computing and formatting distances within India.
abstract final class DistanceUtils {
  static const Distance _distance = Distance();

  /// Computes distance in meters between [origin] and [destination].
  static double metersBetween(LatLng origin, LatLng destination) {
    return _distance.as(LengthUnit.Meter, origin, destination);
  }

  /// Formats distance cleanly for mobile cards (`450 m` or `2.1 km`).
  static String formatDistance(LatLng? origin, LatLng destination) {
    if (origin == null) return '';
    final meters = metersBetween(origin, destination);
    if (meters < 1000) {
      return '${meters.round()} m';
    }
    final km = meters / 1000.0;
    return '${km.toStringAsFixed(km < 10 ? 1 : 0)} km';
  }
}

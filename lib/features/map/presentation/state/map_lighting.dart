import '../../../../core/geo/geo_coordinate.dart';
import '../../../../core/geo/solar_position.dart';

/// Appearance of the basemap, independent of server route shade predictions.
final class MapLighting {
  MapLighting.at(GeoCoordinate coordinate, DateTime instant)
    : sun = SolarPosition.at(coordinate, instant);

  final SolarPosition sun;

  bool get castsShadows => sun.altitude > 0;
  double get polarAngle => (90 - sun.altitude).clamp(0.0, 180.0);
  double get ambientIntensity => castsShadows ? 0.32 : 0.26;
  double get sunlightIntensity => castsShadows ? 0.9 : 0;
  double get shadowIntensity => castsShadows ? 0.9 : 0;
  int get sunlightColor => sun.altitude < 10 ? 0xFFFFD4A6 : 0xFFFFF5E6;

  String get preset {
    if (sun.altitude >= 10) return 'day';
    if (sun.altitude <= -6) return 'night';
    return sun.azimuth < 180 ? 'dawn' : 'dusk';
  }
}

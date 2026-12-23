import 'package:flutter_test/flutter_test.dart';
import 'package:igilro/core/geo/geo_coordinate.dart';
import 'package:igilro/features/map/presentation/state/map_camera_settings.dart';
import 'package:igilro/features/map/presentation/state/map_lighting.dart';

void main() {
  const forest = GeoCoordinate(latitude: 37.5478, longitude: 127.0415);
  MapLighting lighting(String instant) =>
      MapLighting.at(forest, DateTime.parse(instant));

  test(
    'Seoul morning and afternoon sun change sides and noon shadows shorten',
    () {
      final morning = lighting('2026-10-28T09:00:00+09:00');
      final noon = lighting('2026-10-28T12:00:00+09:00');
      final afternoon = lighting('2026-10-28T15:00:00+09:00');
      expect(morning.sun.azimuth, inInclusiveRange(90, 180));
      expect(afternoon.sun.azimuth, inInclusiveRange(180, 270));
      expect(noon.sun.altitude, greaterThan(morning.sun.altitude));
      expect(noon.sun.altitude, greaterThan(afternoon.sun.altitude));
      expect(noon.polarAngle, lessThan(morning.polarAngle));
      for (final value in [morning, noon, afternoon]) {
        expect(value.castsShadows, true);
        expect(value.preset, 'day');
        expect(value.sunlightIntensity, greaterThan(value.ambientIntensity));
        expect(value.shadowIntensity, inInclusiveRange(0.85, 1));
      }
    },
  );

  test('offset and UTC represent the same lighting instant', () {
    final kst = lighting('2026-10-28T09:00:00+09:00');
    final utc = lighting('2026-10-28T00:00:00Z');
    expect(kst.sun.altitude, closeTo(utc.sun.altitude, 1e-10));
    expect(kst.sun.azimuth, closeTo(utc.sun.azimuth, 1e-10));
    expect(kst.preset, utc.preset);
  });

  test('night disables sunlight and shadows while retaining readable ambient light', () {
    final night = lighting('2026-10-28T21:00:00+09:00');
    expect(night.sun.altitude, lessThan(0));
    expect(night.polarAngle, greaterThan(90));
    expect(night.castsShadows, false);
    expect(night.sunlightIntensity, 0);
    expect(night.shadowIntensity, 0);
    expect(night.ambientIntensity, greaterThan(0));
    expect(night.preset, 'night');
  });

  test('winter noon has lower sun and longer shadows than summer noon', () {
    final winter = lighting('2026-12-16T12:00:00+09:00');
    final summer = lighting('2026-06-21T12:00:00+09:00');
    expect(winter.sun.altitude, lessThan(summer.sun.altitude));
    expect(winter.polarAngle, greaterThan(summer.polarAngle));
  });

  test('overview lowers perspective while detailed inspection keeps building depth', () {
    expect(MapCameraSettings.pitch(is3D: false, overview: false), 0);
    expect(MapCameraSettings.pitch(is3D: false, overview: true), 0);
    expect(
      MapCameraSettings.overviewPitch,
      lessThan(MapCameraSettings.detailPitch),
    );
    expect(
      MapCameraSettings.detailZoom,
      greaterThan(MapCameraSettings.initialZoom),
    );
  });
}

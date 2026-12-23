import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

import 'package:igilro/core/config/app_config.dart';
import 'package:igilro/core/geo/geo_coordinate.dart';
import 'package:igilro/core/geo/solar_position.dart';
import 'package:igilro/features/map/presentation/state/map_state.dart';
import 'package:igilro/features/map/presentation/state/map_camera_settings.dart';
import 'package:igilro/features/map/presentation/widgets/mapbox_surface.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'native building shadows follow morning, noon, afternoon and night',
    (tester) async {
      final config = AppConfig.fromEnvironment();
      expect(config.mapboxAccessToken, isNotEmpty);
      MapboxOptions.setAccessToken(config.mapboxAccessToken);
      MapboxMapsOptions.setLanguage('ko');
      const report = String.fromEnvironment(
        'IGILRO_LIGHTING_REPORT',
        defaultValue: 'after',
      );
      // Fixed scene for visual comparison only; no routing service area is inferred.
      const center = GeoCoordinate(latitude: 37.5478, longitude: 127.0415);
      final state = ValueNotifier(MapState(center: center, zoom: 18));
      addTearDown(state.dispose);
      MapboxMap? map;
      var ready = false;
      var failed = false;
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            body: ValueListenableBuilder(
              valueListenable: state,
              builder: (_, value, _) => MapboxSurface(
                state: value,
                markers: const [],
                onMapCreated: (value) => map = value,
                onReady: () => ready = true,
                onFailure: () => failed = true,
              ),
            ),
          ),
        ),
      );
      await _waitFor(tester, () => ready || failed);
      expect(failed, false);
      final records = <Map<String, Object?>>[];
      final screenshots = <Map<String, Object?>>[];
      binding.reportData = {
        'report': report,
        'lighting': records,
        'screenshots': screenshots,
      };
      Uint8List? previous;
      for (final hour in [9, 12, 15, 21]) {
        final instant = DateTime.parse(
          '2026-10-28T${hour.toString().padLeft(2, '0')}:00:00+09:00',
        );
        state.value = state.value.copyWith(lightingAt: instant.toUtc());
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 3));
        final sun = SolarPosition.at(center, instant);
        final direction = await map!.getStyleLightProperty(
          'igilro.sun',
          'direction',
        );
        final shadows = await map!.getStyleLightProperty(
          'igilro.sun',
          'cast-shadows',
        );
        expect(shadows.value, hour != 21);
        final angles = direction.value as List;
        expect((angles[0] as num).toDouble(), closeTo(sun.azimuth, 0.01));
        expect(
          (angles[1] as num).toDouble(),
          closeTo((90 - sun.altitude).clamp(0, 180), 0.01),
        );
        final bytes = await map!.snapshot();
        expect(bytes.length, greaterThan(1000));
        if (previous != null) expect(listEquals(bytes, previous), false);
        previous = bytes;
        screenshots.add({
          'screenshotName': 'hour-$hour',
          'bytes': bytes.toList(),
        });
        final camera = await map!.getCameraState();
        records.add({
          'hourKst': hour,
          'instant': instant.toUtc().toIso8601String(),
          'altitude': sun.altitude,
          'azimuth': sun.azimuth,
          'castShadows': shadows.value,
          'direction': direction.value,
          'zoom': camera.zoom,
          'pitch': camera.pitch,
        });
        debugPrint('IGILRO_LIGHTING_$hour ${jsonEncode(records.last)}');
      }
      final framed = [
        const GeoCoordinate(latitude: 37.545, longitude: 127.038),
        const GeoCoordinate(latitude: 37.55, longitude: 127.045),
      ];
      state.value = state.value.copyWith(
        framedCoordinates: framed,
        cameraRevision: 1,
      );
      await _waitForPitch(tester, map!, MapCameraSettings.overviewPitch);
      final overview = await map!.getCameraState();
      expect(overview.pitch, closeTo(MapCameraSettings.overviewPitch, 1));
      final bounds = await map!.coordinateBoundsForCameraUnwrapped(
        overview.toCameraOptions(),
      );
      for (final point in framed) {
        expect(
          point.longitude,
          inInclusiveRange(
            bounds.southwest.coordinates.lng,
            bounds.northeast.coordinates.lng,
          ),
        );
        expect(
          point.latitude,
          inInclusiveRange(
            bounds.southwest.coordinates.lat,
            bounds.northeast.coordinates.lat,
          ),
        );
      }
      state.value = state.value.copyWith(is3D: false, cameraRevision: 2);
      await _waitForPitch(tester, map!, 0);
      expect((await map!.getCameraState()).pitch, closeTo(0, 1));
      state.value = state.value.copyWith(
        is3D: true,
        framedCoordinates: const [],
        zoom: MapCameraSettings.detailZoom,
        cameraRevision: 3,
      );
      await _waitForPitch(tester, map!, MapCameraSettings.detailPitch);
      expect(
        (await map!.getCameraState()).pitch,
        closeTo(MapCameraSettings.detailPitch, 1),
      );
      expect(
        (await map!.getCameraState()).zoom,
        closeTo(MapCameraSettings.detailZoom, 0.1),
      );
      ready = false;
      await map!.loadStyleURI(MapboxStyles.STANDARD_SATELLITE);
      await _waitFor(tester, () => ready || failed);
      expect(failed, false);
      expect(
        (await map!.getStyleLightProperty('igilro.sun', 'cast-shadows')).value,
        false,
      );
      expect(
        (await map!.getStyleImportConfigProperty(
          'basemap',
          'lightPreset',
        )).value,
        'night',
      );
      expect(tester.takeException(), isNull);
    },
  );
}

Future<void> _waitForPitch(
  WidgetTester tester,
  MapboxMap map,
  double pitch,
) async {
  final deadline = DateTime.now().add(const Duration(seconds: 15));
  while (DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 100));
    if (((await map.getCameraState()).pitch - pitch).abs() < 0.01) return;
  }
  expect((await map.getCameraState()).pitch, closeTo(pitch, 0.01));
}

Future<void> _waitFor(WidgetTester tester, bool Function() condition) async {
  final deadline = DateTime.now().add(const Duration(seconds: 45));
  while (!condition() && DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 200));
  }
  expect(condition(), true, reason: 'Native map did not finish loading.');
}

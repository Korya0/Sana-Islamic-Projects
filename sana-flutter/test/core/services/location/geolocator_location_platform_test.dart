import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/services/location/geolocator_location_platform.dart';

void main() {
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
  });

  final samplePosition = Position(
    latitude: 21.4225,
    longitude: 39.8262,
    timestamp: DateTime(2026, 12, 26),
    accuracy: 5,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );

  test(
    'getCurrentPosition uses AndroidSettings with forceLocationManager on Android',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      LocationSettings? captured;

      final platform = GeolocatorLocationPlatform(
        isLocationServiceEnabledCheck: () async => true,
        getCurrentPositionFn: ({locationSettings}) async {
          captured = locationSettings;
          return samplePosition;
        },
      );

      await platform.getCurrentPosition();

      expect(captured, isA<AndroidSettings>());
      expect((captured! as AndroidSettings).forceLocationManager, isTrue);
    },
  );

  test(
    'watchPosition uses AndroidSettings with forceLocationManager on Android',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      LocationSettings? captured;

      final platform = GeolocatorLocationPlatform(
        isLocationServiceEnabledCheck: () async => true,
        getPositionStream: ({locationSettings}) {
          captured = locationSettings;
          return Stream<Position>.value(samplePosition);
        },
      );

      final fixes = await platform.watchPosition().toList();

      expect(fixes, hasLength(1));
      expect(captured, isA<AndroidSettings>());
      expect((captured! as AndroidSettings).forceLocationManager, isTrue);
    },
  );

  test(
    'watchPosition throws LocationFailure without opening stream when disabled',
    () async {
      var streamOpened = false;
      final platform = GeolocatorLocationPlatform(
        isLocationServiceEnabledCheck: () async => false,
        getPositionStream: ({locationSettings}) {
          streamOpened = true;
          return Stream<Position>.value(samplePosition);
        },
      );

      await expectLater(
        platform.watchPosition().toList(),
        throwsA(isA<LocationFailure>()),
      );
      expect(streamOpened, isFalse);
    },
  );
}

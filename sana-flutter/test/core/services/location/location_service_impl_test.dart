import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_fix.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/core/services/location/location_service_impl.dart';
import 'package:sana/core/utils/logging/app_logger.dart';

Position _position({
  double latitude = 30.0444,
  double longitude = 31.2357,
  double? heading,
}) {
  return Position(
    latitude: latitude,
    longitude: longitude,
    timestamp: DateTime(2026, 12, 18),
    accuracy: 5,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: heading ?? 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );
}

void main() {
  late LocationPermission permissionStatus;
  late LocationPermission requestResult;
  late bool serviceEnabled;
  late Object? permissionError;
  late Object? positionError;
  late Stream<Position> Function()? watchFactory;
  late LocationServiceImpl service;

  setUp(() {
    permissionStatus = LocationPermission.whileInUse;
    requestResult = LocationPermission.whileInUse;
    serviceEnabled = true;
    permissionError = null;
    positionError = null;
    watchFactory = null;
    service = LocationServiceImpl(
      logger: AppLogger(),
      checkPermission: () async {
        if (permissionError != null) throw permissionError!;
        return permissionStatus;
      },
      requestPermission: () async => requestResult,
      isLocationServiceEnabledCheck: () async => serviceEnabled,
      getCurrentPosition: ({locationSettings}) async {
        if (positionError != null) throw positionError!;
        return _position();
      },
      getPositionStream: ({locationSettings}) =>
          watchFactory?.call() ?? const Stream<Position>.empty(),
    );
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
  });

  test('checkPermission returns granted status', () async {
    final result = await service.checkPermission();

    expect(result, isA<Success<LocationPermissionStatus>>());
    expect(
      (result as Success<LocationPermissionStatus>).value,
      LocationPermissionStatus.granted,
    );
  });

  test(
    'requestPermission returns permanentlyDenied when platform does',
    () async {
      requestResult = LocationPermission.deniedForever;
      service = LocationServiceImpl(
        logger: AppLogger(),
        checkPermission: () async => permissionStatus,
        requestPermission: () async => requestResult,
        isLocationServiceEnabledCheck: () async => serviceEnabled,
        getCurrentPosition: ({locationSettings}) async => _position(),
        getPositionStream: ({locationSettings}) =>
            const Stream<Position>.empty(),
      );

      final result = await service.requestPermission();

      expect(
        (result as Success<LocationPermissionStatus>).value,
        LocationPermissionStatus.permanentlyDenied,
      );
    },
  );

  test(
    'getCurrentLocation returns LocationPermissionFailure when denied',
    () async {
      permissionStatus = LocationPermission.denied;

      final result = await service.getCurrentLocation();

      expect(result, isA<FailureResult<LocationFix>>());
      expect(
        (result as FailureResult<LocationFix>).failure,
        isA<LocationPermissionFailure>(),
      );
    },
  );

  test(
    'getCurrentLocation returns LocationFailure on platform error',
    () async {
      positionError = Exception('gps off');

      final result = await service.getCurrentLocation();

      expect(result, isA<FailureResult<LocationFix>>());
      expect(
        (result as FailureResult<LocationFix>).failure,
        isA<LocationFailure>(),
      );
    },
  );

  test('getCurrentLocation returns Success fix when granted', () async {
    service = LocationServiceImpl(
      logger: AppLogger(),
      checkPermission: () async => permissionStatus,
      requestPermission: () async => requestResult,
      isLocationServiceEnabledCheck: () async => serviceEnabled,
      getCurrentPosition: ({locationSettings}) async =>
          _position(latitude: 21.4225, longitude: 39.8262),
      getPositionStream: ({locationSettings}) => const Stream<Position>.empty(),
    );

    final result = await service.getCurrentLocation();

    expect(result, isA<Success<LocationFix>>());
    expect((result as Success<LocationFix>).value.latitude, 21.4225);
  });

  test(
    'getCurrentLocation returns FailureResult when location service disabled',
    () async {
      serviceEnabled = false;

      final result = await service.getCurrentLocation();

      expect(result, isA<FailureResult<LocationFix>>());
      expect(
        (result as FailureResult<LocationFix>).failure,
        isA<LocationFailure>(),
      );
    },
  );

  test('watchLocation emits fixes from platform stream', () async {
    watchFactory = () => Stream<Position>.value(
      _position(latitude: 24.7136, longitude: 46.6753),
    );

    final results = await service.watchLocation().toList();

    expect(results, hasLength(1));
    expect(results.first, isA<Success<LocationFix>>());
    expect((results.first as Success<LocationFix>).value.longitude, 46.6753);
  });

  test(
    'watchLocation emits FailureResult when disabled without opening stream',
    () async {
      var streamOpened = false;
      serviceEnabled = false;
      watchFactory = () {
        streamOpened = true;
        return Stream<Position>.value(_position());
      };

      final results = await service.watchLocation().toList();

      expect(results, hasLength(1));
      expect(results.first, isA<FailureResult<LocationFix>>());
      expect(
        (results.first as FailureResult<LocationFix>).failure,
        isA<LocationFailure>(),
      );
      expect(streamOpened, isFalse);
    },
  );

  test('watchLocation reconnects after a transient stream error', () async {
    final first = StreamController<Position>();
    final second = StreamController<Position>();
    var calls = 0;
    watchFactory = () => calls++ == 0 ? first.stream : second.stream;

    final firstResult = service.watchLocation().first;

    first.addError(Exception('temporary'));
    second.add(_position(latitude: 24.7136, longitude: 46.6753));

    final result = await firstResult.timeout(const Duration(seconds: 2));
    expect(result, isA<Success<LocationFix>>());
    expect((result as Success<LocationFix>).value.longitude, 46.6753);

    await first.close();
    await second.close();
  });

  test('isLocationServiceEnabled returns the platform value', () async {
    serviceEnabled = false;
    service = LocationServiceImpl(
      logger: AppLogger(),
      checkPermission: () async => permissionStatus,
      requestPermission: () async => requestResult,
      isLocationServiceEnabledCheck: () async => serviceEnabled,
      getCurrentPosition: ({locationSettings}) async => _position(),
      getPositionStream: ({locationSettings}) => const Stream<Position>.empty(),
    );

    final result = await service.isLocationServiceEnabled();

    expect(result, isA<Success<bool>>());
    expect((result as Success<bool>).value, isFalse);
  });

  test('isLocationServiceEnabled returns LocationFailure on error', () async {
    service = LocationServiceImpl(
      logger: AppLogger(),
      checkPermission: () async => permissionStatus,
      requestPermission: () async => requestResult,
      isLocationServiceEnabledCheck: () async => throw Exception('boom'),
      getCurrentPosition: ({locationSettings}) async => _position(),
      getPositionStream: ({locationSettings}) => const Stream<Position>.empty(),
    );

    final result = await service.isLocationServiceEnabled();

    expect(result, isA<FailureResult<bool>>());
    expect((result as FailureResult<bool>).failure, isA<LocationFailure>());
  });

  test('uses AndroidSettings with forceLocationManager on Android', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    LocationSettings? captured;

    service = LocationServiceImpl(
      logger: AppLogger(),
      checkPermission: () async => permissionStatus,
      requestPermission: () async => requestResult,
      isLocationServiceEnabledCheck: () async => serviceEnabled,
      getCurrentPosition: ({locationSettings}) async {
        captured = locationSettings;
        return _position();
      },
      getPositionStream: ({locationSettings}) {
        captured = locationSettings;
        return Stream<Position>.value(_position());
      },
    );

    await service.getCurrentLocation();
    expect(captured, isA<AndroidSettings>());
    expect((captured! as AndroidSettings).forceLocationManager, isTrue);
  });
}

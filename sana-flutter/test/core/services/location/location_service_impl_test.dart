import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_fix.dart';
import 'package:sana/core/services/location/location_platform.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/core/services/location/location_service_impl.dart';
import 'package:sana/core/utils/logging/app_logger.dart';

class _FakeLocationPlatform implements LocationPlatform {
  LocationPermissionStatus permissionStatus = LocationPermissionStatus.granted;
  LocationPermissionStatus requestResult = LocationPermissionStatus.granted;
  LocationFix? nextFix;
  Object? positionError;
  bool openAppSettingsResult = true;
  bool openLocationSettingsResult = true;
  bool locationServiceEnabled = true;
  Object? locationServiceEnabledError;
  Stream<LocationFix> Function()? watchFactory;

  @override
  Future<LocationPermissionStatus> hasPermission() async => permissionStatus;

  @override
  Future<LocationPermissionStatus> requestPermission() async => requestResult;

  @override
  Future<bool> isLocationServiceEnabled() async {
    if (locationServiceEnabledError != null) throw locationServiceEnabledError!;
    return locationServiceEnabled;
  }

  @override
  Future<LocationFix> getCurrentPosition() async {
    if (positionError != null) throw positionError!;
    return nextFix ??
        LocationFix(
          latitude: 30.0444,
          longitude: 31.2357,
          takenAt: DateTime(2026, 12, 18),
        );
  }

  @override
  Stream<LocationFix> watchPosition() =>
      watchFactory?.call() ?? const Stream<LocationFix>.empty();

  @override
  Future<bool> openAppSettings() async => openAppSettingsResult;

  @override
  Future<bool> openLocationSettings() async => openLocationSettingsResult;
}

void main() {
  late _FakeLocationPlatform platform;
  late LocationServiceImpl service;

  setUp(() {
    platform = _FakeLocationPlatform();
    service = LocationServiceImpl(logger: AppLogger(), platform: platform);
  });

  test('checkPermission returns granted status from platform', () async {
    platform.permissionStatus = LocationPermissionStatus.granted;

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
      platform.requestResult = LocationPermissionStatus.permanentlyDenied;

      final result = await service.requestPermission();

      expect(result, isA<Success<LocationPermissionStatus>>());
      expect(
        (result as Success<LocationPermissionStatus>).value,
        LocationPermissionStatus.permanentlyDenied,
      );
    },
  );

  test(
    'getCurrentLocation returns LocationPermissionFailure when denied',
    () async {
      platform.permissionStatus = LocationPermissionStatus.denied;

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
      platform.permissionStatus = LocationPermissionStatus.granted;
      platform.positionError = Exception('gps off');

      final result = await service.getCurrentLocation();

      expect(result, isA<FailureResult<LocationFix>>());
      expect(
        (result as FailureResult<LocationFix>).failure,
        isA<LocationFailure>(),
      );
    },
  );

  test('getCurrentLocation returns Success fix when granted', () async {
    final expected = LocationFix(
      latitude: 21.4225,
      longitude: 39.8262,
      takenAt: DateTime(2026, 12, 18),
    );
    platform.nextFix = expected;

    final result = await service.getCurrentLocation();

    expect(result, isA<Success<LocationFix>>());
    expect((result as Success<LocationFix>).value.latitude, 21.4225);
  });

  test('watchLocation emits fixes from platform stream', () async {
    final fix = LocationFix(
      latitude: 24.7136,
      longitude: 46.6753,
      takenAt: DateTime(2026, 12, 18),
    );
    platform.watchFactory = () => Stream<LocationFix>.value(fix);

    final results = await service.watchLocation().toList();

    expect(results, hasLength(1));
    expect(results.first, isA<Success<LocationFix>>());
    expect((results.first as Success<LocationFix>).value.longitude, 46.6753);
  });

  test('watchLocation reconnects after a transient stream error', () async {
    final first = StreamController<LocationFix>();
    final second = StreamController<LocationFix>();
    var calls = 0;
    platform.watchFactory = () => calls++ == 0 ? first.stream : second.stream;

    final fix = LocationFix(
      latitude: 24.7136,
      longitude: 46.6753,
      takenAt: DateTime(2026, 12, 18),
    );
    final firstResult = service.watchLocation().first;

    first.addError(Exception('temporary'));
    // Buffered until the service reconnects after its retry delay.
    second.add(fix);

    final result = await firstResult.timeout(const Duration(seconds: 2));
    expect(result, isA<Success<LocationFix>>());
    expect((result as Success<LocationFix>).value, fix);

    await first.close();
    await second.close();
  });

  test(
    'openAppSettings and openLocationSettings return FailureResult when false',
    () async {
      platform.openAppSettingsResult = false;
      platform.openLocationSettingsResult = false;

      final appRes = await service.openAppSettings();
      final locRes = await service.openLocationSettings();

      expect(appRes, isA<FailureResult<void>>());
      expect(locRes, isA<FailureResult<void>>());
    },
  );

  test('isLocationServiceEnabled returns the platform value', () async {
    platform.locationServiceEnabled = false;

    final result = await service.isLocationServiceEnabled();

    expect(result, isA<Success<bool>>());
    expect((result as Success<bool>).value, isFalse);
  });

  test('isLocationServiceEnabled returns LocationFailure on error', () async {
    platform.locationServiceEnabledError = Exception('boom');

    final result = await service.isLocationServiceEnabled();

    expect(result, isA<FailureResult<bool>>());
    expect((result as FailureResult<bool>).failure, isA<LocationFailure>());
  });
}

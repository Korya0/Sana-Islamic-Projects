import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_fix.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/features/qibla/data/data_sources/compass_local_data_source_impl.dart';
import 'package:sana/features/qibla/data/data_sources/location_local_data_source_impl.dart';
import 'package:sana/features/qibla/data/repositories/qibla_repository_impl.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';
import 'package:sensors_plus/sensors_plus.dart';

class _FakeLocationService implements LocationService {
  Result<LocationFix> currentResult = Success(
    LocationFix(
      latitude: 30.0444,
      longitude: 31.2357,
      takenAt: DateTime(2026, 12, 18),
    ),
  );
  LocationPermissionStatus permissionStatus = LocationPermissionStatus.granted;

  @override
  Future<Result<LocationPermissionStatus>> checkPermission() async =>
      Success(permissionStatus);

  @override
  Future<Result<LocationPermissionStatus>> requestPermission() async =>
      Success(permissionStatus);

  @override
  Future<Result<bool>> isLocationServiceEnabled() async => const Success(true);

  @override
  Future<Result<LocationFix>> getCurrentLocation() async => currentResult;

  @override
  Stream<LocationFix> watchLocation() => const Stream<LocationFix>.empty();

  @override
  Future<Result<void>> openAppSettings() async => const Success(null);

  @override
  Future<Result<void>> openLocationSettings() async => const Success(null);
}

void main() {
  group('CompassLocalDataSourceImpl', () {
    test('hasCompassSensor returns true when magnetometer emits', () async {
      final mag = StreamController<MagnetometerEvent>.broadcast();
      final acc = StreamController<AccelerometerEvent>.broadcast();
      final ds = CompassLocalDataSourceImpl(
        magnetometerStream: mag.stream,
        accelerometerStream: acc.stream,
        hasCompassSensorTimeout: const Duration(milliseconds: 50),
      );

      final future = ds.hasCompassSensor();
      mag.add(MagnetometerEvent(0, 40, 0, DateTime(2026)));
      expect(await future, isTrue);

      await mag.close();
      await acc.close();
    });

    test('hasCompassSensor returns false on timeout', () async {
      final mag = StreamController<MagnetometerEvent>.broadcast();
      final acc = StreamController<AccelerometerEvent>.broadcast();
      final ds = CompassLocalDataSourceImpl(
        magnetometerStream: mag.stream,
        accelerometerStream: acc.stream,
        hasCompassSensorTimeout: const Duration(milliseconds: 20),
      );

      expect(await ds.hasCompassSensor(), isFalse);

      await mag.close();
      await acc.close();
    });

    test(
      'onCompassChanged flags low accuracy when magnetic strength is abnormal',
      () async {
        final mag = StreamController<MagnetometerEvent>.broadcast();
        final acc = StreamController<AccelerometerEvent>.broadcast();
        final ds = CompassLocalDataSourceImpl(
          magnetometerStream: mag.stream,
          accelerometerStream: acc.stream,
        );

        final future = ds.onCompassChanged().first;
        acc.add(AccelerometerEvent(0, 0, 9.8, DateTime(2026)));
        // Very weak magnetic field (< 15 uT) -> low accuracy.
        mag.add(MagnetometerEvent(1, 1, 1, DateTime(2026)));

        final data = await future;
        expect(data.isLowAccuracy, isTrue);

        await mag.close();
        await acc.close();
      },
    );
  });

  group('QiblaRepositoryImpl', () {
    test(
      'calculateQiblaDirection computes bearing from LocationService',
      () async {
        final mag = StreamController<MagnetometerEvent>.broadcast();
        final acc = StreamController<AccelerometerEvent>.broadcast();
        final locationService = _FakeLocationService();
        final repo = QiblaRepositoryImpl(
          compassDataSource: CompassLocalDataSourceImpl(
            magnetometerStream: mag.stream,
            accelerometerStream: acc.stream,
          ),
          locationDataSource: LocationLocalDataSourceImpl(locationService),
          locationService: locationService,
        );

        final result = await repo.calculateQiblaDirection();
        expect(result, isA<Success<QiblaEntity>>());
        final entity = (result as Success<QiblaEntity>).value;
        expect(entity.direction, inInclusiveRange(134.0, 138.0));

        await mag.close();
        await acc.close();
      },
    );

    test('calculateQiblaDirection propagates FailureResult', () async {
      final mag = StreamController<MagnetometerEvent>.broadcast();
      final acc = StreamController<AccelerometerEvent>.broadcast();
      final locationService = _FakeLocationService()
        ..currentResult = const FailureResult(LocationFailure());
      final repo = QiblaRepositoryImpl(
        compassDataSource: CompassLocalDataSourceImpl(
          magnetometerStream: mag.stream,
          accelerometerStream: acc.stream,
        ),
        locationDataSource: LocationLocalDataSourceImpl(locationService),
        locationService: locationService,
      );

      final result = await repo.calculateQiblaDirection();
      expect(result, isA<FailureResult<QiblaEntity>>());

      await mag.close();
      await acc.close();
    });
  });
}

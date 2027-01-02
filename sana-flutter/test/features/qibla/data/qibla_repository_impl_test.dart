import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/app_settings/app_settings_service.dart';
import 'package:sana/core/services/location/location_fix.dart';
import 'package:sana/features/qibla/data/data_sources/compass_local_data_source_impl.dart';
import 'package:sana/features/qibla/data/data_sources/location_local_data_source_impl.dart';
import 'package:sana/features/qibla/data/repositories/qibla_repository_impl.dart';
import 'package:sana/features/qibla/domain/entities/compass_sensor_data.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../../helpers/fake_location_service.dart';

class _FakeAppSettingsService implements AppSettingsService {
  @override
  Future<Result<void>> openAppSettings() async => const Success(null);

  @override
  Future<Result<void>> openLocationSettings() async => const Success(null);
}

void main() {
  group('QiblaRepositoryImpl', () {
    test(
      'calculateQiblaDirection computes bearing from LocationService',
      () async {
        final mag = StreamController<MagnetometerEvent>.broadcast();
        final acc = StreamController<AccelerometerEvent>.broadcast();
        final locationService = FakeLocationService();
        final repo = QiblaRepositoryImpl(
          compassDataSource: CompassLocalDataSourceImpl(
            magnetometerStream: mag.stream,
            accelerometerStream: acc.stream,
          ),
          locationDataSource: LocationLocalDataSourceImpl(locationService),
          locationService: locationService,
          appSettingsService: _FakeAppSettingsService(),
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
      final locationService = FakeLocationService()
        ..currentLocation = FailureResult(LocationFailure());
      final repo = QiblaRepositoryImpl(
        compassDataSource: CompassLocalDataSourceImpl(
          magnetometerStream: mag.stream,
          accelerometerStream: acc.stream,
        ),
        locationDataSource: LocationLocalDataSourceImpl(locationService),
        locationService: locationService,
        appSettingsService: _FakeAppSettingsService(),
      );

      final result = await repo.calculateQiblaDirection();
      expect(result, isA<FailureResult<QiblaEntity>>());

      await mag.close();
      await acc.close();
    });

    test('hasCompassSensor returns true when the magnetometer emits', () async {
      final mag = StreamController<MagnetometerEvent>.broadcast();
      final acc = StreamController<AccelerometerEvent>.broadcast();
      final locationService = FakeLocationService();
      final repo = QiblaRepositoryImpl(
        compassDataSource: CompassLocalDataSourceImpl(
          magnetometerStream: mag.stream,
          accelerometerStream: acc.stream,
          hasCompassSensorTimeout: const Duration(milliseconds: 20),
        ),
        locationDataSource: LocationLocalDataSourceImpl(locationService),
        locationService: locationService,
        appSettingsService: _FakeAppSettingsService(),
      );

      expect(
        (await repo.hasCompassSensor()),
        isA<Success<bool>>().having((s) => s.value, 'value', isFalse),
      );

      final future = repo.hasCompassSensor();
      mag.add(MagnetometerEvent(0, 40, 0, DateTime(2026)));
      expect(
        await future,
        isA<Success<bool>>().having((s) => s.value, 'value', isTrue),
      );

      await mag.close();
      await acc.close();
    });

    test('getCompassStream maps readings to Success', () async {
      final mag = StreamController<MagnetometerEvent>.broadcast();
      final acc = StreamController<AccelerometerEvent>.broadcast();
      final gyro = StreamController<GyroscopeEvent>.broadcast();
      final locationService = FakeLocationService();
      final repo = QiblaRepositoryImpl(
        compassDataSource: CompassLocalDataSourceImpl(
          magnetometerStream: mag.stream,
          accelerometerStream: acc.stream,
          gyroscopeStream: gyro.stream,
        ),
        locationDataSource: LocationLocalDataSourceImpl(locationService),
        locationService: locationService,
        appSettingsService: _FakeAppSettingsService(),
      );

      final future = repo.getCompassStream().first;
      mag.add(MagnetometerEvent(0, 40, 0, DateTime(2026)));
      acc.add(AccelerometerEvent(0, 0, 9.8, DateTime(2026)));

      final result = await future;
      expect(result, isA<Success<CompassSensorData>>());

      await mag.close();
      await acc.close();
      await gyro.close();
    });

    test('getLocationStream maps fixes to Success', () async {
      final mag = StreamController<MagnetometerEvent>.broadcast();
      final acc = StreamController<AccelerometerEvent>.broadcast();
      final gyro = StreamController<GyroscopeEvent>.broadcast();
      final locationService = FakeLocationService();
      final repo = QiblaRepositoryImpl(
        compassDataSource: CompassLocalDataSourceImpl(
          magnetometerStream: mag.stream,
          accelerometerStream: acc.stream,
          gyroscopeStream: gyro.stream,
        ),
        locationDataSource: LocationLocalDataSourceImpl(locationService),
        locationService: locationService,
        appSettingsService: _FakeAppSettingsService(),
      );

      final future = repo.getLocationStream().first;
      locationService.locationController.add(
        Success(
          LocationFix(
            latitude: 21.4225,
            longitude: 39.8262,
            takenAt: DateTime(2026),
          ),
        ),
      );

      final result = await future;
      expect(result, isA<Success<QiblaLocation>>());
      final location = (result as Success<QiblaLocation>).value;
      expect(location.latitude, 21.4225);
      expect(location.longitude, 39.8262);

      await mag.close();
      await acc.close();
      await gyro.close();
    });

    test('getCompassStream maps stream errors to FailureResult', () async {
      final mag = StreamController<MagnetometerEvent>.broadcast();
      final acc = StreamController<AccelerometerEvent>.broadcast();
      final gyro = StreamController<GyroscopeEvent>.broadcast();
      final locationService = FakeLocationService();
      final repo = QiblaRepositoryImpl(
        compassDataSource: CompassLocalDataSourceImpl(
          magnetometerStream: mag.stream,
          accelerometerStream: acc.stream,
          gyroscopeStream: gyro.stream,
        ),
        locationDataSource: LocationLocalDataSourceImpl(locationService),
        locationService: locationService,
        appSettingsService: _FakeAppSettingsService(),
      );

      final future = repo.getCompassStream().first;
      mag.addError(StateError('sensor error'));

      final result = await future;
      expect(result, isA<FailureResult<CompassSensorData>>());

      await mag.close();
      await acc.close();
      await gyro.close();
    });

    test('getLocationStream maps stream errors to FailureResult', () async {
      final mag = StreamController<MagnetometerEvent>.broadcast();
      final acc = StreamController<AccelerometerEvent>.broadcast();
      final gyro = StreamController<GyroscopeEvent>.broadcast();
      final locationService = FakeLocationService();
      final repo = QiblaRepositoryImpl(
        compassDataSource: CompassLocalDataSourceImpl(
          magnetometerStream: mag.stream,
          accelerometerStream: acc.stream,
          gyroscopeStream: gyro.stream,
        ),
        locationDataSource: LocationLocalDataSourceImpl(locationService),
        locationService: locationService,
        appSettingsService: _FakeAppSettingsService(),
      );

      final future = repo.getLocationStream().first;
      locationService.locationController.addError(StateError('gps error'));

      final result = await future;
      expect(result, isA<FailureResult<QiblaLocation>>());

      await mag.close();
      await acc.close();
      await gyro.close();
    });
  });
}

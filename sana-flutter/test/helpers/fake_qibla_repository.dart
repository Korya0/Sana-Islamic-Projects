import 'dart:async';

import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/features/qibla/domain/entities/compass_sensor_data.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';
import 'package:sana/features/qibla/domain/repositories/qibla_repository.dart';

/// In-memory fake for Qibla tests (cubits, widgets, integration flows).
final class FakeQiblaRepository implements QiblaRepository {
  bool hasSensor = true;
  LocationPermissionStatus permissionStatus = LocationPermissionStatus.granted;
  LocationPermissionStatus requestPermissionResult =
      LocationPermissionStatus.granted;
  Result<QiblaEntity> calculateResult = const Success(
    QiblaEntity(
      direction: 136,
      location: QiblaLocation(latitude: 30.0444, longitude: 31.2357),
    ),
  );
  int calculateCalls = 0;
  bool isLocationEnabled = true;
  final compassController =
      StreamController<Result<CompassSensorData>>.broadcast();
  final locationController =
      StreamController<Result<QiblaLocation>>.broadcast();

  @override
  Future<Result<bool>> hasCompassSensor() async => Success(hasSensor);

  @override
  Future<Result<LocationPermissionStatus>> checkLocationPermission() async =>
      Success(permissionStatus);

  @override
  Future<Result<LocationPermissionStatus>> requestLocationPermission() async =>
      Success(requestPermissionResult);

  @override
  Future<Result<bool>> isLocationServiceEnabled() async =>
      Success(isLocationEnabled);

  @override
  Future<Result<QiblaEntity>> calculateQiblaDirection() async {
    calculateCalls++;
    return calculateResult;
  }

  @override
  Stream<Result<CompassSensorData>> getCompassStream() =>
      compassController.stream;

  @override
  Stream<Result<QiblaLocation>> getLocationStream() =>
      locationController.stream;

  @override
  Future<Result<void>> openAppSettings() async => const Success(null);

  @override
  Future<Result<void>> openLocationSettings() async => const Success(null);

  Future<void> dispose() async {
    await compassController.close();
    await locationController.close();
  }
}

import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/features/qibla/domain/entities/compass_sensor_data.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';

abstract interface class QiblaRepository {
  Future<Result<bool>> hasCompassSensor();

  Future<Result<LocationPermissionStatus>> checkLocationPermission();

  Future<Result<LocationPermissionStatus>> requestLocationPermission();

  Future<Result<bool>> isLocationServiceEnabled();

  Future<Result<QiblaEntity>> calculateQiblaDirection();

  Stream<Result<CompassSensorData>> getCompassStream();

  Stream<Result<QiblaLocation>> getLocationStream();

  Future<Result<void>> openAppSettings();

  Future<Result<void>> openLocationSettings();
}

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/qibla/data/data_sources/compass_local_data_source.dart';
import 'package:sana/features/qibla/data/data_sources/location_local_data_source.dart';
import 'package:sana/features/qibla/domain/entities/compass_sensor_data.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';
import 'package:sana/features/qibla/domain/repositories/qibla_repository.dart';
import 'package:sana/features/qibla/domain/utils/qibla_calculator.dart';

class QiblaRepositoryImpl implements QiblaRepository {
  QiblaRepositoryImpl({
    required this.compassDataSource,
    required this.locationDataSource,
    required this.locationService,
    AppLogger? logger,
  }) : _logger = logger ?? AppLogger();

  final CompassLocalDataSource compassDataSource;
  final LocationLocalDataSource locationDataSource;
  final LocationService locationService;
  final AppLogger _logger;

  @override
  Future<Result<bool>> hasCompassSensor() async {
    try {
      return Success(await compassDataSource.hasCompassSensor());
    } on Object catch (error, stackTrace) {
      _logger.error(
        'QiblaRepository: hasCompassSensor failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Success(false);
    }
  }

  @override
  Future<Result<LocationPermissionStatus>> checkLocationPermission() =>
      locationService.checkPermission();

  @override
  Future<Result<LocationPermissionStatus>> requestLocationPermission() =>
      locationService.requestPermission();

  @override
  Future<Result<bool>> isLocationServiceEnabled() =>
      locationService.isLocationServiceEnabled();

  @override
  Future<Result<QiblaEntity>> calculateQiblaDirection() async {
    try {
      final location = await locationDataSource.getCurrentLocation();
      final bearing = QiblaCalculator.calculateBearing(
        latitude: location.latitude,
        longitude: location.longitude,
      );
      return Success(QiblaEntity(direction: bearing, location: location));
    } on Failure catch (failure) {
      return FailureResult(failure);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'QiblaRepository: calculateQiblaDirection failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult(LocationFailure());
    }
  }

  @override
  Stream<Result<CompassSensorData>> getCompassStream() => compassDataSource
      .onCompassChanged()
      .map<Result<CompassSensorData>>(Success.new)
      .handleError((Object error, StackTrace stackTrace) {
        _logger.error(
          'QiblaRepository: compass stream failed',
          error: error,
          stackTrace: stackTrace,
        );
      });

  @override
  Stream<Result<QiblaLocation>> getLocationStream() => locationDataSource
      .onLocationChanged()
      .map<Result<QiblaLocation>>(Success.new)
      .handleError((Object error, StackTrace stackTrace) {
        _logger.error(
          'QiblaRepository: location stream failed',
          error: error,
          stackTrace: stackTrace,
        );
      });

  @override
  Future<Result<void>> openAppSettings() => locationService.openAppSettings();

  @override
  Future<Result<void>> openLocationSettings() =>
      locationService.openLocationSettings();
}

import 'dart:async';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/app_settings/app_settings_service.dart';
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
    required this.appSettingsService,
    AppLogger? logger, // ignore: prefer_initializing_formals
  }) : _logger = logger; // ignore: prefer_initializing_formals

  final CompassLocalDataSource compassDataSource;
  final LocationLocalDataSource locationDataSource;
  final LocationService locationService;
  final AppSettingsService appSettingsService;
  final AppLogger? _logger;

  @override
  Future<Result<bool>> hasCompassSensor() async {
    try {
      return Success(await compassDataSource.hasCompassSensor());
    } on Object catch (error, stackTrace) {
      _logError('hasCompassSensor', error, stackTrace);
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
      final result = await locationDataSource.getCurrentLocation();
      return switch (result) {
        Success(:final value) => Success(
          QiblaEntity(
            direction: QiblaCalculator.calculateBearing(
              latitude: value.latitude,
              longitude: value.longitude,
            ),
            location: value,
          ),
        ),
        FailureResult(:final failure) => FailureResult(failure),
      };
    } on Object catch (error, stackTrace) {
      _logError('calculateQiblaDirection', error, stackTrace);
      return const FailureResult(LocationFailure());
    }
  }

  @override
  Stream<Result<CompassSensorData>> getCompassStream() =>
      _guard(compassDataSource.onCompassChanged(), UnknownFailure.new);

  @override
  Stream<Result<QiblaLocation>> getLocationStream() =>
      _guardResult(locationDataSource.onLocationChanged(), LocationFailure.new);

  @override
  Future<Result<void>> openAppSettings() =>
      appSettingsService.openAppSettings();

  @override
  Future<Result<void>> openLocationSettings() =>
      appSettingsService.openLocationSettings();

  /// Maps [source] values to [Success] and converts stream errors into
  /// [FailureResult] so no raw exception crosses the repository boundary.
  Stream<Result<T>> _guard<T>(
    Stream<T> source,
    Failure Function() fallbackFailure,
  ) {
    return source.transform(
      StreamTransformer<T, Result<T>>.fromHandlers(
        handleData: (value, sink) => sink.add(Success<T>(value)),
        handleError: (Object error, StackTrace stackTrace, sink) {
          _logError('stream', error, stackTrace);
          sink.add(FailureResult<T>(fallbackFailure()));
        },
      ),
    );
  }

  /// Passes through [Result] values and converts unexpected stream errors into
  /// [FailureResult] so no raw exception crosses the repository boundary.
  Stream<Result<T>> _guardResult<T>(
    Stream<Result<T>> source,
    Failure Function() fallbackFailure,
  ) {
    return source.transform(
      StreamTransformer<Result<T>, Result<T>>.fromHandlers(
        handleData: (value, sink) => sink.add(value),
        handleError: (Object error, StackTrace stackTrace, sink) {
          _logError('stream', error, stackTrace);
          sink.add(FailureResult<T>(fallbackFailure()));
        },
      ),
    );
  }

  void _logError(String operation, Object error, StackTrace stackTrace) {
    _logger?.error(
      'QiblaRepository: $operation failed',
      error: error,
      stackTrace: stackTrace,
    );
  }
}

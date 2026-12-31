import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_constants.dart';
import 'package:sana/core/services/location/location_fix.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/core/utils/logging/app_logger.dart';

typedef LocationPermissionCheck = Future<LocationPermission> Function();
typedef CurrentPositionFetch = Future<Position> Function({
  LocationSettings? locationSettings,
});
typedef PositionStreamFetch = Stream<Position> Function({
  LocationSettings? locationSettings,
});
typedef LocationServiceEnabledCheck = Future<bool> Function();

class LocationServiceImpl implements LocationService {
  const LocationServiceImpl({
    required this.logger,
    LocationPermissionCheck? checkPermission,
    LocationPermissionCheck? requestPermission,
    CurrentPositionFetch? getCurrentPosition,
    PositionStreamFetch? getPositionStream,
    LocationServiceEnabledCheck? isLocationServiceEnabledCheck,
  }) : _checkPermission = checkPermission ?? Geolocator.checkPermission,
       _requestPermission = requestPermission ?? Geolocator.requestPermission,
       _getCurrentPosition =
           getCurrentPosition ?? Geolocator.getCurrentPosition,
       _getPositionStream = getPositionStream ?? Geolocator.getPositionStream,
       _isLocationServiceEnabled =
           isLocationServiceEnabledCheck ?? Geolocator.isLocationServiceEnabled;

  final AppLogger logger;
  final LocationPermissionCheck _checkPermission;
  final LocationPermissionCheck _requestPermission;
  final CurrentPositionFetch _getCurrentPosition;
  final PositionStreamFetch _getPositionStream;
  final LocationServiceEnabledCheck _isLocationServiceEnabled;

  static const List<Duration> _watchReconnectDelays = <Duration>[
    AppDurations.ms500,
    AppDurations.ms800,
    AppDurations.ms1400,
  ];

  @override
  Future<Result<LocationPermissionStatus>> checkPermission() =>
      _guard('checkPermission', () async {
        return Success(_mapStatus(await _checkPermission()));
      }, const LocationPermissionFailure());

  @override
  Future<Result<LocationPermissionStatus>> requestPermission() =>
      _guard('requestPermission', () async {
        return Success(_mapStatus(await _requestPermission()));
      }, const LocationPermissionFailure());

  @override
  Future<Result<bool>> isLocationServiceEnabled() =>
      _guard('isLocationServiceEnabled', () async {
        return Success(await _isLocationServiceEnabled());
      }, const LocationFailure());

  @override
  Future<Result<LocationFix>> getCurrentLocation() =>
      _guard('getCurrentLocation', () async {
        final permission = _mapStatus(await _checkPermission());
        if (permission != LocationPermissionStatus.granted) {
          return const FailureResult(LocationPermissionFailure());
        }
        if (!await _isLocationServiceEnabled()) {
          return const FailureResult(LocationFailure());
        }
        final position = await _getCurrentPosition(
          locationSettings: _locationSettings(timeLimit: AppDurations.s12),
        );
        return Success(_toFix(position));
      }, const LocationFailure());

  @override
  Stream<Result<LocationFix>> watchLocation() async* {
    var reconnects = LocationConstants.initialReconnectAttempt;
    while (true) {
      try {
        final enabled = await _isLocationServiceEnabled();
        if (!enabled) {
          yield const FailureResult(LocationFailure());
          return;
        }
      } on Failure catch (failure) {
        yield FailureResult(failure);
        return;
      } on Object catch (error, stackTrace) {
        logger.error(
          'LocationService: watchLocation failed',
          error: error,
          stackTrace: stackTrace,
        );
        yield const FailureResult(LocationFailure());
        return;
      }

      var converted = false;
      try {
        await for (final position
            in _getPositionStream(
              locationSettings: _locationSettings(
                distanceFilter: LocationConstants.distanceFilterMeters,
              ),
            ).handleError((Object error, StackTrace stackTrace) {
              if (error is Failure) throw error;
              logger.error(
                'LocationService: watchLocation failed',
                error: error,
                stackTrace: stackTrace,
              );
              converted = true;
              throw const LocationFailure();
            })) {
          yield Success(_toFix(position));
        }
        return;
      } on Failure catch (failure) {
        if (!converted ||
            reconnects >= LocationConstants.maxWatchReconnectAttempts) {
          yield FailureResult(failure);
          return;
        }
        await Future<void>.delayed(_watchReconnectDelays[reconnects]);
        reconnects++;
      } on Object catch (error, stackTrace) {
        logger.error(
          'LocationService: watchLocation failed',
          error: error,
          stackTrace: stackTrace,
        );
        if (reconnects >= LocationConstants.maxWatchReconnectAttempts) {
          yield const FailureResult(LocationFailure());
          return;
        }
        await Future<void>.delayed(_watchReconnectDelays[reconnects]);
        reconnects++;
      }
    }
  }

  Future<Result<T>> _guard<T>(
    String operation,
    Future<Result<T>> Function() action,
    Failure fallbackFailure,
  ) async {
    try {
      return await action();
    } on Failure catch (failure) {
      return FailureResult(failure);
    } on Object catch (error, stackTrace) {
      logger.error(
        'LocationService: $operation failed',
        error: error,
        stackTrace: stackTrace,
      );
      return FailureResult(fallbackFailure);
    }
  }

  // Use LocationManager on Android so Google Play Services never surfaces the
  // "improve location accuracy" system dialog over the app's own UI states.
  LocationSettings _locationSettings({
    int distanceFilter = LocationConstants.defaultDistanceFilterMeters,
    Duration? timeLimit,
  }) {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return AndroidSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: distanceFilter,
        timeLimit: timeLimit,
        forceLocationManager: true,
      );
    }

    return LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: distanceFilter,
      timeLimit: timeLimit,
    );
  }

  LocationPermissionStatus _mapStatus(LocationPermission status) =>
      switch (status) {
        LocationPermission.always ||
        LocationPermission.whileInUse => LocationPermissionStatus.granted,
        LocationPermission.deniedForever =>
          LocationPermissionStatus.permanentlyDenied,
        LocationPermission.denied ||
        LocationPermission.unableToDetermine => LocationPermissionStatus.denied,
      };

  LocationFix _toFix(Position position) => LocationFix(
    latitude: position.latitude,
    longitude: position.longitude,
    heading: position.hasHeading ? position.heading : null,
    takenAt: position.timestamp,
  );
}

import 'dart:async';

import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_constants.dart';
import 'package:sana/core/services/location/location_fix.dart';
import 'package:sana/core/services/location/location_platform.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/core/utils/logging/app_logger.dart';

class LocationServiceImpl implements LocationService {
  const LocationServiceImpl({required this.logger, required this.platform});

  final AppLogger logger;
  final LocationPlatform platform;

  static const List<Duration> _watchReconnectDelays = <Duration>[
    AppDurations.ms500,
    AppDurations.ms800,
    AppDurations.ms1400,
  ];

  @override
  Future<Result<LocationPermissionStatus>> checkPermission() async {
    try {
      return Success(await platform.hasPermission());
    } on Failure catch (failure) {
      return FailureResult(failure);
    } on Object catch (error, stackTrace) {
      logger.error(
        'LocationService: checkPermission failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult(LocationPermissionFailure());
    }
  }

  @override
  Future<Result<LocationPermissionStatus>> requestPermission() async {
    try {
      return Success(await platform.requestPermission());
    } on Failure catch (failure) {
      return FailureResult(failure);
    } on Object catch (error, stackTrace) {
      logger.error(
        'LocationService: requestPermission failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult(LocationPermissionFailure());
    }
  }

  @override
  Future<Result<bool>> isLocationServiceEnabled() async {
    try {
      return Success(await platform.isLocationServiceEnabled());
    } on Failure catch (failure) {
      return FailureResult(failure);
    } on Object catch (error, stackTrace) {
      logger.error(
        'LocationService: isLocationServiceEnabled failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult(LocationFailure());
    }
  }

  @override
  Future<Result<LocationFix>> getCurrentLocation() async {
    try {
      final permission = await platform.hasPermission();
      if (permission != LocationPermissionStatus.granted) {
        return const FailureResult(LocationPermissionFailure());
      }
      return Success(await platform.getCurrentPosition());
    } on Failure catch (failure) {
      return FailureResult(failure);
    } on Object catch (error, stackTrace) {
      logger.error(
        'LocationService: getCurrentLocation failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult(LocationFailure());
    }
  }

  @override
  Stream<Result<LocationFix>> watchLocation() async* {
    var reconnects = 0;
    while (true) {
      var converted = false;
      try {
        await for (final fix in platform.watchPosition().handleError((
          Object error,
          StackTrace stackTrace,
        ) {
          if (error is Failure) throw error;
          logger.error(
            'LocationService: watchLocation failed',
            error: error,
            stackTrace: stackTrace,
          );
          converted = true;
          throw const LocationFailure();
        })) {
          yield Success(fix);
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

  @override
  Future<Result<void>> openAppSettings() async {
    try {
      final opened = await platform.openAppSettings();
      if (!opened) {
        return const FailureResult(LocationPermissionFailure());
      }
      return const Success(null);
    } on Failure catch (failure) {
      return FailureResult(failure);
    } on Object catch (error, stackTrace) {
      logger.error(
        'LocationService: openAppSettings failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult(LocationPermissionFailure());
    }
  }

  @override
  Future<Result<void>> openLocationSettings() async {
    try {
      final opened = await platform.openLocationSettings();
      if (!opened) {
        return const FailureResult(LocationFailure());
      }
      return const Success(null);
    } on Failure catch (failure) {
      return FailureResult(failure);
    } on Object catch (error, stackTrace) {
      logger.error(
        'LocationService: openLocationSettings failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult(LocationFailure());
    }
  }
}

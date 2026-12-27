import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/qibla/domain/entities/compass_sensor_data.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';
import 'package:sana/features/qibla/domain/repositories/qibla_repository.dart';
import 'package:sana/features/qibla/domain/utils/qibla_calculator.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_state.dart';

class QiblaCubit extends Cubit<QiblaState> with WidgetsBindingObserver {
  QiblaCubit({required this.repository, AppLogger? logger})
    : _logger = logger ?? AppLogger(),
      super(const QiblaInitial()) {
    WidgetsBinding.instance.addObserver(this);
  }

  final QiblaRepository repository;
  final AppLogger _logger;

  StreamSubscription<Result<CompassSensorData>>? _compassSubscription;
  StreamSubscription<Result<QiblaLocation>>? _locationSubscription;
  bool _isRecalculating = false;

  Future<void> initialize() async {
    if (isClosed) return;
    emit(const QiblaLoading());

    final sensorResult = await repository.hasCompassSensor();
    if (isClosed) return;

    switch (sensorResult) {
      case Success(value: final hasSensor):
        if (!hasSensor) {
          emit(const QiblaUnsupported());
          return;
        }
      case FailureResult(:final failure):
        emit(QiblaUnsupported(failure));
        return;
    }

    final permissionResult = await repository.checkLocationPermission();
    if (isClosed) return;

    switch (permissionResult) {
      case Success(value: final status):
        if (status == LocationPermissionStatus.granted) {
          await startTracking();
        } else if (status == LocationPermissionStatus.permanentlyDenied) {
          emit(const QiblaDenied());
        } else {
          emit(const QiblaPermission());
        }
      case FailureResult():
        emit(const QiblaPermission());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(recheckOnResume());
      return;
    }
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      unawaited(_cancelSubscriptions());
    }
  }

  Future<void> recheckOnResume() async {
    if (isClosed) return;
    if (state is QiblaInitial || state is QiblaUnsupported) return;

    final result = await repository.checkLocationPermission();
    if (isClosed) return;

    final status = switch (result) {
      Success(value: final status) => status,
      FailureResult() => null,
    };
    final current = state;

    if (status == null) {
      // The check failed; keep the screen but revive tracking if shown.
      if (current is QiblaCompass) await _resumeTracking();
      return;
    }

    switch (status) {
      case LocationPermissionStatus.denied:
        // Never pull the user back from the denied guidance (or the rationale
        // they are already reading) into the same permission screen; the
        // system stops showing its dialog after two denials.
        if (current is! QiblaPermission &&
            current is! QiblaDenied &&
            current is! QiblaLoading) {
          emit(const QiblaPermission());
        }
      case LocationPermissionStatus.permanentlyDenied:
        if (current is! QiblaDenied) emit(const QiblaDenied());
      case LocationPermissionStatus.granted:
        if (current is QiblaCompass) {
          final isLocationDisabled = await _isLocationServiceDisabled();
          if (isClosed) return;
          if (isLocationDisabled) {
            await _showLocationUnavailable();
            return;
          }
          await _resumeTracking();
        } else if (current is! QiblaLoading) {
          await startTracking();
        }
    }
  }

  Future<bool> _isLocationServiceDisabled() async {
    final result = await repository.isLocationServiceEnabled();
    return switch (result) {
      Success(value: final enabled) => !enabled,
      FailureResult() => false,
    };
  }

  Future<void> _showLocationUnavailable() async {
    await _cancelSubscriptions();
    if (isClosed) return;
    emit(const QiblaFailed());
  }

  // Reattaches the compass and location streams after the app returns from
  // the background without recomputing the qibla or re-requesting the current
  // position, which would surface the system location dialog and reset the
  // screen to loading.
  Future<void> _resumeTracking() async {
    await _cancelSubscriptions();
    if (isClosed || state is! QiblaCompass) return;
    _listenToSensors();
    _listenToLocationUpdates();
  }

  Future<void> requestPermission() async {
    if (isClosed) return;

    emit(const QiblaLoading());

    final result = await repository.requestLocationPermission();
    if (isClosed) return;

    switch (result) {
      case Success(value: final status):
        if (status == LocationPermissionStatus.granted) {
          await startTracking();
        } else {
          emit(const QiblaDenied());
        }
      case FailureResult(:final failure):
        emit(QiblaDenied(failure));
    }
  }

  Future<void> startTracking() async {
    if (isClosed) return;

    emit(const QiblaLoading());

    await _cancelSubscriptions();
    if (isClosed) return;

    final result = await repository.calculateQiblaDirection();
    if (isClosed) return;

    switch (result) {
      case Success(value: final qibla):
        emit(QiblaCompass(entity: qibla));
        _listenToSensors();
        _listenToLocationUpdates();
      case FailureResult(:final failure):
        emit(QiblaFailed(failure));
    }
  }

  void _listenToSensors() {
    _compassSubscription = repository.getCompassStream().listen(
      (result) {
        if (isClosed) return;
        final sensorData = switch (result) {
          Success(:final value) => value,
          FailureResult() => null,
        };
        if (sensorData == null) return;

        final currentState = state;
        if (currentState is! QiblaCompass) return;

        emit(
          QiblaCompass(
            entity: currentState.entity.copyWith(
              phoneHeading: sensorData.heading,
              tilt: sensorData.tilt,
              isLowAccuracy: sensorData.isLowAccuracy,
            ),
          ),
        );
      },
      onError: (Object error, StackTrace stackTrace) =>
          _handleStreamError('compass', error, stackTrace),
    );
  }

  void _listenToLocationUpdates() {
    _locationSubscription = repository.getLocationStream().listen(
      (result) async {
        if (isClosed) return;
        if (result is FailureResult) return;
        if (_isRecalculating) return;

        _isRecalculating = true;
        try {
          // Compute bearing directly from the streamed coordinates instead of
          // triggering a new one-shot GPS request.
          final qiblaLocation = (result as Success<QiblaLocation>).value;
          final bearing = QiblaCalculator.calculateBearing(
            latitude: qiblaLocation.latitude,
            longitude: qiblaLocation.longitude,
          );
          if (isClosed) return;

          final currentState = state;
          if (currentState is! QiblaCompass) return;
          final current = currentState.entity;
          emit(
            QiblaCompass(
              entity: current.copyWith(
                direction: bearing,
                location: qiblaLocation,
              ),
            ),
          );
        } finally {
          _isRecalculating = false;
        }
      },
      onError: (Object error, StackTrace stackTrace) =>
          _handleStreamError('location', error, stackTrace),
    );
  }

  void _handleStreamError(String source, Object error, StackTrace stackTrace) {
    if (error is Failure) return;
    _logger.error(
      'QiblaCubit: $source stream failed',
      error: error,
      stackTrace: stackTrace,
    );
  }

  Future<void> openAppSettings() =>
      _openSettings(repository.openAppSettings, 'openAppSettings');

  Future<void> openLocationSettings() =>
      _openSettings(repository.openLocationSettings, 'openLocationSettings');

  Future<void> _openSettings(
    Future<Result<void>> Function() action,
    String label,
  ) async {
    if (isClosed) return;
    final result = await action();
    if (result case FailureResult(:final failure)) {
      _logger.error('QiblaCubit: $label failed', error: failure.code);
    }
  }

  Future<void> _cancelSubscriptions() async {
    final compass = _compassSubscription;
    final location = _locationSubscription;
    _compassSubscription = null;
    _locationSubscription = null;
    await compass?.cancel();
    await location?.cancel();
  }

  @override
  Future<void> close() async {
    WidgetsBinding.instance.removeObserver(this);
    await _cancelSubscriptions();
    return super.close();
  }
}

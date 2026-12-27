import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_durations.dart';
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
  QiblaCubit({
    required this.repository,
    AppLogger? logger,
    this.backgroundCancelDelay = AppDurations.s3,
  }) : _logger = logger ?? AppLogger(),
       super(const QiblaInitial()) {
    WidgetsBinding.instance.addObserver(this);
  }

  final QiblaRepository repository;
  final AppLogger _logger;

  /// How long the app must stay backgrounded before the sensor and location
  /// subscriptions are cancelled. A shorter backgrounding (notification
  /// shade pulled and dismissed right away) leaves them untouched.
  final Duration backgroundCancelDelay;

  StreamSubscription<Result<CompassSensorData>>? _compassSubscription;
  StreamSubscription<Result<QiblaLocation>>? _locationSubscription;
  bool _isRecalculating = false;
  Timer? _backgroundCancelTimer;
  Future<void>? _pendingCancel;
  Future<void>? _attachFuture;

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
      _backgroundCancelTimer?.cancel();
      _backgroundCancelTimer = null;
      unawaited(recheckOnResume());
      return;
    }
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _backgroundCancelTimer?.cancel();
      _backgroundCancelTimer = Timer(backgroundCancelDelay, () {
        _backgroundCancelTimer = null;
        if (isClosed) return;
        unawaited(_cancelSubscriptions());
      });
    }
  }

  Future<void> recheckOnResume() async {
    _backgroundCancelTimer?.cancel();
    _backgroundCancelTimer = null;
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
        if (current is QiblaCompass) {
          await _cancelSubscriptions();
          if (isClosed) return;
        }
        final afterPermissionCancel = state;
        if (afterPermissionCancel is! QiblaPermission &&
            afterPermissionCancel is! QiblaDenied &&
            afterPermissionCancel is! QiblaLoading) {
          emit(const QiblaPermission());
        }
      case LocationPermissionStatus.permanentlyDenied:
        if (current is QiblaCompass) {
          await _cancelSubscriptions();
          if (isClosed) return;
        }
        final afterDeniedCancel = state;
        if (afterDeniedCancel is! QiblaDenied) emit(const QiblaDenied());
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
  // screen to loading. When the backgrounding was too short to cancel the
  // subscriptions they are still active and nothing needs re-attaching.
  Future<void> _resumeTracking() async {
    if (_compassSubscription != null && _locationSubscription != null) {
      return;
    }
    await _attachSubscriptions();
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
        await _attachSubscriptions();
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

  Future<void> _cancelSubscriptions() {
    final future = _cancelSubscriptionsNow();
    _pendingCancel = future;
    return future;
  }

  Future<void> _attachSubscriptions() {
    final running = _attachFuture;
    if (running != null) return running;
    final future = _attachSubscriptionsNow();
    _attachFuture = future;
    return future;
  }

  Future<void> _attachSubscriptionsNow() async {
    try {
      // Wait for any in-flight cancel before listening again, so the new
      // subscriptions are never dropped by a late platform teardown. The
      // cancel itself is timeout-bounded, so this cannot wait forever.
      await _pendingCancel;
      await _cancelSubscriptions();
      if (isClosed || state is! QiblaCompass) return;
      _listenToSensors();
      _listenToLocationUpdates();
    } finally {
      _attachFuture = null;
    }
  }

  Future<void> _cancelSubscriptionsNow() async {
    final compass = _compassSubscription;
    final location = _locationSubscription;
    _compassSubscription = null;
    _locationSubscription = null;
    await _cancelSubscription(compass);
    await _cancelSubscription(location);
  }

  Future<void> _cancelSubscription<T>(
    StreamSubscription<T>? subscription,
  ) async {
    if (subscription == null) return;
    try {
      await subscription.cancel().timeout(AppDurations.s2);
    } on TimeoutException catch (error, stackTrace) {
      _logger.warning(
        'QiblaCubit: subscription cancel timed out',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> close() async {
    _backgroundCancelTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    await _cancelSubscriptions();
    return super.close();
  }
}

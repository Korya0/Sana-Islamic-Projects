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
    if (state is QiblaInitial ||
        state is QiblaPermission ||
        state is QiblaLoading ||
        state is QiblaUnsupported) {
      return;
    }

    final result = await repository.checkLocationPermission();
    if (isClosed) return;

    final isGranted = switch (result) {
      Success(value: final status) =>
        status == LocationPermissionStatus.granted,
      FailureResult() => false,
    };

    if (isGranted) {
      await startTracking();
      return;
    }

    if (state is! QiblaDenied) {
      emit(const QiblaDenied());
    }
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
      onError: (Object error, StackTrace stackTrace) {
        if (error is Failure) return;
        _logger.error(
          'QiblaCubit: compass stream failed',
          error: error,
          stackTrace: stackTrace,
        );
      },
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
          final qiblaResult = await repository.calculateQiblaDirection();
          if (isClosed) return;

          final currentState = state;
          if (currentState is! QiblaCompass) return;
          if (qiblaResult case Success(value: final newQibla)) {
            final current = currentState.entity;
            emit(
              QiblaCompass(
                entity: newQibla.copyWith(
                  phoneHeading: current.phoneHeading,
                  tilt: current.tilt,
                  isLowAccuracy: current.isLowAccuracy,
                ),
              ),
            );
          }
        } finally {
          _isRecalculating = false;
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        if (error is Failure) return;
        _logger.error(
          'QiblaCubit: location stream failed',
          error: error,
          stackTrace: stackTrace,
        );
      },
    );
  }

  Future<void> openAppSettings() async {
    if (isClosed) return;
    final result = await repository.openAppSettings();
    if (result case FailureResult(:final failure)) {
      _logger.error('QiblaCubit: openAppSettings failed', error: failure.code);
    }
  }

  Future<void> openLocationSettings() async {
    if (isClosed) return;
    final result = await repository.openLocationSettings();
    if (result case FailureResult(:final failure)) {
      _logger.error(
        'QiblaCubit: openLocationSettings failed',
        error: failure.code,
      );
    }
  }

  Future<void> _cancelSubscriptions() async {
    await _compassSubscription?.cancel();
    _compassSubscription = null;
    await _locationSubscription?.cancel();
    _locationSubscription = null;
  }

  @override
  Future<void> close() async {
    WidgetsBinding.instance.removeObserver(this);
    await _cancelSubscriptions();
    return super.close();
  }
}

import 'dart:async';
import 'dart:math' as math;

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/utils/helpers/angle_utils.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/qibla/data/constants/qibla_data_constants.dart';
import 'package:sana/features/qibla/data/data_sources/compass_local_data_source.dart';
import 'package:sana/features/qibla/domain/constants/qibla_tolerances.dart';
import 'package:sana/features/qibla/domain/entities/compass_sensor_data.dart';
import 'package:sensors_plus/sensors_plus.dart';

class CompassLocalDataSourceImpl implements CompassLocalDataSource {
  CompassLocalDataSourceImpl({
    this._magnetometerStream,
    this._accelerometerStream,
    this._gyroscopeStream,
    AppLogger? logger, // ignore: prefer_initializing_formals
    this.hasCompassSensorTimeout = AppDurations.ms600,
  }) : _logger = logger; // ignore: prefer_initializing_formals

  final Stream<MagnetometerEvent>? _magnetometerStream;
  final Stream<AccelerometerEvent>? _accelerometerStream;
  final Stream<GyroscopeEvent>? _gyroscopeStream;
  final AppLogger? _logger;
  final Duration hasCompassSensorTimeout;

  @override
  Future<bool> hasCompassSensor() async {
    try {
      final magStream = _magnetometerStream ?? magnetometerEventStream();
      await magStream.first.timeout(hasCompassSensorTimeout);
      return true;
    } on TimeoutException catch (error, stackTrace) {
      // Missing magnetometer / timeout is expected on some devices (e.g. web),
      // not an unexpected crash worth logging as an error.
      _logger?.warning(
        'CompassLocalDataSource: hasCompassSensor timed out',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    } on Object catch (error, stackTrace) {
      _logger?.error(
        'CompassLocalDataSource: hasCompassSensor failed',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  double _headingFrom(double y, double x) =>
      AngleUtils.normalize(math.atan2(y, x) * AngleUtils.radToDeg);

  @override
  Stream<CompassSensorData> onCompassChanged() {
    late StreamController<CompassSensorData> controller;
    StreamSubscription<AccelerometerEvent>? accSub;
    StreamSubscription<MagnetometerEvent>? magSub;
    StreamSubscription<GyroscopeEvent>? gyroSub;

    double accX = AppConstants.zero;
    double accY = AppConstants.zero;
    double accZ = QiblaDataConstants.standardGravityMetersPerSecondSquared;
    double smoothedHeading = AppConstants.zero;
    double lastTilt = AppConstants.zero;
    bool lastIsLowAccuracy = false;
    bool hasInitialized = false;
    bool hasGyroData = false;
    DateTime? lastGyroTimestamp;
    DateTime? lastEmitTimestamp;

    void emitReading() {
      if (controller.isClosed) return;
      controller.add(
        CompassSensorData(
          heading: smoothedHeading,
          tilt: lastTilt,
          isLowAccuracy: lastIsLowAccuracy,
        ),
      );
    }

    void updateFromGyro(GyroscopeEvent gyro) {
      final previousTimestamp = lastGyroTimestamp;
      lastGyroTimestamp = gyro.timestamp;
      if (!hasInitialized || previousTimestamp == null) {
        return;
      }
      final dt =
          gyro.timestamp.difference(previousTimestamp).inMicroseconds /
          Duration.microsecondsPerSecond;
      if (dt <= AppConstants.zero ||
          dt > QiblaDataConstants.maximumGyroscopeDeltaSeconds) {
        return;
      }
      // Integrate only when the device is reasonably flat; otherwise tilt
      // compensation on magnetometer updates drives the heading.
      if (lastTilt >= QiblaTolerances.tiltDegrees) {
        return;
      }
      hasGyroData = true;
      final deltaDegrees = -gyro.z * dt * AngleUtils.radToDeg;
      smoothedHeading = AngleUtils.normalize(smoothedHeading + deltaDegrees);

      // Throttle emitted gyroscope readings to avoid rebuilding at high sensor
      // rates (50-200 Hz). Use gyro.timestamp to stay deterministic in tests.
      final now = gyro.timestamp;
      if (lastEmitTimestamp != null &&
          now.difference(lastEmitTimestamp!) < AppDurations.ms33) {
        return;
      }
      lastEmitTimestamp = now;
      emitReading();
    }

    void updateHeading(MagnetometerEvent mag) {
      final accNorm = math.sqrt(accX * accX + accY * accY + accZ * accZ);
      final tilt = accNorm > QiblaDataConstants.minimumAccelerationNorm
          ? (math.acos(
                  (accZ.abs() / accNorm).clamp(
                    AppConstants.zero,
                    AppConstants.one,
                  ),
                ) *
                AngleUtils.radToDeg)
          : AppConstants.zero;

      final magStrength = math.sqrt(
        mag.x * mag.x + mag.y * mag.y + mag.z * mag.z,
      );
      final isLowAccuracy =
          magStrength <
              QiblaDataConstants.minimumMagneticFieldStrengthMicroteslas ||
          magStrength >
              QiblaDataConstants.maximumMagneticFieldStrengthMicroteslas;

      final double rawHeading;
      if (tilt < QiblaTolerances.tiltDegrees) {
        rawHeading = _headingFrom(-mag.x, mag.y);
      } else {
        final pitch = math.atan2(-accX, math.sqrt(accY * accY + accZ * accZ));
        final roll = math.atan2(accY, accZ);

        final bx =
            mag.x * math.cos(pitch) +
            mag.y * math.sin(pitch) * math.sin(roll) +
            mag.z * math.sin(pitch) * math.cos(roll);
        final by = mag.y * math.cos(roll) - mag.z * math.sin(roll);

        rawHeading = _headingFrom(-by, bx);
      }

      lastTilt = tilt;
      lastIsLowAccuracy = isLowAccuracy;

      if (!hasInitialized) {
        smoothedHeading = rawHeading;
        hasInitialized = true;
      } else {
        final diff = AngleUtils.shortestTurn(rawHeading - smoothedHeading);
        final correctionFactor = hasGyroData
            ? (AppConstants.one - QiblaDataConstants.gyroscopeFusionFactor)
            : QiblaDataConstants.headingSmoothingFactor;
        smoothedHeading = AngleUtils.normalize(
          smoothedHeading + diff * correctionFactor,
        );
      }

      emitReading();
    }

    controller = StreamController<CompassSensorData>(
      onListen: () {
        final accStream = _accelerometerStream ?? accelerometerEventStream();
        final gyroStream = _gyroscopeStream ?? gyroscopeEventStream();
        final magStream = _magnetometerStream ?? magnetometerEventStream();

        accSub = accStream.listen(
          (event) {
            accX = event.x;
            accY = event.y;
            accZ = event.z;
          },
          onError: (Object error, StackTrace stackTrace) => _logger?.warning(
            'CompassLocalDataSource: accelerometer stream failed',
            error: error,
            stackTrace: stackTrace,
          ),
        );

        gyroSub = gyroStream.listen(
          updateFromGyro,
          onError: (Object error, StackTrace stackTrace) => _logger?.warning(
            'CompassLocalDataSource: gyroscope stream failed',
            error: error,
            stackTrace: stackTrace,
          ),
        );

        magSub = magStream.listen(
          updateHeading,
          onError: (Object error, StackTrace stackTrace) {
            if (!controller.isClosed) {
              controller.addError(error, stackTrace);
            }
          },
        );
      },
      onCancel: () async {
        await accSub?.cancel();
        await gyroSub?.cancel();
        await magSub?.cancel();
      },
    );

    return controller.stream;
  }
}

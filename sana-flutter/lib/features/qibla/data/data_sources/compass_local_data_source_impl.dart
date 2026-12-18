import 'dart:async';
import 'dart:math' as math;

import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/utils/angle_utils.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/qibla/data/constants/qibla_data_constants.dart';
import 'package:sana/features/qibla/data/data_sources/compass_local_data_source.dart';
import 'package:sana/features/qibla/domain/constants/qibla_tolerances.dart';
import 'package:sana/features/qibla/domain/entities/compass_sensor_data.dart';
import 'package:sensors_plus/sensors_plus.dart';

class CompassLocalDataSourceImpl implements CompassLocalDataSource {
  CompassLocalDataSourceImpl({
    Stream<MagnetometerEvent>? magnetometerStream,
    Stream<AccelerometerEvent>? accelerometerStream,
    AppLogger? logger,
    this.hasCompassSensorTimeout = AppDurations.ms600,
  }) : _magnetometerStream = magnetometerStream ?? magnetometerEventStream(),
       _accelerometerStream = accelerometerStream ?? accelerometerEventStream(),
       _logger = logger ?? AppLogger();

  final Stream<MagnetometerEvent> _magnetometerStream;
  final Stream<AccelerometerEvent> _accelerometerStream;
  final AppLogger _logger;
  final Duration hasCompassSensorTimeout;

  @override
  Future<bool> hasCompassSensor() async {
    try {
      await _magnetometerStream.first.timeout(hasCompassSensorTimeout);
      return true;
    } on Object catch (error, stackTrace) {
      _logger.error(
        'CompassLocalDataSource: hasCompassSensor failed',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  @override
  Stream<CompassSensorData> onCompassChanged() {
    late StreamController<CompassSensorData> controller;
    StreamSubscription<AccelerometerEvent>? accSub;
    StreamSubscription<MagnetometerEvent>? magSub;

    double accX = 0;
    double accY = 0;
    double accZ = QiblaDataConstants.defaultGravityZ;
    double smoothedHeading = 0.0;
    bool hasInitialized = false;

    void updateHeading(MagnetometerEvent mag) {
      final accNorm = math.sqrt(accX * accX + accY * accY + accZ * accZ);
      final tilt = accNorm > QiblaDataConstants.accNormThreshold
          ? (math.acos((accZ.abs() / accNorm).clamp(0.0, 1.0)) *
                QiblaDataConstants.radToDeg)
          : 0.0;

      final magStrength = math.sqrt(
        mag.x * mag.x + mag.y * mag.y + mag.z * mag.z,
      );
      final isLowAccuracy =
          magStrength < QiblaDataConstants.magStrengthMin15uT ||
          magStrength > QiblaDataConstants.magStrengthMax95uT;

      final double rawHeading;
      if (tilt < QiblaTolerances.tiltDegrees) {
        final angle = math.atan2(-mag.x, mag.y) * QiblaDataConstants.radToDeg;
        rawHeading = AngleUtils.normalize(angle);
      } else {
        final pitch = math.atan2(-accX, math.sqrt(accY * accY + accZ * accZ));
        final roll = math.atan2(accY, accZ);

        final bx =
            mag.x * math.cos(pitch) +
            mag.y * math.sin(pitch) * math.sin(roll) +
            mag.z * math.sin(pitch) * math.cos(roll);
        final by = mag.y * math.cos(roll) - mag.z * math.sin(roll);

        final angle = math.atan2(-by, bx) * QiblaDataConstants.radToDeg;
        rawHeading = AngleUtils.normalize(angle);
      }

      if (!hasInitialized) {
        smoothedHeading = rawHeading;
        hasInitialized = true;
      } else {
        final diff = AngleUtils.shortestTurn(rawHeading - smoothedHeading);
        smoothedHeading = AngleUtils.normalize(
          smoothedHeading + diff * QiblaDataConstants.headingSmoothing025,
        );
      }

      controller.add(
        CompassSensorData(
          heading: smoothedHeading,
          tilt: tilt,
          isLowAccuracy: isLowAccuracy,
        ),
      );
    }

    controller = StreamController<CompassSensorData>(
      onListen: () {
        accSub = _accelerometerStream.listen((event) {
          accX = event.x;
          accY = event.y;
          accZ = event.z;
        }, onError: (_) {});

        magSub = _magnetometerStream.listen(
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
        await magSub?.cancel();
      },
    );

    return controller.stream;
  }
}

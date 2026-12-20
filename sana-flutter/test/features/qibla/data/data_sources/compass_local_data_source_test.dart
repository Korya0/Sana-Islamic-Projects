import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/utils/angle_utils.dart';
import 'package:sana/features/qibla/data/data_sources/compass_local_data_source_impl.dart';
import 'package:sana/features/qibla/domain/entities/compass_sensor_data.dart';
import 'package:sensors_plus/sensors_plus.dart';

MagnetometerEvent _magnetometerForHeading(double degrees) {
  final radians = degrees * AngleUtils.degToRad;
  return MagnetometerEvent(
    -math.sin(radians) * 40,
    math.cos(radians) * 40,
    0,
    DateTime(2026),
  );
}

void main() {
  late StreamController<MagnetometerEvent> magnetometer;
  late StreamController<AccelerometerEvent> accelerometer;
  late CompassLocalDataSourceImpl dataSource;

  setUp(() {
    magnetometer = StreamController<MagnetometerEvent>.broadcast();
    accelerometer = StreamController<AccelerometerEvent>.broadcast();
    dataSource = CompassLocalDataSourceImpl(
      magnetometerStream: magnetometer.stream,
      accelerometerStream: accelerometer.stream,
      hasCompassSensorTimeout: const Duration(milliseconds: 20),
    );
  });

  tearDown(() async {
    await magnetometer.close();
    await accelerometer.close();
  });

  Future<CompassSensorData> firstReading({
    required MagnetometerEvent magnetic,
    required AccelerometerEvent acceleration,
  }) {
    final future = dataSource.onCompassChanged().first;
    accelerometer.add(acceleration);
    magnetometer.add(magnetic);
    return future;
  }

  group('hasCompassSensor', () {
    test('returns true when the magnetometer emits', () async {
      final future = dataSource.hasCompassSensor();
      magnetometer.add(MagnetometerEvent(0, 40, 0, DateTime(2026)));

      expect(await future, isTrue);
    });

    test('returns false on timeout', () async {
      expect(await dataSource.hasCompassSensor(), isFalse);
    });
  });

  group('onCompassChanged', () {
    test('flags low accuracy when magnetic strength is abnormal', () async {
      final data = await firstReading(
        magnetic: MagnetometerEvent(1, 1, 1, DateTime(2026)),
        acceleration: AccelerometerEvent(0, 0, 9.8, DateTime(2026)),
      );

      expect(data.isLowAccuracy, isTrue);
    });

    test('flags low accuracy when the magnetic field is too strong', () async {
      final data = await firstReading(
        magnetic: MagnetometerEvent(100, 0, 0, DateTime(2026)),
        acceleration: AccelerometerEvent(0, 0, 9.8, DateTime(2026)),
      );

      expect(data.isLowAccuracy, isTrue);
    });

    test('computes the flat heading from the magnetometer', () async {
      final data = await firstReading(
        magnetic: _magnetometerForHeading(90),
        acceleration: AccelerometerEvent(0, 0, 9.8, DateTime(2026)),
      );

      expect(data.heading, closeTo(90, 0.001));
      expect(data.tilt, closeTo(0, 0.001));
      expect(data.isLowAccuracy, isFalse);
    });

    test('reports the tilt angle from the accelerometer', () async {
      final data = await firstReading(
        magnetic: MagnetometerEvent(0, 40, 0, DateTime(2026)),
        acceleration: AccelerometerEvent(9.8, 0, 0, DateTime(2026)),
      );

      expect(data.tilt, closeTo(90, 0.001));
    });

    test(
      'uses the tilt-compensated heading when the phone is not flat',
      () async {
        final data = await firstReading(
          magnetic: MagnetometerEvent(0, 10, 0, DateTime(2026)),
          acceleration: AccelerometerEvent(9.8, 0, 0, DateTime(2026)),
        );

        // Standing upright (pitch -90): atan2(-by, bx) = atan2(-10, 0) = -90.
        expect(data.heading, closeTo(270, 0.001));
      },
    );

    test('smooths heading changes toward the raw reading', () async {
      final readings = dataSource.onCompassChanged().take(2).toList();
      accelerometer.add(AccelerometerEvent(0, 0, 9.8, DateTime(2026)));
      magnetometer.add(_magnetometerForHeading(100));
      magnetometer.add(_magnetometerForHeading(0));

      final result = await readings;

      expect(result[0].heading, closeTo(100, 0.001));
      // 100 + shortestTurn(0 - 100) * 0.25
      expect(result[1].heading, closeTo(75, 0.001));
    });
  });
}

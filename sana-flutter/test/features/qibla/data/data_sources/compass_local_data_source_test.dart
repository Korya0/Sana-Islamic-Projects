import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/utils/helpers/angle_utils.dart';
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
  late StreamController<GyroscopeEvent> gyroscope;
  late CompassLocalDataSourceImpl dataSource;

  setUp(() {
    magnetometer = StreamController<MagnetometerEvent>.broadcast();
    accelerometer = StreamController<AccelerometerEvent>.broadcast();
    gyroscope = StreamController<GyroscopeEvent>.broadcast();
    dataSource = CompassLocalDataSourceImpl(
      magnetometerStream: magnetometer.stream,
      accelerometerStream: accelerometer.stream,
      gyroscopeStream: gyroscope.stream,
      hasCompassSensorTimeout: const Duration(milliseconds: 20),
    );
  });

  tearDown(() async {
    await magnetometer.close();
    await accelerometer.close();
    await gyroscope.close();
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

    test('fuses gyroscope rotation when active', () async {
      final readings = dataSource.onCompassChanged().take(3).toList();
      final t0 = DateTime(2026);
      final t1 = t0.add(const Duration(milliseconds: 100));

      accelerometer.add(AccelerometerEvent(0, 0, 9.8, t0));
      magnetometer.add(_magnetometerForHeading(100));
      await Future<void>.delayed(Duration.zero);
      // Prime the gyro timestamp, then rotate -1 rad/s around Z for 0.1s
      // => delta heading = +0.1 rad = +5.729578 deg.
      gyroscope.add(GyroscopeEvent(0, 0, -1.0, t0));
      gyroscope.add(GyroscopeEvent(0, 0, -1.0, t1));
      await Future<void>.delayed(Duration.zero);
      // Magnetometer spike at 0 should only nudge heading by 8% (1 - 0.92).
      magnetometer.add(_magnetometerForHeading(0));

      final result = await readings;
      final expectedAfterGyro = 100 + (0.1 * AngleUtils.radToDeg);
      final expectedAfterMag =
          expectedAfterGyro +
          AngleUtils.shortestTurn(0 - expectedAfterGyro) * 0.08;

      expect(result[0].heading, closeTo(100, 0.001));
      expect(result[1].heading, closeTo(expectedAfterGyro, 0.01));
      expect(result[2].heading, closeTo(expectedAfterMag, 0.01));
    });

    test('ignores gyroscope integration when phone is not flat', () async {
      final readings = dataSource.onCompassChanged().take(1).toList();
      final t0 = DateTime(2026);
      final t1 = t0.add(const Duration(milliseconds: 100));

      accelerometer.add(AccelerometerEvent(9.8, 0, 0, t0));
      magnetometer.add(MagnetometerEvent(0, 10, 0, t0));
      gyroscope.add(GyroscopeEvent(0, 0, -1.0, t0));
      gyroscope.add(GyroscopeEvent(0, 0, -1.0, t1));

      final result = await readings;

      expect(result.single.heading, closeTo(270, 0.001));
    });

    test('throttles gyroscope emissions within 33ms interval', () async {
      final emitted = <CompassSensorData>[];
      final sub = dataSource.onCompassChanged().listen(emitted.add);
      final t0 = DateTime(2026);

      accelerometer.add(AccelerometerEvent(0, 0, 9.8, t0));
      magnetometer.add(_magnetometerForHeading(100));
      await Future<void>.delayed(Duration.zero);

      // Prime gyro, then emit at +10ms (emits), +20ms (throttled), +50ms (emits).
      gyroscope.add(GyroscopeEvent(0, 0, -1.0, t0));
      gyroscope.add(
        GyroscopeEvent(0, 0, -1.0, t0.add(const Duration(milliseconds: 10))),
      );
      gyroscope.add(
        GyroscopeEvent(0, 0, -1.0, t0.add(const Duration(milliseconds: 20))),
      );
      gyroscope.add(
        GyroscopeEvent(0, 0, -1.0, t0.add(const Duration(milliseconds: 50))),
      );
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      // 1 initial mag reading + 2 gyro emits (+10ms and +50ms).
      expect(emitted.length, 3);
    });
  });
}

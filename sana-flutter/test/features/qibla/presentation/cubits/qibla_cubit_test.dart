import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/features/qibla/domain/entities/compass_sensor_data.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';
import 'package:sana/features/qibla/domain/repositories/qibla_repository.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_cubit.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_state.dart';

class _FakeQiblaRepository implements QiblaRepository {
  bool hasSensor = true;
  LocationPermissionStatus permissionStatus = LocationPermissionStatus.granted;
  LocationPermissionStatus requestPermissionResult =
      LocationPermissionStatus.granted;
  Result<QiblaEntity> calculateResult = const Success(
    QiblaEntity(
      direction: 136,
      location: QiblaLocation(latitude: 30.0444, longitude: 31.2357),
    ),
  );
  final compassController =
      StreamController<Result<CompassSensorData>>.broadcast();
  final locationController =
      StreamController<Result<QiblaLocation>>.broadcast();

  @override
  Future<Result<bool>> hasCompassSensor() async => Success(hasSensor);

  @override
  Future<Result<LocationPermissionStatus>> checkLocationPermission() async =>
      Success(permissionStatus);

  @override
  Future<Result<LocationPermissionStatus>> requestLocationPermission() async =>
      Success(requestPermissionResult);

  @override
  Future<Result<QiblaEntity>> calculateQiblaDirection() async =>
      calculateResult;

  @override
  Stream<Result<CompassSensorData>> getCompassStream() =>
      compassController.stream;

  @override
  Stream<Result<QiblaLocation>> getLocationStream() =>
      locationController.stream;

  @override
  Future<Result<void>> openAppSettings() async => const Success(null);

  @override
  Future<Result<void>> openLocationSettings() async => const Success(null);

  Future<void> dispose() async {
    await compassController.close();
    await locationController.close();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeQiblaRepository repository;
  late QiblaCubit cubit;

  setUp(() {
    repository = _FakeQiblaRepository();
    cubit = QiblaCubit(repository: repository);
  });

  tearDown(() async {
    await cubit.close();
    await repository.dispose();
  });

  test('initialize emits QiblaUnsupported when no compass sensor', () async {
    repository.hasSensor = false;

    await cubit.initialize();

    expect(cubit.state, isA<QiblaUnsupported>());
  });

  test('initialize emits QiblaPermission when permission is denied', () async {
    repository.permissionStatus = LocationPermissionStatus.denied;

    await cubit.initialize();

    expect(cubit.state, isA<QiblaPermission>());
  });

  test(
    'initialize emits QiblaDenied when permission is permanentlyDenied',
    () async {
      repository.permissionStatus = LocationPermissionStatus.permanentlyDenied;

      await cubit.initialize();

      expect(cubit.state, isA<QiblaDenied>());
    },
  );

  test(
    'initialize starts tracking and updates heading from compass stream',
    () async {
      await cubit.initialize();

      expect(cubit.state, isA<QiblaCompass>());
      expect(
        (cubit.state as QiblaCompass).guidanceKind,
        QiblaGuidanceKind.waitingForHeading,
      );

      repository.compassController.add(
        const Success(CompassSensorData(heading: 135, tilt: 5)),
      );
      await Future<void>.delayed(Duration.zero);

      final compass = cubit.state as QiblaCompass;
      expect(compass.entity.phoneHeading, 135);
      expect(compass.guidanceKind, QiblaGuidanceKind.facing);
      expect(compass.guidanceTone, QiblaGuidanceTone.success);
    },
  );

  test('startTracking emits QiblaFailed when location fails', () async {
    repository.calculateResult = const FailureResult(LocationFailure());

    await cubit.startTracking();

    expect(cubit.state, isA<QiblaFailed>());
  });

  test('didChangeAppLifecycleState pauses sensors on background', () async {
    await cubit.initialize();
    expect(repository.compassController.hasListener, isTrue);

    cubit.didChangeAppLifecycleState(AppLifecycleState.paused);
    await Future<void>.delayed(Duration.zero);

    expect(repository.compassController.hasListener, isFalse);
  });

  test('recheckOnResume restarts tracking when permission granted', () async {
    repository.permissionStatus = LocationPermissionStatus.permanentlyDenied;
    await cubit.initialize();
    expect(cubit.state, isA<QiblaDenied>());

    repository.permissionStatus = LocationPermissionStatus.granted;
    await cubit.recheckOnResume();

    expect(cubit.state, isA<QiblaCompass>());
  });
}

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/features/qibla/domain/entities/compass_sensor_data.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_cubit.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_state.dart';

import '../../../../helpers/fake_qibla_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeQiblaRepository repository;
  late QiblaCubit cubit;

  setUp(() {
    repository = FakeQiblaRepository();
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

  test('location stream update computes bearing from streamed location without re-requesting GPS', () async {
    await cubit.initialize();
    expect(cubit.state, isA<QiblaCompass>());
    expect(repository.calculateCalls, 1);

    repository.locationController.add(
      const Success(QiblaLocation(latitude: 21.4225, longitude: 39.8262)),
    );
    await Future<void>.delayed(Duration.zero);

    // لا يُعاد طلب GPS: يُحسب الاتجاه من الموقع المُرسل عبر الـ stream فقط.
    expect(repository.calculateCalls, 1);

    final compass = cubit.state as QiblaCompass;
    expect(compass.entity.location.latitude, 21.4225);
    expect(compass.entity.location.longitude, 39.8262);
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

  test(
    'recheckOnResume keeps the compass without recalculating or reloading',
    () async {
      await cubit.initialize();
      expect(cubit.state, isA<QiblaCompass>());
      expect(repository.calculateCalls, 1);

      final states = <QiblaState>[];
      final subscription = cubit.stream.listen(states.add);

      cubit.didChangeAppLifecycleState(AppLifecycleState.paused);
      await Future<void>.delayed(Duration.zero);
      expect(repository.compassController.hasListener, isFalse);

      await cubit.recheckOnResume();
      await subscription.cancel();

      expect(cubit.state, isA<QiblaCompass>());
      expect(repository.calculateCalls, 1);
      expect(states.whereType<QiblaLoading>(), isEmpty);
      expect(repository.compassController.hasListener, isTrue);
      expect(repository.locationController.hasListener, isTrue);
    },
  );

  test('recheckOnResume keeps compass readings flowing', () async {
    await cubit.initialize();

    cubit.didChangeAppLifecycleState(AppLifecycleState.paused);
    await Future<void>.delayed(Duration.zero);
    await cubit.recheckOnResume();

    repository.compassController.add(
      const Success(CompassSensorData(heading: 90, tilt: 2)),
    );
    await Future<void>.delayed(Duration.zero);

    expect((cubit.state as QiblaCompass).entity.phoneHeading, 90);
  });

  test(
    'recheckOnResume shows the location unavailable state when location is off',
    () async {
      await cubit.initialize();

      cubit.didChangeAppLifecycleState(AppLifecycleState.paused);
      await Future<void>.delayed(Duration.zero);

      repository.isLocationEnabled = false;
      await cubit.recheckOnResume();

      expect(cubit.state, isA<QiblaFailed>());
      expect(repository.compassController.hasListener, isFalse);
      expect(repository.calculateCalls, 1);
    },
  );

  test('recheckOnResume retries once location is enabled again', () async {
    await cubit.initialize();

    cubit.didChangeAppLifecycleState(AppLifecycleState.paused);
    await Future<void>.delayed(Duration.zero);
    repository.isLocationEnabled = false;
    await cubit.recheckOnResume();
    expect(cubit.state, isA<QiblaFailed>());

    repository.isLocationEnabled = true;
    await cubit.recheckOnResume();

    expect(cubit.state, isA<QiblaCompass>());
  });

  test(
    'recheckOnResume starts tracking from the permission screen when granted',
    () async {
      repository.permissionStatus = LocationPermissionStatus.denied;
      await cubit.initialize();
      expect(cubit.state, isA<QiblaPermission>());

      repository.permissionStatus = LocationPermissionStatus.granted;
      await cubit.recheckOnResume();

      expect(cubit.state, isA<QiblaCompass>());
    },
  );

  test('recheckOnResume keeps the denied guidance after a denial', () async {
    repository.permissionStatus = LocationPermissionStatus.denied;
    await cubit.initialize();
    expect(cubit.state, isA<QiblaPermission>());

    repository.requestPermissionResult = LocationPermissionStatus.denied;
    await cubit.requestPermission();
    expect(cubit.state, isA<QiblaDenied>());

    await cubit.recheckOnResume();

    expect(cubit.state, isA<QiblaDenied>());
  });

  test('recheckOnResume shows the permission request when denied', () async {
    await cubit.initialize();
    expect(cubit.state, isA<QiblaCompass>());

    repository.permissionStatus = LocationPermissionStatus.denied;
    await cubit.recheckOnResume();

    expect(cubit.state, isA<QiblaPermission>());
  });

  test(
    'recheckOnResume shows the denied state when permanently denied',
    () async {
      await cubit.initialize();
      expect(cubit.state, isA<QiblaCompass>());

      repository.permissionStatus = LocationPermissionStatus.permanentlyDenied;
      await cubit.recheckOnResume();

      expect(cubit.state, isA<QiblaDenied>());
    },
  );
}

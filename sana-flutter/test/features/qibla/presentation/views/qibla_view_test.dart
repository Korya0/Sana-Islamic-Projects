import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';
import 'package:sana/features/qibla/domain/entities/compass_sensor_data.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';
import 'package:sana/features/qibla/domain/repositories/qibla_repository.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_cubit.dart';
import 'package:sana/features/qibla/presentation/views/qibla_view.dart';
import 'package:sana/features/qibla/presentation/widgets/qibla_help_dialog.dart';
import 'package:sana/features/qibla/presentation/widgets/qibla_loading_skeleton.dart';

import '../../../../helpers/pump_app.dart';

class _FakeQiblaRepository implements QiblaRepository {
  bool hasSensor = true;
  LocationPermissionStatus permissionStatus = LocationPermissionStatus.granted;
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
      Success(permissionStatus);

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

  testWidgets('QiblaView shows loading skeleton in initial state', (
    tester,
  ) async {
    await pumpApp(
      tester,
      BlocProvider<QiblaCubit>.value(value: cubit, child: const QiblaView()),
      settle: false,
    );

    expect(find.byType(QiblaLoadingSkeleton), findsOneWidget);
  });

  testWidgets('QiblaView shows unsupported state when no magnetometer', (
    tester,
  ) async {
    repository.hasSensor = false;
    await cubit.initialize();

    await pumpApp(
      tester,
      BlocProvider<QiblaCubit>.value(value: cubit, child: const QiblaView()),
    );

    expect(find.text('جهازك لا يدعم البوصلة'), findsOneWidget);
  });

  testWidgets('QiblaView shows permission rationale when denied', (
    tester,
  ) async {
    repository.permissionStatus = LocationPermissionStatus.denied;
    await cubit.initialize();

    await pumpApp(
      tester,
      BlocProvider<QiblaCubit>.value(value: cubit, child: const QiblaView()),
    );

    expect(find.text('نحتاج إلى إذن الموقع'), findsOneWidget);
    expect(find.text('السماح بالموقع'), findsOneWidget);
  });

  testWidgets('QiblaView shows denied state when permanentlyDenied', (
    tester,
  ) async {
    repository.permissionStatus = LocationPermissionStatus.permanentlyDenied;
    await cubit.initialize();

    await pumpApp(
      tester,
      BlocProvider<QiblaCubit>.value(value: cubit, child: const QiblaView()),
    );

    expect(find.text('تم رفض إذن الموقع'), findsOneWidget);
    expect(find.text('فتح الإعدادات'), findsOneWidget);
  });

  testWidgets('QiblaView shows failed state when location unavailable', (
    tester,
  ) async {
    repository.calculateResult = const FailureResult(LocationFailure());
    await cubit.initialize();

    await pumpApp(
      tester,
      BlocProvider<QiblaCubit>.value(value: cubit, child: const QiblaView()),
    );

    expect(find.text('تعذّر تحديد موقعك'), findsOneWidget);
    expect(find.text('فتح إعدادات الموقع'), findsOneWidget);
  });

  testWidgets(
    'QiblaView shows compass, updates guidance, and opens help dialog at 2.0x scale',
    (tester) async {
      await cubit.initialize();

      await pumpApp(
        tester,
        BlocProvider<QiblaCubit>.value(value: cubit, child: const QiblaView()),
        brightness: Brightness.dark,
        textScaler: const TextScaler.linear(2.0),
      );

      expect(find.text('بانتظار قراءة البوصلة'), findsOneWidget);

      await tester.tap(find.byTooltip('دليل المساعدة'));
      await tester.pumpAndSettle();

      expect(find.byType(QiblaHelpDialog), findsOneWidget);
      expect(find.text('إرشادات القبلة'), findsOneWidget);
    },
  );

  testWidgets('QiblaView auto-shows help dialog once on first compass visit', (
    tester,
  ) async {
    final storage = InMemoryLocalStorage();
    await cubit.initialize();

    await pumpApp(
      tester,
      BlocProvider<QiblaCubit>.value(
        value: cubit,
        child: QiblaView(storage: storage),
      ),
    );

    expect(find.byType(QiblaHelpDialog), findsOneWidget);
    expect(await storage.read(StorageKeys.qiblaHelpSeen), StorageKeys.boolTrue);
  });
}

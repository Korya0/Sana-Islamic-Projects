import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/features/qibla/domain/entities/compass_sensor_data.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_cubit.dart';
import 'package:sana/features/qibla/presentation/views/qibla_view.dart';
import 'package:sana/features/qibla/presentation/widgets/qibla_loading_skeleton.dart';

import '../../../../helpers/fake_qibla_repository.dart';
import '../../../../helpers/pump_app.dart';

void main() {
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

  testWidgets('QiblaView shows loading skeleton after delay in initial state', (
    tester,
  ) async {
    await pumpApp(
      tester,
      BlocProvider<QiblaCubit>.value(value: cubit, child: const QiblaView()),
      settle: false,
    );

    expect(find.byType(QiblaLoadingSkeleton), findsNothing);

    await tester.pump(AppDurations.ms300);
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
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  });

  testWidgets('QiblaView permission state fits a compact screen at 2.0x', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    repository.permissionStatus = LocationPermissionStatus.denied;
    await cubit.initialize();

    await pumpApp(
      tester,
      BlocProvider<QiblaCubit>.value(value: cubit, child: const QiblaView()),
      textScaler: const TextScaler.linear(2.0),
    );

    expect(find.text('نحتاج إلى إذن الموقع'), findsOneWidget);
    expect(tester.takeException(), isNull);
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
    'QiblaView shows compass and updates guidance at 2.0x scale in dark mode',
    (tester) async {
      await cubit.initialize();

      await pumpApp(
        tester,
        BlocProvider<QiblaCubit>.value(value: cubit, child: const QiblaView()),
        brightness: Brightness.dark,
        textScaler: const TextScaler.linear(2.0),
      );

      expect(find.text('بانتظار قراءة البوصلة'), findsOneWidget);

      // بث قراءة حساس فعلية والتحقق من تحديث نص التوجيه.
      repository.compassController.add(
        const Success(CompassSensorData(heading: 136, tilt: 0)),
      );
      await tester.pumpAndSettle();

      expect(find.text('أنت تواجه القبلة'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      // Drain the double-haptic 200 ms timer so none stays pending when the
      // widget tree is disposed.
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    },
  );
}

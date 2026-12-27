import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/core/theme/app_colors.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_cubit.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_state.dart';
import 'package:sana/features/qibla/presentation/views/qibla_view.dart';
import 'package:sana/features/qibla/presentation/widgets/compass/qibla_compass_dial.dart';
import 'package:sana/features/qibla/presentation/widgets/qibla_compass_content.dart';
import 'package:sana/features/qibla/presentation/widgets/qibla_compass_layout.dart';
import 'package:sana/features/qibla/presentation/widgets/qibla_home_section.dart';
import 'package:sana/features/qibla/presentation/widgets/qibla_loading_skeleton.dart';
import 'package:sana/features/qibla/presentation/widgets/qibla_guidance_header.dart';

import '../../../../helpers/fake_qibla_repository.dart';
import '../../../../helpers/pump_app.dart';

QiblaCompass _compassState({
  double? phoneHeading,
  double tilt = 0,
  bool isLowAccuracy = false,
}) => QiblaCompass(
  entity: QiblaEntity(
    direction: 136,
    location: const QiblaLocation(latitude: 30.0444, longitude: 31.2357),
    phoneHeading: phoneHeading,
    tilt: tilt,
    isLowAccuracy: isLowAccuracy,
  ),
);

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

  testWidgets(
    'QiblaGuidanceHeader displays title, subtitle, and degrees when normal',
    (tester) async {
      await pumpApp(
        tester,
        const Scaffold(
          body: QiblaGuidanceHeader(
            title: 'استدر نحو اليمين',
            subtitle: 'واصل الدوران ببطء حتى تواجه القبلة.',
            tone: QiblaGuidanceTone.normal,
            remainingDegrees: 24,
          ),
        ),
      );

      expect(find.text('استدر نحو اليمين'), findsOneWidget);
      expect(find.text('24°'), findsOneWidget);
    },
  );

  for (final (brightness, expectedColor) in [
    (Brightness.light, AppColors.light.primary),
    (Brightness.dark, AppColors.dark.primary),
  ]) {
    testWidgets('Qibla success Lottie uses the $brightness primary color', (
      tester,
    ) async {
      await pumpApp(
        tester,
        const Scaffold(
          body: QiblaGuidanceHeader(
            title: 'أنت تواجه القبلة',
            subtitle: 'أبقِ الهاتف ثابتًا.',
            tone: QiblaGuidanceTone.success,
            remainingDegrees: 0,
          ),
        ),
        brightness: brightness,
      );

      final colorFiltered = tester.widget<ColorFiltered>(
        find.byType(ColorFiltered),
      );
      expect(
        colorFiltered.colorFilter,
        ColorFilter.mode(expectedColor, BlendMode.srcIn),
      );
    });
  }

  for (final (kind, arrow) in [
    (QiblaGuidanceKind.turnRight, Icons.arrow_forward_rounded),
    (QiblaGuidanceKind.turnLeft, Icons.arrow_back_rounded),
  ]) {
    testWidgets('Qibla turn title has no arrow for $kind', (tester) async {
      await pumpApp(
        tester,
        Scaffold(
          body: QiblaGuidanceHeader(
            title: 'استدر',
            subtitle: 'واصل الدوران',
            tone: QiblaGuidanceTone.normal,
            remainingDegrees: 24,
            guidanceKind: kind,
          ),
        ),
      );

      expect(find.byIcon(arrow), findsNothing);
    });
  }

  testWidgets(
    'QiblaGuidanceHeader hides degrees when remainingDegrees is null',
    (tester) async {
      await pumpApp(
        tester,
        const Scaffold(
          body: QiblaGuidanceHeader(
            title: 'بانتظار قراءة البوصلة',
            subtitle: 'حرّك الهاتف برفق حتى تبدأ البوصلة بالقراءة.',
            tone: QiblaGuidanceTone.normal,
            remainingDegrees: null,
          ),
        ),
      );

      expect(find.text('بانتظار قراءة البوصلة'), findsOneWidget);
      expect(find.textContaining('°'), findsNothing);
    },
  );

  testWidgets('QiblaCompassDial renders dial and semantic label', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const Scaffold(
        body: QiblaCompassDial(
          direction: 136,
          phoneHeading: 120,
          isFacing: false,
        ),
      ),
    );

    expect(find.bySemanticsLabel('بوصلة اتجاه القبلة'), findsOneWidget);
  });

  testWidgets('QiblaLoadingSkeleton renders without errors', (tester) async {
    await pumpApp(
      tester,
      const Scaffold(body: QiblaLoadingSkeleton()),
      settle: false,
    );

    expect(find.byType(QiblaLoadingSkeleton), findsOneWidget);
  });

  final guidanceCases = <(String, QiblaCompass, String)>[
    ('waiting for a heading', _compassState(), 'بانتظار قراءة البوصلة'),
    ('facing', _compassState(phoneHeading: 135), 'أنت تواجه القبلة'),
    ('turning right', _compassState(phoneHeading: 100), 'استدر نحو اليمين'),
    ('turning left', _compassState(phoneHeading: 170), 'استدر نحو اليسار'),
    (
      'not flat',
      _compassState(phoneHeading: 136, tilt: 40),
      'ضع الهاتف على سطح مستوٍ',
    ),
    (
      'low accuracy',
      _compassState(phoneHeading: 136, isLowAccuracy: true),
      'دقة البوصلة منخفضة',
    ),
  ];

  for (final (guidance, state, message) in guidanceCases) {
    testWidgets('QiblaCompassContent shows $guidance guidance', (tester) async {
      await pumpApp(tester, Scaffold(body: QiblaCompassContent(state: state)));

      expect(find.text(message), findsOneWidget);
    });
  }

  for (final (guidance, state) in [
    ('phone not flat', _compassState(phoneHeading: 136, tilt: 40)),
    ('low accuracy', _compassState(phoneHeading: 136, isLowAccuracy: true)),
  ]) {
    testWidgets('QiblaCompassContent omits footer for $guidance', (
      tester,
    ) async {
      await pumpApp(tester, Scaffold(body: QiblaCompassContent(state: state)));

      final layout = tester.widget<QiblaCompassLayout>(
        find.byType(QiblaCompassLayout),
      );
      expect(layout.footer, isNull);
      expect(find.textContaining('كم'), findsNothing);
    });
  }

  testWidgets('QiblaCompassContent keeps the distance footer while guiding', (
    tester,
  ) async {
    await pumpApp(
      tester,
      Scaffold(
        body: QiblaCompassContent(state: _compassState(phoneHeading: 100)),
      ),
    );

    expect(find.textContaining('كم'), findsOneWidget);
  });

  testWidgets('QiblaHomeSection renders title/subtitle and calls onTap', (
    tester,
  ) async {
    bool tapped = false;

    await pumpApp(tester, QiblaHomeSection(onTap: () => tapped = true));

    expect(find.text('القبلة'), findsOneWidget);
    expect(find.text('تحديد اتجاه القبلة بالبوصلة'), findsOneWidget);

    await tester.tap(find.byType(AppPressable));
    await tester.pump();

    expect(tapped, isTrue);
  });

  testWidgets('QiblaView permission state: Allow location starts tracking', (
    tester,
  ) async {
    repository.permissionStatus = LocationPermissionStatus.denied;
    await cubit.initialize();

    await pumpApp(
      tester,
      BlocProvider<QiblaCubit>.value(value: cubit, child: const QiblaView()),
    );

    expect(find.text('السماح بالموقع'), findsOneWidget);

    await tester.tap(find.text('السماح بالموقع'));
    await tester.pumpAndSettle();

    expect(cubit.state, isA<QiblaCompass>());
    expect(find.text('بانتظار قراءة البوصلة'), findsOneWidget);
  });
}

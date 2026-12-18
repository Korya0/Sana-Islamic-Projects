import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_state.dart';
import 'package:sana/features/qibla/presentation/widgets/compass/qibla_compass.dart';
import 'package:sana/features/qibla/presentation/widgets/qibla_loading_skeleton.dart';
import 'package:sana/features/qibla/presentation/widgets/qibla_message_card.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'QiblaMessageCard displays title, subtitle, and degrees when normal',
    (tester) async {
      await pumpApp(
        tester,
        const Scaffold(
          body: QiblaMessageCard(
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

  testWidgets('QiblaMessageCard hides degrees when remainingDegrees is null', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const Scaffold(
        body: QiblaMessageCard(
          title: 'بانتظار قراءة البوصلة',
          subtitle: 'حرّك الهاتف برفق حتى تبدأ البوصلة بالقراءة.',
          tone: QiblaGuidanceTone.normal,
          remainingDegrees: null,
        ),
      ),
    );

    expect(find.text('بانتظار قراءة البوصلة'), findsOneWidget);
    expect(find.textContaining('°'), findsNothing);
  });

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
}

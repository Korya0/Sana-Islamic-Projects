import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/animations/app_entrance_sequence.dart';
import 'package:sana/core/widgets/animations/app_scale_in.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppEntranceSequence', () {
    testWidgets('completes every window when animated', (tester) async {
      AppEntranceAnimations? captured;
      await pumpApp(
        tester,
        AppEntranceSequence(
          stepCount: 2,
          hasButton: true,
          animated: true,
          inline: false,
          builder: (context, animations) {
            captured = animations;
            return const SizedBox.shrink();
          },
        ),
      );

      expect(captured, isNotNull);
      expect(captured!.header.value, 1);
      expect(captured!.icon.value, 1);
      expect(captured!.steps, hasLength(2));
      expect(captured!.steps.every((a) => a.value == 1), isTrue);
      expect(captured!.button.value, 1);
    });

    testWidgets('jumps straight to the end when motion is reduced', (
      tester,
    ) async {
      AppEntranceAnimations? captured;
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: AppEntranceSequence(
              stepCount: 1,
              hasButton: true,
              animated: true,
              inline: false,
              builder: (context, animations) {
                captured = animations;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      await tester.pump();

      expect(captured, isNotNull);
      expect(captured!.header.value, 1);
      expect(captured!.steps.single.value, 1);
      expect(captured!.button.value, 1);
    });

    testWidgets('recomputes windows when stepCount changes', (tester) async {
      AppEntranceAnimations? captured;
      Widget sequence(int count) => AppEntranceSequence(
        stepCount: count,
        hasButton: true,
        animated: true,
        inline: false,
        builder: (context, animations) {
          captured = animations;
          return const SizedBox.shrink();
        },
      );

      await pumpApp(tester, sequence(1));
      expect(captured!.steps, hasLength(1));

      await pumpApp(tester, sequence(3));

      expect(captured!.steps, hasLength(3));
      expect(captured!.steps.every((a) => a.value == 1), isTrue);
      expect(captured!.button.value, 1);
    });

    testWidgets('inline reveal completes on settle', (tester) async {
      AppEntranceAnimations? captured;
      await pumpApp(
        tester,
        AppEntranceSequence(
          stepCount: 0,
          hasButton: false,
          animated: false,
          inline: true,
          builder: (context, animations) {
            captured = animations;
            return const SizedBox.shrink();
          },
        ),
      );

      expect(captured!.inline.value, 1);
      expect(captured!.steps, isEmpty);
    });
  });

  group('AppScaleIn', () {
    testWidgets('scales from 0.85 to 1 with the animation value', (
      tester,
    ) async {
      double scaleX() => tester
          .widget<Transform>(
            find.descendant(
              of: find.byType(AppScaleIn),
              matching: find.byType(Transform),
            ),
          )
          .transform
          .storage[0];

      await pumpApp(
        tester,
        const AppScaleIn(
          animation: AlwaysStoppedAnimation<double>(0),
          child: SizedBox.shrink(),
        ),
      );
      expect(scaleX(), closeTo(0.85, 0.001));

      await pumpApp(
        tester,
        const AppScaleIn(
          animation: AlwaysStoppedAnimation<double>(1),
          child: SizedBox.shrink(),
        ),
      );
      expect(scaleX(), closeTo(1, 0.001));
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/animations/app_motion_controller_builder.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppMotionControllerBuilder', () {
    testWidgets('provides controller and animation to builder', (tester) async {
      late AnimationController controller;
      late Animation<double> animation;

      await pumpApp(
        tester,
        AppMotionControllerBuilder(
          duration: const Duration(milliseconds: 200),
          builder: (context, c, a, child) {
            controller = c;
            animation = a;
            return const SizedBox.shrink();
          },
        ),
      );

      expect(controller.duration, const Duration(milliseconds: 200));
      expect(animation.value, 0);
    });

    testWidgets('calls onTick while controller runs', (tester) async {
      var ticks = 0;
      late AnimationController controller;
      await pumpApp(
        tester,
        AppMotionControllerBuilder(
          duration: const Duration(milliseconds: 200),
          onTick: () => ticks++,
          builder: (context, c, a, child) {
            controller = c;
            return const SizedBox.shrink();
          },
        ),
        settle: false,
      );

      controller.forward();
      await tester.pump(const Duration(milliseconds: 50));
      expect(ticks, greaterThan(0));
    });
  });
}

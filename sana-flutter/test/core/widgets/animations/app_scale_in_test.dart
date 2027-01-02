import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/widgets/animations/app_scale_in.dart';

void main() {
  group('AppScaleIn', () {
    testWidgets('renders child and applies transform scale at end value', (tester) async {
      final controller = AnimationController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 300),
      );
      addTearDown(controller.dispose);
      controller.value = 1;

      await tester.pumpWidget(
        MaterialApp(
          home: AppScaleIn(animation: controller, child: const Text('scaled')),
        ),
      );

      expect(find.text('scaled'), findsOneWidget);
      final transform = tester.widget<Transform>(
        find.descendant(of: find.byType(AppScaleIn), matching: find.byType(Transform)).first,
      );
      expect(transform.transform.getMaxScaleOnAxis(), closeTo(AppConstants.one, 0.001));
    });

    testWidgets('updates scale when animation value changes', (tester) async {
      final controller = AnimationController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 300),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: AppScaleIn(animation: controller, child: const Text('scaled')),
        ),
      );

      controller.value = 0;
      await tester.pump();
      final atStart = tester
          .widgetList<Transform>(
            find.descendant(of: find.byType(AppScaleIn), matching: find.byType(Transform)),
          )
          .map((t) => t.transform.getMaxScaleOnAxis())
          .toList();

      controller.value = 1;
      await tester.pump();
      final atEnd = tester
          .widgetList<Transform>(
            find.descendant(of: find.byType(AppScaleIn), matching: find.byType(Transform)),
          )
          .map((t) => t.transform.getMaxScaleOnAxis())
          .toList();

      expect(atStart, isNotEmpty);
      expect(atEnd, isNotEmpty);
      // End state should be fully scaled.
      expect(atEnd.any((s) => (s - AppConstants.one).abs() < 0.01), isTrue);
      // Start state should not be larger than end state.
      expect(atStart.reduce((a, b) => a < b ? a : b),
          lessThanOrEqualTo(atEnd.reduce((a, b) => a > b ? a : b)));
    });
  });
}

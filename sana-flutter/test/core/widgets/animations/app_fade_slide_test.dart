import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/animations/app_fade_slide.dart';

void main() {
  group('AppFadeSlide', () {
    testWidgets('renders child with transitions', (tester) async {
      final controller = AnimationController(vsync: const TestVSync(), duration: const Duration(milliseconds: 300));
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: AppFadeSlide(animation: controller, child: const Text('x')),
        ),
      );

      expect(find.text('x'), findsOneWidget);
      expect(find.byType(FadeTransition), findsWidgets);
      expect(find.byType(SlideTransition), findsWidgets);
    });
  });
}

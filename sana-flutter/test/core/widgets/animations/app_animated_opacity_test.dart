import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/animations/app_animated_opacity.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppAnimatedOpacity', () {
    testWidgets('renders child and applies target opacity', (tester) async {
      await pumpApp(
        tester,
        const AppAnimatedOpacity(
          opacity: 0.5,
          child: Text('hello'),
        ),
      );

      expect(find.text('hello'), findsOneWidget);
      final opacity = tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity));
      expect(opacity.opacity, 0.5);
    });

    testWidgets('animates to new opacity value', (tester) async {
      await pumpApp(
        tester,
        const AppAnimatedOpacity(opacity: 1, child: Text('hello')),
        settle: false,
      );
      await pumpApp(
        tester,
        const AppAnimatedOpacity(opacity: 0, child: Text('hello')),
        settle: false,
      );

      final opacity = tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity));
      expect(opacity.opacity, 0);
    });
  });
}

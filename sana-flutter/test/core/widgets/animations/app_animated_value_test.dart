import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/animations/app_animated_value.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppAnimatedValue', () {
    testWidgets('animates to target value', (tester) async {
      await pumpApp(
        tester,
        AppAnimatedValue(
          value: 10,
          builder: (context, value) => Text(value.toStringAsFixed(0)),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('10'), findsOneWidget);
    });

    testWidgets('updates when value changes', (tester) async {
      await pumpApp(
        tester,
        AppAnimatedValue(
          value: 0,
          builder: (context, value) => Text(value.toStringAsFixed(0)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('0'), findsOneWidget);

      await pumpApp(
        tester,
        AppAnimatedValue(
          value: 20,
          builder: (context, value) => Text(value.toStringAsFixed(0)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('20'), findsOneWidget);
    });
  });
}

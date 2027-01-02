import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/animations/app_cross_fade.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppCrossFade', () {
    testWidgets('shows current child and switches to new child', (tester) async {
      await pumpApp(
        tester,
        const AppCrossFade(child: Text('A', key: ValueKey('a'))),
      );
      expect(find.text('A'), findsOneWidget);

      await pumpApp(
        tester,
        const AppCrossFade(child: Text('B', key: ValueKey('b'))),
      );
      await tester.pumpAndSettle();

      expect(find.text('B'), findsOneWidget);
      expect(find.text('A'), findsNothing);
    });

    testWidgets('uses stack layout when expand is true', (tester) async {
      await pumpApp(
        tester,
        const AppCrossFade(
          expand: true,
          child: Text('X', key: ValueKey('x')),
        ),
      );

      expect(find.byType(AnimatedSwitcher), findsOneWidget);
      expect(find.text('X'), findsOneWidget);
    });
  });
}

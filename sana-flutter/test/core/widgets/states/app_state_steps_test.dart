import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/states/app_state_steps.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppStateSteps', () {
    testWidgets('renders each step text with its 1-based number', (
      tester,
    ) async {
      await pumpApp(
        tester,
        const AppStateSteps(steps: ['First instruction', 'Second instruction']),
      );

      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('First instruction'), findsOneWidget);
      expect(find.text('Second instruction'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a short animations list falls back instead of crashing', (
      tester,
    ) async {
      await pumpApp(
        tester,
        const AppStateSteps(
          steps: ['One', 'Two', 'Three'],
          animations: [kAlwaysCompleteAnimation],
        ),
      );

      expect(find.text('Three'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('large text at a narrow width does not overflow', (
      tester,
    ) async {
      await pumpApp(
        tester,
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: SizedBox(
            width: 200,
            child: AppStateSteps(
              steps: [
                'A fairly long instruction that must wrap onto several lines',
                'Another instruction needing several wrapped lines as well',
              ],
            ),
          ),
        ),
      );

      expect(find.textContaining('A fairly long instruction'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('an empty steps list renders nothing', (tester) async {
      await pumpApp(tester, const AppStateSteps(steps: []));

      expect(find.byType(AppStateSteps), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

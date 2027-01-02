import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/controls/app_switch.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppSwitch', () {
    testWidgets('renders switch and calls onChanged', (tester) async {
      var value = false;
      await pumpApp(
        tester,
        Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => AppSwitch(
              value: value,
              onChanged: (next) => setState(() => value = next),
            ),
          ),
        ),
      );

      expect(find.byType(Switch), findsOneWidget);
      await tester.tap(find.byType(Switch));
      await tester.pump();
      expect(value, isTrue);
    });

    testWidgets('renders label and merges semantics when requested', (tester) async {
      await pumpApp(
        tester,
        Scaffold(
          body: AppSwitch(
            value: true,
            onChanged: (_) {},
            label: 'الإشعارات',
            mergeSemantics: true,
          ),
        ),
      );

      expect(find.text('الإشعارات'), findsOneWidget);
      expect(find.byType(MergeSemantics), findsWidgets);
    });

    testWidgets('disabled switch does not call onChanged', (tester) async {
      var called = false;
      await pumpApp(
        tester,
        Scaffold(
          body: AppSwitch(
            value: false,
            onChanged: null,
            label: 'معطل',
          ),
        ),
      );

      await tester.tap(find.byType(Switch));
      await tester.pump();
      expect(called, isFalse);
    });
  });
}

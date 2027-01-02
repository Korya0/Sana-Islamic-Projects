import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/app_action_toolbar.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('AppActionToolbar', () {
    testWidgets('renders items with dividers between them', (tester) async {
      await pumpApp(
        tester,
        AppActionToolbar(
          items: const [Text('A'), Text('B'), Text('C')],
        ),
      );

      expect(find.text('A'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
      expect(find.text('C'), findsOneWidget);
      expect(find.byType(AppActionToolbarDivider), findsNWidgets(2));
    });

    testWidgets('supports vertical direction', (tester) async {
      await pumpApp(
        tester,
        AppActionToolbar(
          direction: Axis.vertical,
          items: const [Text('A'), Text('B')],
        ),
      );

      final flex = tester.widget<Flex>(find.byType(Flex));
      expect(flex.direction, Axis.vertical);
    });
  });
}

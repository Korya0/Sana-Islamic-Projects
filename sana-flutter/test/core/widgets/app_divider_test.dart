import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/widgets/app_divider.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('AppDivider', () {
    testWidgets('horizontal divider renders Divider', (tester) async {
      await pumpApp(tester, const SizedBox(width: 100, child: AppDivider()));
      expect(find.byType(Divider), findsOneWidget);
    });

    testWidgets('vertical divider renders 1px wide box', (tester) async {
      await pumpApp(tester, const SizedBox(height: 40, child: AppDivider.vertical()));
      final sizedBoxes = tester.widgetList<SizedBox>(find.byType(SizedBox));
      final dividerBox = sizedBoxes.firstWhere((b) => b.width == AppSpacing.bw1);
      expect(dividerBox.width, AppSpacing.bw1);
    });
  });
}

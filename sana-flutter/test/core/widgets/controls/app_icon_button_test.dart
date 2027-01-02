import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/controls/app_icon_button.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppIconButton', () {
    testWidgets('calls onPressed and shows tooltip/semantics', (tester) async {
      var taps = 0;
      await pumpApp(
        tester,
        AppIconButton(
          icon: Icons.close,
          tooltip: 'إغلاق',
          semanticLabel: 'إغلاق',
          onPressed: () => taps++,
        ),
      );

      expect(find.byIcon(Icons.close), findsOneWidget);
      expect(find.byTooltip('إغلاق'), findsOneWidget);
      await tester.tap(find.byType(AppIconButton));
      expect(taps, 1);
    });

    testWidgets('disabled button has no tap callback effect', (tester) async {
      await pumpApp(
        tester,
        const AppIconButton(icon: Icons.close, tooltip: 'إغلاق'),
      );

      await tester.tap(find.byType(AppIconButton));
      expect(tester.takeException(), isNull);
    });
  });
}

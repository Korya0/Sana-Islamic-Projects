import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/controls/app_icon_label_button.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppIconLabelButton', () {
    testWidgets('renders label and icon and handles tap', (tester) async {
      var taps = 0;
      await pumpApp(
        tester,
        AppIconLabelButton(
          icon: Icons.copy,
          label: 'نسخ',
          onPressed: () => taps++,
        ),
      );

      expect(find.text('نسخ'), findsOneWidget);
      expect(find.byIcon(Icons.copy), findsOneWidget);
      await tester.tap(find.byType(AppIconLabelButton));
      expect(taps, 1);
    });

    testWidgets('supports iconWidget and disabled state', (tester) async {
      await pumpApp(
        tester,
        const AppIconLabelButton(
          iconWidget: Icon(Icons.star),
          label: 'مميز',
          onPressed: null,
          isFilled: false,
        ),
      );

      expect(find.byIcon(Icons.star), findsOneWidget);
      expect(find.text('مميز'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

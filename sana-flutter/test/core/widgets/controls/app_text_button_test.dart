import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/controls/app_text_button.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppTextButton', () {
    testWidgets('calls onPressed when enabled', (tester) async {
      var taps = 0;
      await pumpApp(
        tester,
        AppTextButton(label: 'حفظ', onPressed: () => taps++),
      );

      await tester.tap(find.text('حفظ'));
      expect(taps, 1);
    });

    testWidgets('disabled button does not call onPressed', (tester) async {
      await pumpApp(
        tester,
        const AppTextButton(label: 'حفظ', onPressed: null),
      );

      await tester.tap(find.text('حفظ'));
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders leading and trailing icons', (tester) async {
      await pumpApp(
        tester,
        AppTextButton(
          label: 'التالي',
          onPressed: () {},
          leadingIcon: Icons.add,
          trailingIcon: Icons.arrow_forward,
          showUnderline: false,
        ),
      );

      expect(find.byIcon(Icons.add), findsOneWidget);
      expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
      expect(find.text('التالي'), findsOneWidget);
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/theme/app_colors.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/animations/app_circle_progress.dart';
import 'package:sana/core/widgets/controls/app_button.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppButton', () {
    Color labelColor(WidgetTester tester) =>
        tester.widget<Text>(find.text('Save')).style!.color!;

    Color textDisabledOf(WidgetTester tester) =>
        Theme.of(tester.element(find.byType(AppButton)))
            .extension<AppColors>()!
            .textDisabled;

    testWidgets('enabled tap calls onPressed with the brand label color', (
      tester,
    ) async {
      var taps = 0;
      await pumpApp(tester, AppButton(label: 'Save', onPressed: () => taps++));

      expect(labelColor(tester), isNot(textDisabledOf(tester)));
      await tester.tap(find.byType(AppButton));
      expect(taps, 1);
    });

    testWidgets('disabled renders the label in the faded token color', (
      tester,
    ) async {
      await pumpApp(tester, const AppButton(label: 'Save'));

      expect(labelColor(tester), textDisabledOf(tester));
      await tester.tap(find.byType(AppButton));
      expect(tester.takeException(), isNull);
    });

    testWidgets('loading shows the circle indicator instead of the label', (
      tester,
    ) async {
      // No pumpAndSettle here: the indicator animates forever.
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: AppButton(label: 'Save', isLoading: true, onPressed: () {}),
        ),
      );
      await tester.pump();

      expect(find.byType(AppCircleProgress), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Save'), findsNothing);
    });
  });
}

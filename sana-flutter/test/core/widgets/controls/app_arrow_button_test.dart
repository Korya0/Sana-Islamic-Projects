import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/app_svg_icon.dart';
import 'package:sana/core/widgets/controls/app_arrow_button.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppArrowButton', () {
    testWidgets('calls onPressed when tapped', (tester) async {
      var taps = 0;
      await pumpApp(tester, AppArrowButton(onPressed: () => taps++));

      expect(find.byType(AppSvgIcon), findsOneWidget);
      await tester.tap(find.byType(AppArrowButton));
      expect(taps, 1);
    });

    testWidgets('is disabled when onPressed is null', (tester) async {
      await pumpApp(tester, const AppArrowButton());

      final button = tester.widget<AppPressable>(
        find.ancestor(
          of: find.byType(AppSvgIcon),
          matching: find.byType(AppPressable),
        ),
      );
      expect(button.onPressed, isNull);
      expect(tester.takeException(), isNull);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/controls/app_back_button.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppBackButton', () {
    testWidgets('calls onPressed when tapped', (tester) async {
      var taps = 0;
      await pumpApp(tester, AppBackButton(onPressed: () => taps++));

      expect(find.byIcon(AppIcons.back), findsOneWidget);
      await tester.tap(find.byType(AppBackButton));
      expect(taps, 1);
    });

    testWidgets('is disabled when onPressed is null', (tester) async {
      await pumpApp(tester, const AppBackButton());

      final button = tester.widget<AppPressable>(
        find.ancestor(
          of: find.byIcon(AppIcons.back),
          matching: find.byType(AppPressable),
        ),
      );
      expect(button.onPressed, isNull);
      expect(tester.takeException(), isNull);
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppBottomSheet', () {
    testWidgets('long body scrolls inside the sheet on a small screen', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pumpApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => AppBottomSheet.show<void>(
              context,
              title: 'Sheet title',
              body: SizedBox(height: 1200, child: Text('Very long sheet body')),
            ),
            child: const Text('Open sheet'),
          ),
        ),
      );
      await tester.tap(find.text('Open sheet'));
      await tester.pumpAndSettle();

      expect(find.text('Sheet title'), findsOneWidget);
      expect(find.text('Very long sheet body'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('reserves the system bottom inset outside the scroll', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(bottom: 24);
      tester.view.viewPadding = const FakeViewPadding(bottom: 24);
      addTearDown(tester.view.reset);

      await pumpApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => AppBottomSheet.show<void>(
              context,
              title: 'Sheet title',
              body: const Text('Body'),
            ),
            child: const Text('Open sheet'),
          ),
        ),
      );
      await tester.tap(find.text('Open sheet'));
      await tester.pumpAndSettle();

      // screenBottom = 24 inset + 16 gap, reserved below the scrollable.
      expect(
        tester.getRect(find.byType(SingleChildScrollView)).bottom,
        lessThanOrEqualTo(480 - 24),
      );
    });

    testWidgets('the save action follows a live enabled state', (tester) async {
      final enabled = ValueNotifier<bool>(false);
      addTearDown(enabled.dispose);
      var saves = 0;
      await pumpApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => AppBottomSheet.show<void>(
              context,
              title: 'Sheet title',
              saveText: 'Save',
              onSave: () => saves++,
              saveEnabled: enabled,
              body: const Text('Body'),
            ),
            child: const Text('Open sheet'),
          ),
        ),
      );
      await tester.tap(find.text('Open sheet'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(saves, 0);

      enabled.value = true;
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(saves, 1);
    });
  });
}

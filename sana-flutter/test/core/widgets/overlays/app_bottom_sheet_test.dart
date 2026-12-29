import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/theme/app_spacing.dart';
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

    testWidgets('keeps the system bottom inset inside the scroll padding', (
      tester,
    ) async {
      const bottomInset = 24.0;
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(bottom: bottomInset);
      tester.view.viewPadding = const FakeViewPadding(bottom: bottomInset);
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

      // The clearance (inset + s16 gap, plus the usual s16 scroll padding)
      // is the scrollable's own bottom padding, so the scroll viewport
      // itself reaches the sheet's bottom edge.
      final scrollView = tester.widget<SingleChildScrollView>(
        find.byType(SingleChildScrollView),
      );
      // AppBottomSheet always sets the scroll padding, so it is non-null.
      expect(
        scrollView.padding!.resolve(TextDirection.rtl).bottom,
        closeTo(bottomInset + AppSpacing.s16 * 2, 0.01),
      );
      expect(
        tester.getRect(find.byType(SingleChildScrollView)).bottom,
        closeTo(tester.getRect(find.byType(Material).last).bottom, 0.01),
      );
      // Outcome: at rest the body ends the same clearance above the
      // sheet's bottom edge as the old below-viewport spacer gave.
      expect(
        tester.getRect(find.byType(Material).last).bottom -
            tester.getRect(find.text('Body')).bottom,
        closeTo(bottomInset + AppSpacing.s16 * 2, 0.01),
      );
    });

    testWidgets(
      'covers the bottom navigation bar when opened from nested navigation',
      (tester) async {
        tester.view.physicalSize = const Size(320, 480);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await pumpApp(
          tester,
          Scaffold(
            body: Navigator(
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (context) => TextButton(
                  onPressed: () => AppBottomSheet.show<void>(
                    context,
                    title: 'Sheet title',
                    body: const Text('Body'),
                  ),
                  child: const Text('Open sheet'),
                ),
              ),
            ),
            bottomNavigationBar: const SizedBox(
              height: 64,
              child: Text('Bottom navigation'),
            ),
          ),
        );
        await tester.tap(find.text('Open sheet'));
        await tester.pumpAndSettle();

        expect(
          tester.getRect(find.byType(Material).last).bottom,
          closeTo(480, 0.01),
        );
        expect(find.text('Bottom navigation'), findsOneWidget);
      },
    );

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

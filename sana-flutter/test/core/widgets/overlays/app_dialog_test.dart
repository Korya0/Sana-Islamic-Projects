import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppDialog', () {
    Future<void> openDialog(
      WidgetTester tester, {
      required Widget content,
      String? outlineLabel,
      String? primaryLabel,
    }) async {
      await pumpApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => AppDialog.show(
              context,
              title: 'Dialog title',
              content: content,
              outlineLabel: outlineLabel,
              primaryLabel: primaryLabel,
            ),
            child: const Text('Open dialog'),
          ),
        ),
      );
      await tester.tap(find.text('Open dialog'));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'long content scrolls instead of overflowing on a small screen',
      (tester) async {
        tester.view.physicalSize = const Size(320, 480);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await openDialog(
          tester,
          content: SizedBox(
            height: 1200,
            child: Text('Very long dialog content'),
          ),
        );

        expect(find.text('Dialog title'), findsOneWidget);
        expect(find.text('Very long dialog content'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('long action labels fit on a narrow screen', (tester) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await openDialog(
        tester,
        content: const Text('Short content'),
        outlineLabel: 'حذف الحساب نهائياً',
        primaryLabel: 'إلغاء العملية',
      );

      expect(find.text('حذف الحساب نهائياً'), findsOneWidget);
      expect(find.text('إلغاء العملية'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('close button dismisses the dialog', (tester) async {
      await openDialog(tester, content: const Text('Short content'));

      await tester.tap(find.byIcon(AppIcons.close));
      await tester.pumpAndSettle();

      expect(find.text('Dialog title'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}

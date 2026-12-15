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
  });
}

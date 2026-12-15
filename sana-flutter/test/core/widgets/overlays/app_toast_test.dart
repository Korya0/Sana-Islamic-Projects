import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/overlays/app_toast.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppToast', () {
    testWidgets('shows the message and auto-closes', (tester) async {
      await pumpApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => AppToast.show(
              context,
              'Saved successfully',
              type: AppToastType.success,
            ),
            child: const Text('Show toast'),
          ),
        ),
      );

      await tester.tap(find.text('Show toast'));
      // The toastification manager inserts its overlay entry a few
      // frames after the call, so pump repeatedly instead of once.
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }

      expect(find.text('Saved successfully'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text('Saved successfully'), findsNothing);
    });
  });
}

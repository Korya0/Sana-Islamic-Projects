import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/overlays/app_time_picker.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('app_time_picker helpers', () {
    testWidgets('formatMinutesOfDay formats midnight and noon', (tester) async {
      late String midnight;
      late String noon;
      late String nineThirty;
      await pumpApp(
        tester,
        Builder(
          builder: (context) {
            midnight = formatMinutesOfDay(context, 0);
            noon = formatMinutesOfDay(context, 12 * 60);
            nineThirty = formatMinutesOfDay(context, 9 * 60 + 30);
            return Column(
              children: [
                Text(midnight),
                Text(noon),
                Text(nineThirty),
              ],
            );
          },
        ),
      );

      expect(midnight, isNotEmpty);
      expect(noon, isNotEmpty);
      expect(nineThirty, isNotEmpty);
      expect(midnight, isNot(equals(noon)));
      expect(find.text(nineThirty), findsOneWidget);
    });

    testWidgets('pickMinutesOfDay returns null when dialog is dismissed', (tester) async {
      int? result = -1;
      await pumpApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await pickMinutesOfDay(context, initial: 600);
            },
            child: const Text('open'),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      // dismiss dialog
      final cancelFinder = find.byWidgetPredicate(
        (w) => w is TextButton && ((w.child is Text) && (((w.child as Text).data ?? '').toLowerCase().contains('cancel') || ((w.child as Text).data ?? '').contains('إلغاء'))),
      );
      if (cancelFinder.evaluate().isNotEmpty) {
        await tester.tap(cancelFinder.first);
      } else {
        // fallback: tap first text button in dialog
        await tester.tap(find.byType(TextButton).last);
      }
      await tester.pumpAndSettle();

      expect(result, isNull);
    });

    testWidgets('pickMinutesOfDay returns selected initial value when confirmed', (tester) async {
      int? result;
      await pumpApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await pickMinutesOfDay(context, initial: 10 * 60 + 15);
            },
            child: const Text('open'),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      final okFinder = find.byWidgetPredicate(
        (w) => w is TextButton && ((w.child is Text) && (((w.child as Text).data ?? '').toLowerCase().contains('ok') || ((w.child as Text).data ?? '').contains('موافق'))),
      );
      if (okFinder.evaluate().isNotEmpty) {
        await tester.tap(okFinder.first);
      } else {
        await tester.tap(find.byType(TextButton).last);
      }
      await tester.pumpAndSettle();

      expect(result, 10 * 60 + 15);
    });
  });
}

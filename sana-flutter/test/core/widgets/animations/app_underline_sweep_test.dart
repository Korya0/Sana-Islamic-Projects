import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/animations/app_underline_sweep.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('renders the child and reserves the line space when inactive', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const Center(child: AppUnderlineSweep(active: false, child: Text('ذكر'))),
    );

    expect(find.text('ذكر'), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('starts sweeping on the first display', (tester) async {
    await pumpApp(
      tester,
      const Center(child: AppUnderlineSweep(seed: 1, child: Text('ذكر'))),
      settle: false,
    );
    await tester.pump();

    expect(tester.binding.transientCallbackCount, greaterThan(0));
  });

  testWidgets('the size stays identical active or inactive', (tester) async {
    Future<Size> pump(bool active) async {
      await pumpApp(
        tester,
        Center(
          child: AppUnderlineSweep(
            active: active,
            seed: 1,
            child: const Text('ذكر'),
          ),
        ),
      );
      return tester.getSize(find.byType(AppUnderlineSweep));
    }

    final inactive = await pump(false);
    final active = await pump(true);

    expect(active, inactive);
  });

  testWidgets('reduce motion keeps it still', (tester) async {
    await pumpApp(
      tester,
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: Center(child: AppUnderlineSweep(child: Text('ذكر'))),
      ),
      settle: false,
    );
    await tester.pump();

    expect(find.text('ذكر'), findsOneWidget);
    // A static line stays visible; only the motion is dropped.
    expect(find.byType(CustomPaint), findsWidgets);
    expect(tester.binding.transientCallbackCount, 0);
    expect(tester.takeException(), isNull);
  });
}

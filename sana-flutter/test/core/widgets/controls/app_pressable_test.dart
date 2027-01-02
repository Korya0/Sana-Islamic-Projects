import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/controls/app_pressable.dart';

import '../../../helpers/pump_app.dart';

void main() {
  double opacityOf(WidgetTester tester) {
    return tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity;
  }

  testWidgets('dims while pressed and fires on release', (tester) async {
    var taps = 0;
    await pumpApp(
      tester,
      Center(
        child: AppPressable(
          onPressed: () => taps++,
          child: const SizedBox(width: 48, height: 48),
        ),
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(AppPressable)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(opacityOf(tester), lessThan(1));

    await gesture.up();
    await tester.pumpAndSettle();

    expect(taps, 1);
    expect(opacityOf(tester), 1);
  });

  testWidgets('disabled pressable stays dimmed and never fires', (tester) async {
    await pumpApp(
      tester,
      const Center(
        child: AppPressable(child: SizedBox(width: 48, height: 48)),
      ),
    );

    expect(opacityOf(tester), 0.4);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(AppPressable)),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(opacityOf(tester), 0.4);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(opacityOf(tester), 0.4);
  });

  testWidgets('small children still get a 48x48 tap area', (tester) async {
    await pumpApp(
      tester,
      Center(
        child: AppPressable(
          onPressed: () {},
          child: const SizedBox(width: 10, height: 10),
        ),
      ),
    );

    expect(tester.getSize(find.byType(AppPressable)), const Size(48, 48));
  });
}

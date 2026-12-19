import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_bar.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  testWidgets('a completed item can still increment above its target', (
    tester,
  ) async {
    var increments = 0;
    var decrements = 0;
    var resets = 0;

    await pumpApp(
      tester,
      AdhkarCounterBar(
        count: 5,
        target: 3,
        onIncrement: () => increments++,
        onDecrement: () => decrements++,
        onReset: () => resets++,
      ),
    );

    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    expect(increments, 1);

    await tester.tap(find.byKey(const ValueKey('adhkar_decrement')));
    await tester.tap(find.byKey(const ValueKey('adhkar_reset')));
    expect(decrements, 1);
    expect(resets, 1);
  });

  testWidgets('at the shared cap the ring stops incrementing', (tester) async {
    var increments = 0;

    await pumpApp(
      tester,
      AdhkarCounterBar(
        count: AdhkarLimits.countCap,
        target: 3,
        onIncrement: () => increments++,
        onDecrement: () {},
        onReset: () {},
      ),
    );

    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    expect(increments, 0);
  });

  testWidgets('free counting increments below the cap and stops at it', (
    tester,
  ) async {
    var increments = 0;

    await pumpApp(
      tester,
      AdhkarCounterBar(
        count: AdhkarLimits.countCap - 1,
        target: null,
        onIncrement: () => increments++,
        onDecrement: () {},
        onReset: () {},
      ),
    );
    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    expect(increments, 1);

    await pumpApp(
      tester,
      AdhkarCounterBar(
        count: AdhkarLimits.countCap,
        target: null,
        onIncrement: () => increments++,
        onDecrement: () {},
        onReset: () {},
      ),
    );
    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    expect(increments, 1);
  });

  testWidgets('incrementEnabled overrides the default cap rule', (
    tester,
  ) async {
    var increments = 0;

    await pumpApp(
      tester,
      AdhkarCounterBar(
        count: 5,
        target: 3,
        incrementEnabled: false,
        onIncrement: () => increments++,
        onDecrement: () {},
        onReset: () {},
      ),
    );
    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    expect(increments, 0);

    await pumpApp(
      tester,
      AdhkarCounterBar(
        count: AdhkarLimits.countCap,
        target: 3,
        incrementEnabled: true,
        onIncrement: () => increments++,
        onDecrement: () {},
        onReset: () {},
      ),
    );
    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    expect(increments, 1);
  });
}

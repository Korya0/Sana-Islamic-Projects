import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_counter_ring.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  testWidgets('a targeted ring shows remaining and fills toward the target', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const Center(child: AdhkarCounterRing(count: 1, target: 3)),
    );

    final ring = tester.widget<AdhkarCounterRing>(
      find.byType(AdhkarCounterRing),
    );
    expect(ring.isComplete, isFalse);
    expect(ring.displayValue, 2);
    expect(ring.progress, closeTo(1 / 3, 0.0001));
    expect(find.text('٢'), findsOneWidget);
  });

  testWidgets('a completed ring shows the check and a full ring', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const Center(child: AdhkarCounterRing(count: 3, target: 3)),
    );

    final ring = tester.widget<AdhkarCounterRing>(
      find.byType(AdhkarCounterRing),
    );
    expect(ring.isComplete, isTrue);
    expect(ring.isAboveTarget, isFalse);
    expect(ring.displayValue, 0);
    expect(ring.progress, 1);
    expect(find.byKey(const ValueKey('adhkar_counter_done')), findsOneWidget);
    expect(find.text('٣'), findsNothing);
  });

  testWidgets('above-target count overlays the faded check', (tester) async {
    await pumpApp(
      tester,
      const Center(child: AdhkarCounterRing(count: 5, target: 3)),
    );

    final ring = tester.widget<AdhkarCounterRing>(
      find.byType(AdhkarCounterRing),
    );
    expect(ring.isComplete, isTrue);
    expect(ring.isAboveTarget, isTrue);
    expect(ring.displayValue, 5);
    expect(ring.progress, 1);
    expect(find.byKey(const ValueKey('adhkar_counter_done')), findsOneWidget);
    final faded = tester.widget<Opacity>(
      find.ancestor(
        of: find.byKey(const ValueKey('adhkar_counter_done')),
        matching: find.byType(Opacity),
      ),
    );
    expect(faded.opacity, AppConstants.opacity40);
    expect(find.text('٥'), findsOneWidget);
  });

  testWidgets('above-target compact count does not overflow at the cap', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const Center(
        child: AdhkarCounterRing(count: AdhkarLimits.countCap, target: 3),
      ),
      textScaler: const TextScaler.linear(2),
    );

    expect(find.byKey(const ValueKey('adhkar_counter_done')), findsOneWidget);
    expect(find.text('١ مليار'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('free counting shows the actual count and wraps progress', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const Center(child: AdhkarCounterRing(count: 1050, target: null)),
    );

    final ring = tester.widget<AdhkarCounterRing>(
      find.byType(AdhkarCounterRing),
    );
    expect(ring.isComplete, isFalse);
    expect(ring.displayValue, 1050);
    expect(ring.progress, closeTo(0.05, 0.0001));
    expect(find.text('١٫١ ألف'), findsOneWidget);

    await pumpApp(
      tester,
      const Center(child: AdhkarCounterRing(count: 1000, target: null)),
    );
    expect(
      tester.widget<AdhkarCounterRing>(find.byType(AdhkarCounterRing)).progress,
      0,
    );
  });

  testWidgets('free counting at the cap stays below a full wrap', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const Center(
        child: AdhkarCounterRing(count: AdhkarLimits.countCap, target: null),
      ),
    );

    final ring = tester.widget<AdhkarCounterRing>(
      find.byType(AdhkarCounterRing),
    );
    expect(ring.isComplete, isFalse);
    expect(ring.displayValue, AdhkarLimits.countCap);
    expect(ring.progress, closeTo(0.999, 0.0001));
    expect(find.text('١ مليار'), findsOneWidget);
  });
}

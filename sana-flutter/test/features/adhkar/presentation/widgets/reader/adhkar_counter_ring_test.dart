import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/utils/formatters/app_number_formatter.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_counter_ring.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  testWidgets('a targeted ring shows ascending count and target', (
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
    expect(ring.isAboveTarget, isFalse);
    expect(
      find.text(
        '${AppNumberFormatter.full(1)} / ${AppNumberFormatter.full(3)}',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a completed ring keeps the achieved count visible with check', (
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
    expect(find.byKey(const ValueKey('adhkar_counter_done')), findsOneWidget);
    expect(
      find.text(
        '${AppNumberFormatter.full(3)} / ${AppNumberFormatter.full(3)}',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'above-target keeps achieved count visible with completion visual',
    (tester) async {
      await pumpApp(
        tester,
        const Center(child: AdhkarCounterRing(count: 5, target: 3)),
      );

      final ring = tester.widget<AdhkarCounterRing>(
        find.byType(AdhkarCounterRing),
      );
      expect(ring.isComplete, isTrue);
      expect(ring.isAboveTarget, isTrue);
      expect(find.byKey(const ValueKey('adhkar_counter_done')), findsOneWidget);
      expect(
        find.text(
          '${AppNumberFormatter.full(5)} / ${AppNumberFormatter.full(3)}',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('null target shows infinity symbol, not count cap', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const Center(child: AdhkarCounterRing(count: 12, target: null)),
    );

    expect(find.text('${AppNumberFormatter.full(12)} / ∞'), findsOneWidget);
    expect(
      find.textContaining(AppNumberFormatter.full(AdhkarLimits.countCap)),
      findsNothing,
    );
  });

  testWidgets('large cap values do not overflow at 200% text scale', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const Center(
        child: AdhkarCounterRing(
          count: AdhkarLimits.countCap,
          target: AdhkarLimits.countCap,
        ),
      ),
      textScaler: const TextScaler.linear(2),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(AdhkarCounterRing), findsOneWidget);
  });
}

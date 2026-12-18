import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_dot_ring.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  testWidgets('shows the count and fills the dots proportionally', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const Center(child: TasbeehDotRing(count: 11, targetCount: 33)),
    );

    expect(find.text('11'), findsOneWidget);
    expect(
      tester.widget<TasbeehDotRing>(find.byType(TasbeehDotRing)).filledDots,
      11,
    );
  });

  testWidgets('free counting wraps the gauge at 1000', (tester) async {
    await pumpApp(tester, const Center(child: TasbeehDotRing(count: 1050)));

    expect(find.text('50'), findsOneWidget);
    final ring = tester.widget<TasbeehDotRing>(find.byType(TasbeehDotRing));
    expect(ring.displayCount, 50);
    expect(ring.filledDots, 2);
  });

  testWidgets('a finished target fills every dot', (tester) async {
    await pumpApp(
      tester,
      const Center(child: TasbeehDotRing(count: 40, targetCount: 33)),
    );

    final ring = tester.widget<TasbeehDotRing>(find.byType(TasbeehDotRing));
    expect(ring.filledDots, 33);
  });

  testWidgets('renders at the requested dimension', (tester) async {
    await pumpApp(
      tester,
      const Center(
        child: TasbeehDotRing(count: 1, dimension: AppSpacing.icon56),
      ),
    );

    expect(
      tester.getSize(find.byType(TasbeehDotRing)),
      const Size(AppSpacing.icon56, AppSpacing.icon56),
    );
  });
}

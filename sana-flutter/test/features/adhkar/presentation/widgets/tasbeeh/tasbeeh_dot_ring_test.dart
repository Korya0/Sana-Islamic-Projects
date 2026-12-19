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

    expect(find.text('١١'), findsOneWidget);
    expect(
      tester.widget<TasbeehDotRing>(find.byType(TasbeehDotRing)).filledDots,
      11,
    );
  });

  testWidgets('free counting shows the actual compact count and wraps dots', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();

    await pumpApp(tester, const Center(child: TasbeehDotRing(count: 1050)));

    expect(find.text('١٫١ ألف'), findsOneWidget);
    expect(find.bySemanticsLabel('١٠٥٠'), findsOneWidget);
    final ring = tester.widget<TasbeehDotRing>(find.byType(TasbeehDotRing));
    expect(ring.displayCount, 1050);
    expect(ring.filledDots, 2);
    semantics.dispose();
  });

  testWidgets('free counting at the cap shows the compact maximum with a11y', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();

    await pumpApp(
      tester,
      const Center(child: TasbeehDotRing(count: 999999999)),
    );

    expect(find.text('١ مليار'), findsOneWidget);
    expect(find.bySemanticsLabel('٩٩٩٩٩٩٩٩٩'), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('a finished target fills every dot', (tester) async {
    await pumpApp(
      tester,
      const Center(child: TasbeehDotRing(count: 40, targetCount: 33)),
    );

    expect(find.text('٤٠'), findsOneWidget);
    final ring = tester.widget<TasbeehDotRing>(find.byType(TasbeehDotRing));
    expect(ring.filledDots, 33);
  });

  testWidgets('a long compact value does not overflow at 200% text scale', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const Center(
        child: TasbeehDotRing(count: 999949999, targetCount: 999999999),
      ),
      textScaler: const TextScaler.linear(2),
    );

    expect(tester.takeException(), isNull);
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

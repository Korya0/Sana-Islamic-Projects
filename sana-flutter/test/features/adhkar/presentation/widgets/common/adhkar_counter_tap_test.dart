import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_tap.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'shows ascending count and target compactly and exposes full values',
    (tester) async {
      final semantics = tester.ensureSemantics();
      var taps = 0;

      await pumpApp(
        tester,
        Center(
          child: AdhkarCounterTap(
            count: 12344,
            target: 50000,
            onPressed: () => taps++,
          ),
        ),
      );

      expect(find.text('١٢٫٣ ألف / ٥٠ ألف'), findsOneWidget);
      final node = tester.getSemantics(find.byType(AdhkarCounterTap));
      expect(node.label, 'اضغط للعدّ');
      expect(node.value, '١٢٣٤٤ / ٥٠٠٠٠');
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      expect(find.bySemanticsLabel('١٢٫٣ ألف'), findsNothing);

      await tester.tap(find.byType(AdhkarCounterTap));
      expect(taps, 1);
      semantics.dispose();
    },
  );

  testWidgets('free counting shows the actual compact count and full a11y', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();

    await pumpApp(
      tester,
      Center(
        child: AdhkarCounterTap(count: 12345, target: null, onPressed: () {}),
      ),
    );

    expect(find.text('١٢٫٣ ألف / ∞'), findsOneWidget);
    final node = tester.getSemantics(find.byType(AdhkarCounterTap));
    expect(node.label, 'اضغط للعدّ');
    expect(node.value, '١٢٣٤٥');
    expect(find.bySemanticsLabel('١٢٫٣ ألف'), findsNothing);
    semantics.dispose();
  });

  testWidgets('free counting at the shared cap shows the compact maximum', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();

    await pumpApp(
      tester,
      Center(
        child: AdhkarCounterTap(count: 999999, target: null, onPressed: () {}),
      ),
    );

    expect(find.text('١ مليون / ∞'), findsOneWidget);
    expect(tester.getSemantics(find.byType(AdhkarCounterTap)).value, '٩٩٩٩٩٩');
    semantics.dispose();
  });

  testWidgets('a completed target shows the check while staying tappable', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;

    await pumpApp(
      tester,
      Center(
        child: AdhkarCounterTap(count: 3, target: 3, onPressed: () => taps++),
      ),
    );

    expect(find.byKey(const ValueKey('adhkar_counter_done')), findsOneWidget);
    expect(find.byIcon(AppIcons.checkCircle), findsOneWidget);
    final node = tester.getSemantics(find.byType(AdhkarCounterTap));
    expect(node.value, '٣ / ٣');
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);

    await tester.tap(find.byType(AdhkarCounterTap));
    expect(taps, 1);
    semantics.dispose();
  });

  testWidgets(
    'above-target count keeps achieved count visible with full a11y',
    (tester) async {
      final semantics = tester.ensureSemantics();
      var taps = 0;

      await pumpApp(
        tester,
        Center(
          child: AdhkarCounterTap(
            count: 12345,
            target: 3,
            onPressed: () => taps++,
          ),
        ),
      );

      expect(find.text('١٢٫٣ ألف / ٣'), findsOneWidget);
      expect(find.byKey(const ValueKey('adhkar_counter_done')), findsOneWidget);
      final node = tester.getSemantics(find.byType(AdhkarCounterTap));
      expect(node.value, '١٢٣٤٥ / ٣');
      expect(find.bySemanticsLabel('١٢٫٣ ألف'), findsNothing);

      await tester.tap(find.byType(AdhkarCounterTap));
      expect(taps, 1);
      semantics.dispose();
    },
  );

  testWidgets('a long compact value does not overflow at 200% text scale', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const Center(
        child: AdhkarCounterTap(count: 0, target: 999999, onPressed: null),
      ),
      textScaler: const TextScaler.linear(2),
    );

    expect(find.text('٠ / ١ مليون'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

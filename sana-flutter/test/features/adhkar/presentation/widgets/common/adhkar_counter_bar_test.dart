import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_bar.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  Future<void> pumpBar(
    WidgetTester tester,
    Widget bar, {
    TextScaler? textScaler,
  }) async {
    final router = GoRouter(
      initialLocation: '/bar',
      routes: [
        GoRoute(
          path: '/bar',
          builder: (context, state) => Scaffold(body: bar),
        ),
      ],
    );
    await pumpRouterApp(tester, router, textScaler: textScaler);
    await tester.pumpAndSettle();
  }

  testWidgets('a completed item can still increment above its target', (
    tester,
  ) async {
    var increments = 0;
    var decrements = 0;
    var resets = 0;

    await pumpBar(
      tester,
      AdhkarCounterBar(
        count: 5,
        target: 3,
        onIncrement: () => increments++,
        onDecrement: () => decrements++,
        onReset: () => resets++,
        resetMessage: 'هيتصفّر العداد. متأكد؟',
      ),
    );

    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    expect(increments, 1);

    await tester.tap(find.byKey(const ValueKey('adhkar_decrement')));
    await tester.tap(find.byKey(const ValueKey('adhkar_reset')));
    await tester.pumpAndSettle();
    expect(decrements, 1);
    expect(resets, 0, reason: 'reset waits for confirmation');
    expect(find.text('تصفير العداد؟'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));

    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();
    expect(resets, 0);

    await tester.tap(find.byKey(const ValueKey('adhkar_reset')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تصفير'));
    await tester.pumpAndSettle();
    expect(resets, 1);
  });

  testWidgets('at the shared cap the ring stops incrementing', (tester) async {
    var increments = 0;

    await pumpBar(
      tester,
      AdhkarCounterBar(
        count: AdhkarLimits.countCap,
        target: 3,
        onIncrement: () => increments++,
        onDecrement: () {},
        onReset: () {},
        resetMessage: 'هيتصفّر العداد. متأكد؟',
      ),
    );

    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    expect(increments, 0);
  });

  testWidgets('free counting increments below the cap and stops at it', (
    tester,
  ) async {
    var increments = 0;

    await pumpBar(
      tester,
      AdhkarCounterBar(
        count: AdhkarLimits.countCap - 1,
        target: null,
        onIncrement: () => increments++,
        onDecrement: () {},
        onReset: () {},
        resetMessage: 'هيتصفّر العداد. متأكد؟',
      ),
    );
    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    expect(increments, 1);

    await pumpBar(
      tester,
      AdhkarCounterBar(
        count: AdhkarLimits.countCap,
        target: null,
        onIncrement: () => increments++,
        onDecrement: () {},
        onReset: () {},
        resetMessage: 'هيتصفّر العداد. متأكد؟',
      ),
    );
    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    expect(increments, 1);
  });

  testWidgets('incrementEnabled overrides the default cap rule', (
    tester,
  ) async {
    var increments = 0;

    await pumpBar(
      tester,
      AdhkarCounterBar(
        count: 5,
        target: 3,
        incrementEnabled: false,
        onIncrement: () => increments++,
        onDecrement: () {},
        onReset: () {},
        resetMessage: 'هيتصفّر العداد. متأكد؟',
      ),
    );
    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    expect(increments, 0);

    await pumpBar(
      tester,
      AdhkarCounterBar(
        count: AdhkarLimits.countCap,
        target: 3,
        incrementEnabled: true,
        onIncrement: () => increments++,
        onDecrement: () {},
        onReset: () {},
        resetMessage: 'هيتصفّر العداد. متأكد؟',
      ),
    );
    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    expect(increments, 1);
  });

  testWidgets('closing the reset dialog with X or outside keeps the count', (
    tester,
  ) async {
    var resets = 0;
    await pumpBar(
      tester,
      AdhkarCounterBar(
        count: 5,
        target: 3,
        onIncrement: () {},
        onDecrement: () {},
        onReset: () => resets++,
        resetMessage: 'هيتصفّر العداد. متأكد؟',
      ),
    );

    await tester.tap(find.byKey(const ValueKey('adhkar_reset')));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();
    expect(find.text('تصفير العداد؟'), findsNothing);
    expect(resets, 0);

    await tester.tap(find.byKey(const ValueKey('adhkar_reset')));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(resets, 0);
    expect(find.text('تصفير العداد؟'), findsNothing);
  });

  testWidgets('the reset dialog holds up at 200% text scale', (tester) async {
    await pumpBar(
      tester,
      AdhkarCounterBar(
        count: 5,
        target: 3,
        onIncrement: () {},
        onDecrement: () {},
        onReset: () {},
        resetMessage: 'هيتصفّر العداد. متأكد؟',
      ),
      textScaler: const TextScaler.linear(2),
    );

    await tester.tap(find.byKey(const ValueKey('adhkar_reset')));
    await tester.pumpAndSettle();

    expect(find.text('تصفير العداد؟'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reset is disabled at zero', (tester) async {
    await pumpBar(
      tester,
      AdhkarCounterBar(
        count: 0,
        target: 3,
        onIncrement: () {},
        onDecrement: () {},
        onReset: () {},
        resetMessage: 'هيتصفّر العداد. متأكد؟',
      ),
    );

    await tester.tap(find.byKey(const ValueKey('adhkar_reset')));
    await tester.pumpAndSettle();

    expect(find.text('تصفير العداد؟'), findsNothing);
  });
}

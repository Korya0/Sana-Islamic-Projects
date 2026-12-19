import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_items_nav.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  Future<void> pumpNav(
    WidgetTester tester, {
    required int currentIndex,
    required int total,
    required VoidCallback onPrevious,
    required VoidCallback onNext,
    TextScaler? textScaler,
  }) => pumpApp(
    tester,
    TasbeehItemsNav(
      currentIndex: currentIndex,
      total: total,
      onPrevious: onPrevious,
      onNext: onNext,
    ),
    textScaler: textScaler,
  );

  testWidgets('shows the position and moves forward and back', (tester) async {
    var previous = 0;
    var next = 0;
    await pumpNav(
      tester,
      currentIndex: 1,
      total: 3,
      onPrevious: () => previous++,
      onNext: () => next++,
    );

    expect(find.text('السبحة 2 من 3'), findsOneWidget);
    expect(find.text('الذكر السابق'), findsOneWidget);
    expect(find.text('الذكر التالي'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    await tester.tap(find.byKey(const ValueKey('tasbeeh_previous')));
    await tester.tap(find.byKey(const ValueKey('tasbeeh_next')));
    await tester.pump();

    expect(previous, 1);
    expect(next, 1);
  });

  testWidgets('disables previous at the first item and next at the last', (
    tester,
  ) async {
    var previous = 0;
    var next = 0;
    await pumpNav(
      tester,
      currentIndex: 0,
      total: 3,
      onPrevious: () => previous++,
      onNext: () => next++,
    );
    await tester.tap(find.byKey(const ValueKey('tasbeeh_previous')));
    await tester.pump();
    expect(previous, 0);

    await pumpNav(
      tester,
      currentIndex: 2,
      total: 3,
      onPrevious: () => previous++,
      onNext: () => next++,
    );
    await tester.tap(find.byKey(const ValueKey('tasbeeh_next')));
    await tester.pump();
    expect(next, 0);
  });

  testWidgets('holds up at 200% text scale', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await pumpNav(
      tester,
      currentIndex: 0,
      total: 999,
      onPrevious: () {},
      onNext: () {},
      textScaler: const TextScaler.linear(2),
    );

    expect(tester.takeException(), isNull);
  });
}

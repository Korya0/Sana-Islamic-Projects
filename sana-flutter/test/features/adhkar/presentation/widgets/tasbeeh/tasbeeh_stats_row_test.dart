import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/domain/entities/tasbeeh_progress.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_stats_row.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  testWidgets('shows today, best day, and streak in three cells', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const TasbeehStatsRow(
        progress: TasbeehProgress(
          todayCount: 7,
          bestDayCount: 12,
          streakDays: 3,
        ),
      ),
    );

    expect(find.text('اليوم'), findsOneWidget);
    expect(find.text('أفضل يوم'), findsOneWidget);
    expect(find.text('أيام متتالية'), findsOneWidget);
    final todayCell = find.byKey(const ValueKey('tasbeeh_stat_today'));
    final bestCell = find.byKey(const ValueKey('tasbeeh_stat_best'));
    final streakCell = find.byKey(const ValueKey('tasbeeh_stat_streak'));
    expect(
      find.descendant(of: todayCell, matching: find.text('٧')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: bestCell, matching: find.text('١٢')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: streakCell, matching: find.text('٣')),
      findsOneWidget,
    );
    expect(
      tester.getRect(find.text('٧')).top,
      greaterThan(tester.getRect(find.text('اليوم')).bottom),
    );
    expect(
      tester.getRect(find.text('١٢')).top,
      greaterThan(tester.getRect(find.text('أفضل يوم')).bottom),
    );
    expect(
      tester.getRect(find.text('٣')).top,
      greaterThan(tester.getRect(find.text('أيام متتالية')).bottom),
    );
  });

  testWidgets('large values stay compact with full screen-reader values', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(
      tester,
      const TasbeehStatsRow(
        progress: TasbeehProgress(
          todayCount: 12345,
          bestDayCount: 1000000,
          streakDays: 999,
        ),
      ),
    );

    expect(find.text('١٢٫٣ ألف'), findsOneWidget);
    expect(find.text('١ مليون'), findsOneWidget);
    expect(find.text('٩٩٩'), findsOneWidget);
    expect(find.bySemanticsLabel('١٢٣٤٥'), findsOneWidget);
    expect(find.bySemanticsLabel('١٠٠٠٠٠٠'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('holds up in dark mode at 200% text scale', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await pumpApp(
      tester,
      const TasbeehStatsRow(
        progress: TasbeehProgress(
          todayCount: 999999999,
          bestDayCount: 999999999,
          streakDays: 999999999,
        ),
      ),
      brightness: Brightness.dark,
      textScaler: const TextScaler.linear(2),
    );

    expect(tester.takeException(), isNull);
  });
}

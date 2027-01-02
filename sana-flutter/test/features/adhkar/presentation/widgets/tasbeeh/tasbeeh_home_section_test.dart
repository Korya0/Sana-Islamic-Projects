import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/features/adhkar/domain/entities/saved_tasbeeh.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_progress.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_state.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_home_section.dart';

import '../../../../../helpers/fake_adhkar_settings_repository.dart';
import '../../../../../helpers/fake_tasbeeh_repository.dart';
import '../../../../../helpers/pump_app.dart';

void main() {
  late FakeTasbeehRepository repository;
  late List<String> presetSelections;
  late int createCalls;
  late int optionsCalls;
  late int continueCalls;

  setUp(() {
    repository = FakeTasbeehRepository();
    presetSelections = [];
    createCalls = 0;
    optionsCalls = 0;
    continueCalls = 0;
  });

  Future<TasbeehCubit> pumpCard(
    WidgetTester tester, {
    bool load = true,
    DateTime Function()? now,
  }) async {
    final cubit = TasbeehCubit(
      repository: repository,
      settingsRepository: FakeAdhkarSettingsRepository(),
      now: now,
    );
    addTearDown(cubit.close);
    if (load) await cubit.load();
    await pumpApp(
      tester,
      BlocProvider<TasbeehCubit>.value(
        value: cubit,
        child: TasbeehHomeSection(
          onPresetSelected: presetSelections.add,
          onCreatePressed: () => createCalls++,
          onOptionsPressed: () => optionsCalls++,
          onContinuePressed: () => continueCalls++,
        ),
      ),
      settle: load,
    );
    return cubit;
  }

  testWidgets('loading bones the card instead of flashing the presets', (
    tester,
  ) async {
    await pumpCard(tester, load: false);
    await tester.pump(AppDurations.ms300);

    expect(find.byType(AppSkeleton), findsOneWidget);
  });

  testWidgets('empty state shows the three name-only presets', (tester) async {
    await pumpCard(tester);

    expect(find.text('السبحة'), findsOneWidget);
    expect(find.text('اختر ذكر'), findsNothing);
    expect(find.text('اللهم صلِّ على محمد'), findsOneWidget);
    expect(find.text('أستغفر الله'), findsOneWidget);
    expect(find.text('الحمد لله'), findsOneWidget);
    expect(find.text('33'), findsNothing);
    expect(find.byKey(const ValueKey('tasbeeh_stat_today')), findsNothing);
    expect(find.byIcon(AppIcons.add), findsOneWidget);

    final createButton = find.byKey(const ValueKey('tasbeeh_create_button'));
    expect(createButton, findsOneWidget);
    expect(
      tester.getRect(createButton).width,
      lessThan(tester.getSize(find.byType(TasbeehHomeSection)).width),
    );
    for (final preset in ['اللهم صلِّ على محمد', 'أستغفر الله', 'الحمد لله']) {
      expect(
        tester.getRect(createButton).top,
        greaterThan(tester.getRect(find.text(preset)).bottom),
      );
    }
  });

  testWidgets('preset, create, and options actions fire', (tester) async {
    await pumpCard(tester);

    expect(find.text('إنشاء سبحة'), findsOneWidget);
    expect(find.byIcon(AppIcons.more), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tasbeeh_create_button')));
    await tester.pump();
    await tester.tap(find.text('اللهم صلِّ على محمد'));
    await tester.pump();
    await tester.tap(find.byIcon(AppIcons.more));
    await tester.pump();

    expect(presetSelections, ['اللهم صلِّ على محمد']);
    expect(createCalls, 1);
    expect(optionsCalls, 1);
  });

  testWidgets('saved state shows the zikr, gauge, and continue action', (
    tester,
  ) async {
    repository = FakeTasbeehRepository(
      saved: const SavedTasbeeh(
        items: [
          TasbeehItem(
            id: 1,
            text: 'سبحان الله وبحمده',
            targetCount: 33,
            count: 5,
          ),
        ],
        selectedId: 1,
      ),
    );

    await pumpCard(tester);

    expect(find.text('سبحان الله وبحمده'), findsOneWidget);
    expect(find.text('٥ / ٣٣'), findsOneWidget);
    expect(find.text('متابعة التسبيح'), findsOneWidget);

    await tester.tap(find.text('متابعة التسبيح'));
    await tester.pump();
    expect(continueCalls, 1);

    // The whole card is the target, not just the continue label.
    await tester.tap(find.text('سبحان الله وبحمده'));
    await tester.pump();
    expect(continueCalls, 2);
  });

  testWidgets('the saved gauge shows a large free count compactly', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    repository = FakeTasbeehRepository(
      saved: const SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'سبحان الله وبحمده', count: 12345)],
        selectedId: 1,
      ),
    );

    await pumpCard(tester);

    expect(find.text('١٢٫٣ ألف / ∞'), findsOneWidget);
    // The card is one merged button: the full un-abbreviated count is part
    // of its announcement.
    expect(find.bySemanticsLabel(RegExp('١٢٣٤٥')), findsOneWidget);
    expect(find.bySemanticsLabel('١٢٫٣ ألف'), findsNothing);
    semantics.dispose();
  });

  testWidgets('the saved zikr stays on two lines at most', (tester) async {
    repository = FakeTasbeehRepository(
      saved: SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'ذكر طويل ' * 40)],
        selectedId: 1,
      ),
    );

    await pumpCard(tester);

    final text = tester.widget<Text>(find.text('ذكر طويل ' * 40));
    expect(text.maxLines, 2);
    expect(text.overflow, TextOverflow.ellipsis);
  });

  testWidgets('a resume after midnight rolls the home progress', (
    tester,
  ) async {
    var clock = DateTime(2026, 12, 19, 23, 59);
    repository = FakeTasbeehRepository(
      saved: const SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'سبحان الله وبحمده', count: 3)],
        selectedId: 1,
        progress: TasbeehProgress(
          todayCount: 3,
          bestDayCount: 3,
          lastCountedDate: '2026-12-19',
          lastPositiveDate: '2026-12-19',
        ),
      ),
    );
    final cubit = await pumpCard(tester, now: () => clock);
    expect((cubit.state as TasbeehLoaded).progress.todayCount, 3);

    clock = DateTime(2026, 12, 20, 0, 1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    final state = cubit.state as TasbeehLoaded;
    expect(state.progress.todayCount, 0);
    expect(state.progress.bestDayCount, 3);
    expect(state.items.first.count, 0);
  });

  testWidgets('saved card holds up at 200% text scale', (tester) async {
    repository = FakeTasbeehRepository(
      saved: const SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'سبحان الله وبحمده', count: 5)],
        selectedId: 1,
      ),
    );
    final cubit = TasbeehCubit(
      repository: repository,
      settingsRepository: FakeAdhkarSettingsRepository(),
    );
    addTearDown(cubit.close);
    await cubit.load();

    await pumpApp(
      tester,
      BlocProvider<TasbeehCubit>.value(
        value: cubit,
        child: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: TasbeehHomeSection(
              onPresetSelected: presetSelections.add,
              onCreatePressed: () => createCalls++,
              onOptionsPressed: () => optionsCalls++,
              onContinuePressed: () => continueCalls++,
            ),
          ),
        ),
      ),
    );

    expect(find.text('متابعة التسبيح'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

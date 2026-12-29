import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/core/widgets/controls/app_back_button.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';
import 'package:sana/features/adhkar/domain/entities/saved_tasbeeh.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_progress.dart';
import 'package:sana/features/adhkar/domain/services/volume_direction.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_state.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh_reminder/tasbeeh_reminder_cubit.dart';
import 'package:sana/features/adhkar/presentation/views/tasbeeh_view.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_bar.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_item_card.dart';

import '../../../../helpers/fake_adhkar_settings_repository.dart';
import '../../../../helpers/fake_notification_service.dart';
import '../../../../helpers/fake_tasbeeh_reminder_repository.dart';
import '../../../../helpers/fake_tasbeeh_repository.dart';
import '../../../../helpers/fake_volume_buttons_service.dart';
import '../../../../helpers/pump_app.dart';

void main() {
  late FakeTasbeehRepository repository;
  late List<TasbeehItem> edited;
  late List<TasbeehItem> deleted;
  late int listCalls;
  late int createCalls;

  setUp(() {
    repository = FakeTasbeehRepository(
      saved: const SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'سبحان الله وبحمده', targetCount: 3)],
        selectedId: 1,
      ),
    );
    edited = [];
    deleted = [];
    listCalls = 0;
    createCalls = 0;
  });

  Future<void> tapCounterAction(WidgetTester tester, String actionKey) async {
    await tester.tap(
      find.byKey(const ValueKey('adhkar_counter_actions')).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey(actionKey)));
    await tester.pumpAndSettle();
  }

  Future<TasbeehCubit> pumpView(
    WidgetTester tester, {
    bool load = true,
    bool settle = true,
    DateTime Function()? now,
    FakeVolumeButtonsService? volumeButtons,
    FakeAdhkarSettingsRepository? settingsRepository,
  }) async {
    final cubit = TasbeehCubit(
      repository: repository,
      settingsRepository: settingsRepository ?? FakeAdhkarSettingsRepository(),
      now: now,
      volumeButtons: volumeButtons,
    );
    addTearDown(cubit.close);
    if (load) await cubit.load();
    final reminder = TasbeehReminderCubit(
      repository: FakeTasbeehReminderRepository(),
      notifications: FakeNotificationService(),
    );
    addTearDown(reminder.close);
    final router = GoRouter(
      initialLocation: '/tasbeeh',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(body: Text('هوم')),
        ),
        GoRoute(
          path: '/tasbeeh',
          builder: (context, state) => MultiBlocProvider(
            providers: [
              BlocProvider<TasbeehCubit>.value(value: cubit),
              BlocProvider<TasbeehReminderCubit>.value(value: reminder),
            ],
            child: TasbeehView(
              onListPressed: () => listCalls++,
              onCreatePressed: () => createCalls++,
              onEditPressed: edited.add,
              onDeletePressed: deleted.add,
            ),
          ),
        ),
      ],
    );
    await pumpRouterApp(tester, router);
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }
    return cubit;
  }

  testWidgets('loading bones the screen instead of flashing the presets', (
    tester,
  ) async {
    await pumpView(tester, load: false, settle: false);

    expect(find.byType(AppSkeleton), findsOneWidget);
    // The bones mirror the loaded layout: stats and card counters.
    expect(find.byKey(const ValueKey('tasbeeh_stat_today')), findsOneWidget);
    expect(find.byType(AdhkarCounterBar), findsNWidgets(2));
  });

  testWidgets('shows the selected zikr and counts', (tester) async {
    await pumpView(tester);

    expect(find.text('سبحان الله وبحمده'), findsOneWidget);
    expect(find.text('٠ / ٣'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tasbeeh_count_area_1')));
    await tester.pumpAndSettle();

    expect(find.text('١ / ٣'), findsOneWidget);
  });

  testWidgets('reset confirms first and keeps the daily stats', (tester) async {
    repository = FakeTasbeehRepository(
      saved: const SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'ذكر', targetCount: 3)],
        selectedId: 1,
        progress: TasbeehProgress(
          todayCount: 3,
          bestDayCount: 5,
          streakDays: 4,
          lastCountedDate: '2026-12-19',
          lastPositiveDate: '2026-12-19',
        ),
      ),
    );
    final cubit = await pumpView(tester, now: () => DateTime(2026, 12, 19));
    await tester.tap(find.byKey(const ValueKey('tasbeeh_count_area_1')));
    await tester.pumpAndSettle();

    await tapCounterAction(tester, 'adhkar_reset');
    expect(find.text('تصفير العداد؟'), findsOneWidget);
    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();
    var state = cubit.state as TasbeehLoaded;
    expect(state.selected?.count, 1);
    expect(state.progress.todayCount, 4);
    expect(state.progress.bestDayCount, 5);
    expect(state.progress.streakDays, 4);

    await tapCounterAction(tester, 'adhkar_reset');
    await tester.tap(find.text('تصفير'));
    await tester.pumpAndSettle();

    state = cubit.state as TasbeehLoaded;
    expect(state.selected?.count, 0);
    expect(state.progress.todayCount, 4);
    expect(state.progress.bestDayCount, 5);
    expect(state.progress.streakDays, 4);
  });

  testWidgets('back from a directly opened tasbih route lands home', (
    tester,
  ) async {
    await pumpView(tester);

    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();

    expect(find.text('هوم'), findsOneWidget);
  });

  testWidgets('long text scrolls inside the card', (tester) async {
    repository = FakeTasbeehRepository(
      saved: SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'سبحان الله وبحمده ' * 200)],
        selectedId: 1,
      ),
    );
    await pumpView(tester);

    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(scrollable.position.maxScrollExtent, greaterThan(0));
  });

  testWidgets('edit and delete actions report the selected item', (
    tester,
  ) async {
    await pumpView(tester);

    await tapCounterAction(tester, 'tasbeeh_edit_1');
    await tapCounterAction(tester, 'tasbeeh_delete_1');

    expect(edited.single.id, 1);
    expect(deleted.single.id, 1);
  });

  testWidgets('list and create actions fire from the options menu', (
    tester,
  ) async {
    await pumpView(tester);

    await tester.tap(find.byIcon(AppIcons.more));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('tasbeeh_menu_list')));
    await tester.pumpAndSettle();
    expect(listCalls, 1);

    await tester.tap(find.byIcon(AppIcons.more));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('tasbeeh_menu_create')));
    await tester.pumpAndSettle();
    expect(createCalls, 1);
  });

  testWidgets('the options menu opens the shared settings sheet', (
    tester,
  ) async {
    await pumpView(tester);

    await tester.tap(find.byIcon(AppIcons.more));
    await tester.pumpAndSettle();
    expect(find.text('خيارات'), findsOneWidget);
    expect(find.text('التذكير'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await tester.tap(find.byKey(const ValueKey('tasbeeh_menu_settings')));
    await tester.pumpAndSettle();

    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('حجم الخط'), findsOneWidget);
  });

  testWidgets('the reminder entry opens the reminder sheet', (tester) async {
    await pumpView(tester);

    await tester.tap(find.byIcon(AppIcons.more));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('tasbeeh_menu_reminder')));
    await tester.pumpAndSettle();

    expect(find.text('تذكير يومي'), findsWidgets);
    expect(
      find.byKey(const ValueKey('tasbeeh_reminder_toggle')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('tasbeeh_reminder_time')), findsOneWidget);
    expect(find.text('حفظ'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    await tester.tap(find.byKey(const ValueKey('tasbeeh_reminder_toggle')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('tasbeeh_reminder_toggle')), findsNothing);
  });

  testWidgets('a preset on the initial card is saved and shown', (
    tester,
  ) async {
    repository = FakeTasbeehRepository();
    await pumpView(tester);

    expect(find.text('اللهم صلِّ على محمد'), findsOneWidget);
    expect(find.byKey(const ValueKey('tasbeeh_stat_today')), findsNothing);
    expect(find.text('إنشاء سبحة'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tasbeeh_create_button')));
    await tester.pump();
    expect(createCalls, 1);

    await tester.tap(find.text('اللهم صلِّ على محمد'));
    await tester.pumpAndSettle();

    expect(repository.saved.items.single.targetCount, isNull);
    expect(find.byKey(const ValueKey('tasbeeh_count_area_1')), findsOneWidget);
  });

  testWidgets('tapping at the target starts a new cycle', (tester) async {
    await pumpView(tester);

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const ValueKey('tasbeeh_count_area_1')));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const ValueKey('adhkar_counter_done')), findsOneWidget);
    expect(find.text('خلصت هدف السبحة'), findsOneWidget);

    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('tasbeeh_count_area_1')));
    await tester.pumpAndSettle();

    expect(find.text('١ / ٣'), findsOneWidget);
  });

  testWidgets('free counting keeps going past the gauge wrap', (tester) async {
    repository = FakeTasbeehRepository(
      saved: const SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'سبحان الله', count: 1000)],
        selectedId: 1,
      ),
    );
    final cubit = await pumpView(tester);

    expect(find.text('١ ألف / ∞'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tasbeeh_count_area_1')));
    await tester.pumpAndSettle();

    expect((cubit.state as TasbeehLoaded).selected?.count, 1001);
    expect(find.text('١ ألف / ∞'), findsOneWidget);
  });

  testWidgets('free counting above 9,999 shows the actual compact count', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    repository = FakeTasbeehRepository(
      saved: const SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'سبحان الله', count: 12345)],
        selectedId: 1,
      ),
    );
    final cubit = await pumpView(tester);

    expect(find.text('١٢٫٣ ألف / ∞'), findsOneWidget);
    final node = tester.getSemantics(
      find.byKey(const ValueKey('tasbeeh_count_area_1')),
    );
    expect(node.value, '١٢٣٤٥');

    await tester.tap(find.byKey(const ValueKey('tasbeeh_count_area_1')));
    await tester.pumpAndSettle();

    expect((cubit.state as TasbeehLoaded).selected?.count, 12346);
    expect(find.text('١٢٫٣ ألف / ∞'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a failed preset save shows an error and stays initial', (
    tester,
  ) async {
    repository = FakeTasbeehRepository(writeFailure: const UnknownFailure());
    await pumpView(tester);

    await tester.tap(find.text('اللهم صلِّ على محمد'));
    // Not pumpAndSettle: the chip's underline sweep keeps scheduling frames
    // past the toast's auto-close, which would hide it before the assertion.
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }

    expect(find.text('حدث خطأ غير متوقع'), findsOneWidget);
    expect(find.text('اللهم صلِّ على محمد'), findsOneWidget);
    expect(repository.saved.items, isEmpty);
    // Let the toast auto-close so no timer outlives the test.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('every saved tasbeeh renders as its own card', (tester) async {
    repository = FakeTasbeehRepository(
      saved: const SavedTasbeeh(
        items: [
          TasbeehItem(id: 1, text: 'ذكر أول'),
          TasbeehItem(id: 2, text: 'ذكر تاني'),
          TasbeehItem(id: 3, text: 'ذكر تالت'),
        ],
        selectedId: 1,
      ),
    );
    await pumpView(tester);

    expect(find.byType(TasbeehItemCard), findsNWidgets(3));
    expect(find.text('ذكر أول'), findsOneWidget);
    expect(find.text('ذكر تاني'), findsOneWidget);
    expect(find.text('ذكر تالت'), findsOneWidget);
  });

  testWidgets('the stats row shows above the tasbeeh card', (tester) async {
    repository = FakeTasbeehRepository(
      saved: const SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'سبحان الله')],
        selectedId: 1,
        progress: TasbeehProgress(
          todayCount: 5,
          bestDayCount: 8,
          streakDays: 2,
          lastCountedDate: '2026-12-19',
          lastPositiveDate: '2026-12-19',
        ),
      ),
    );
    await pumpView(tester, now: () => DateTime(2026, 12, 19));

    expect(find.byKey(const ValueKey('tasbeeh_goal_card')), findsNothing);
    expect(find.text('اليوم'), findsOneWidget);
    expect(find.text('أفضل يوم'), findsOneWidget);
    expect(find.text('أيام متتالية'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('tasbeeh_stat_today')),
        matching: find.text('٥'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('tasbeeh_stat_best')),
        matching: find.text('٨'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a free-counting item never shows the item goal dialog', (
    tester,
  ) async {
    repository = FakeTasbeehRepository(
      saved: const SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'ذكر')],
        selectedId: 1,
      ),
    );
    await pumpView(tester);

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const ValueKey('tasbeeh_count_area_1')));
      await tester.pumpAndSettle();
    }

    expect(find.text('خلصت هدف السبحة'), findsNothing);
  });

  testWidgets('reaching an item target shows its dialog and starts a round', (
    tester,
  ) async {
    repository = FakeTasbeehRepository(
      saved: const SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'ذكر', targetCount: 2)],
        selectedId: 1,
      ),
    );
    final cubit = await pumpView(tester, now: () => DateTime(2026, 12, 19));

    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byKey(const ValueKey('tasbeeh_count_area_1')));
      await tester.pumpAndSettle();
    }
    expect(find.text('خلصت هدف السبحة'), findsOneWidget);
    expect(find.textContaining('ذكر'), findsWidgets);
    expect(find.text('جولة جديدة'), findsOneWidget);

    await tester.tap(find.text('جولة جديدة'));
    await tester.pumpAndSettle();

    expect(find.text('خلصت هدف السبحة'), findsNothing);
    var state = cubit.state as TasbeehLoaded;
    expect(state.selected?.count, 0);
    expect(state.progress.todayCount, 2);
    expect(state.itemGoalReachedSignal, 1);

    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byKey(const ValueKey('tasbeeh_count_area_1')));
      await tester.pumpAndSettle();
    }
    expect(find.text('خلصت هدف السبحة'), findsOneWidget);
    state = cubit.state as TasbeehLoaded;
    expect(state.itemGoalReachedSignal, 2);
  });

  testWidgets('closing the item dialog leaves the counter running', (
    tester,
  ) async {
    repository = FakeTasbeehRepository(
      saved: const SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'ذكر', targetCount: 2)],
        selectedId: 1,
      ),
    );
    final cubit = await pumpView(tester, now: () => DateTime(2026, 12, 19));
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byKey(const ValueKey('tasbeeh_count_area_1')));
      await tester.pumpAndSettle();
    }
    expect(find.text('خلصت هدف السبحة'), findsOneWidget);

    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();
    expect(find.text('خلصت هدف السبحة'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('tasbeeh_count_area_1')));
    await tester.pumpAndSettle();

    final state = cubit.state as TasbeehLoaded;
    expect(state.selected?.count, 1);
    expect(state.itemGoalReachedSignal, 1);
    expect(find.text('خلصت هدف السبحة'), findsNothing);
  });

  testWidgets('volume buttons keep counting while the item dialog is open', (
    tester,
  ) async {
    final volume = FakeVolumeButtonsService();
    addTearDown(volume.dispose);
    repository = FakeTasbeehRepository(
      saved: const SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'ذكر', targetCount: 2)],
        selectedId: 1,
      ),
    );
    final cubit = await pumpView(
      tester,
      now: () => DateTime(2026, 12, 19),
      volumeButtons: volume,
      settingsRepository: FakeAdhkarSettingsRepository(
        initialSettings: const ReadingSettings(
          fontSizeStep: 2,
          hapticsEnabled: true,
          volumeCountingEnabled: true,
        ),
      ),
    );

    volume.controller.add(VolumeDirection.up);
    await tester.pumpAndSettle();
    volume.controller.add(VolumeDirection.up);
    await tester.pumpAndSettle();
    expect(find.text('خلصت هدف السبحة'), findsOneWidget);

    volume.controller.add(VolumeDirection.up);
    await tester.pumpAndSettle();

    expect(find.text('خلصت هدف السبحة'), findsOneWidget);
    expect((cubit.state as TasbeehLoaded).progress.todayCount, 3);
  });

  testWidgets('a failed item round keeps the dialog and reports an error', (
    tester,
  ) async {
    repository = FakeTasbeehRepository(
      saved: const SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'ذكر', targetCount: 2)],
        selectedId: 1,
      ),
    );
    final cubit = await pumpView(tester, now: () => DateTime(2026, 12, 19));
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byKey(const ValueKey('tasbeeh_count_area_1')));
      await tester.pumpAndSettle();
    }
    repository.writeFailure = const UnknownFailure();

    await tester.tap(find.text('جولة جديدة'));
    await tester.pumpAndSettle();

    expect(find.text('خلصت هدف السبحة'), findsOneWidget);
    expect(find.text('حدث خطأ غير متوقع'), findsOneWidget);
    final state = cubit.state as TasbeehLoaded;
    expect(state.selected?.count, 2);

    // Let the toast auto-close so no timer outlives the test.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('resuming after midnight rolls the stats', (tester) async {
    var clock = DateTime(2026, 12, 19, 23, 59);
    repository = FakeTasbeehRepository(
      saved: const SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'ذكر', count: 3)],
        selectedId: 1,
        progress: TasbeehProgress(
          todayCount: 3,
          bestDayCount: 3,
          lastCountedDate: '2026-12-19',
          lastPositiveDate: '2026-12-19',
        ),
      ),
    );
    final cubit = await pumpView(tester, now: () => clock);
    final todayCell = find.byKey(const ValueKey('tasbeeh_stat_today'));
    expect(
      find.descendant(of: todayCell, matching: find.text('٣')),
      findsOneWidget,
    );

    clock = DateTime(2026, 12, 20, 0, 1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: todayCell, matching: find.text('٠')),
      findsOneWidget,
    );
    expect((cubit.state as TasbeehLoaded).items.first.count, 0);
  });

  testWidgets('holds up at 200% text scale', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final cubit = TasbeehCubit(
      repository: repository,
      settingsRepository: FakeAdhkarSettingsRepository(),
    );
    addTearDown(cubit.close);
    await cubit.load();
    final reminder = TasbeehReminderCubit(
      repository: FakeTasbeehReminderRepository(),
      notifications: FakeNotificationService(),
    );
    addTearDown(reminder.close);

    await pumpApp(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider<TasbeehCubit>.value(value: cubit),
          BlocProvider<TasbeehReminderCubit>.value(value: reminder),
        ],
        child: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: TasbeehView(
              onListPressed: () {},
              onCreatePressed: () {},
              onEditPressed: (_) {},
              onDeletePressed: (_) {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('سبحان الله وبحمده'), findsOneWidget);
    expect(find.byKey(const ValueKey('tasbeeh_count_area_1')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/core/widgets/controls/app_arrow_button.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';
import 'package:sana/features/adhkar/domain/entities/saved_tasbeeh.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_progress.dart';
import 'package:sana/features/adhkar/domain/services/volume_direction.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_state.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh_reminder/tasbeeh_reminder_cubit.dart';
import 'package:sana/features/adhkar/presentation/views/tasbeeh_view.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_bead_string.dart';

import '../../../../helpers/fake_adhkar_settings_repository.dart';
import '../../../../helpers/fake_notification_service.dart';
import '../../../../helpers/fake_tasbeeh_reminder_repository.dart';
import '../../../../helpers/fake_tasbeeh_repository.dart';
import '../../../../helpers/fake_volume_buttons_service.dart';
import '../../../../helpers/pump_app.dart';

void main() {
  late FakeTasbeehRepository repository;
  setUp(() {
    repository = FakeTasbeehRepository(
      saved: const SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'Ø³Ø¨Ø­Ø§Ù† Ø§Ù„Ù„Ù‡ ÙˆØ¨Ø­Ù…Ø¯Ù‡', targetCount: 3)],
        selectedId: 1,
      ),
    );
  });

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
          builder: (context, state) => const Scaffold(body: Text('Ù‡ÙˆÙ…')),
        ),
        GoRoute(
          path: '/tasbeeh',
          builder: (context, state) => MultiBlocProvider(
            providers: [
              BlocProvider<TasbeehCubit>.value(value: cubit),
              BlocProvider<TasbeehReminderCubit>.value(value: reminder),
            ],
            child: TasbeehView(),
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
    // The bones mirror the loaded layout: stats card.
    expect(find.byKey(const ValueKey('tasbeeh_stat_today')), findsOneWidget);
  });

  testWidgets('shows the selected zikr and counts on tap', (tester) async {
    await pumpView(tester);

    expect(find.text('Ø³Ø¨Ø­Ø§Ù† Ø§Ù„Ù„Ù‡ ÙˆØ¨Ø­Ù…Ø¯Ù‡'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('tasbeeh_count_area_1')),
        matching: find.text('Ù '),
      ),
      findsOneWidget,
    );
    expect(find.text('/ Ù£'), findsOneWidget);
    expect(find.byType(TasbeehBeadString), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tasbeeh_count_area_1')));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const ValueKey('tasbeeh_count_area_1')),
        matching: find.text('Ù¡'),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'dragging the bead string forward increments once and backward decrements once',
    (tester) async {
      final cubit = await pumpView(tester);
      final area = find.byKey(const ValueKey('tasbeeh_count_area_1'));

      // Even a long downward drag increments by strictly ONE count.
      await tester.drag(area, const Offset(0, 180));
      await tester.pumpAndSettle();
      expect((cubit.state as TasbeehLoaded).selected?.count, 1);

      // Even a long upward drag decrements by strictly ONE count.
      await tester.drag(area, const Offset(0, -180));
      await tester.pumpAndSettle();
      expect((cubit.state as TasbeehLoaded).selected?.count, 0);
    },
  );

  testWidgets('back from a directly opened tasbih route lands home', (
    tester,
  ) async {
    await pumpView(tester);

    await tester.tap(find.byType(AppArrowButton));
    await tester.pumpAndSettle();

    expect(find.text('Ù‡ÙˆÙ…'), findsOneWidget);
  });

  testWidgets('long text scrolls inside the card', (tester) async {
    repository = FakeTasbeehRepository(
      saved: SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'Ø³Ø¨Ø­Ø§Ù† Ø§Ù„Ù„Ù‡ ÙˆØ¨Ø­Ù…Ø¯Ù‡ ' * 200)],
        selectedId: 1,
      ),
    );
    await pumpView(tester);

    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(scrollable.position.maxScrollExtent, greaterThan(0));
  });

  testWidgets('list action fires from the list button', (tester) async {
    await pumpView(tester);

    await tester.tap(find.byIcon(AppIcons.listAdd));
    await tester.pumpAndSettle();
  });

  testWidgets('the settings button opens the shared settings sheet', (
    tester,
  ) async {
    await pumpView(tester);

    await tester.tap(find.byIcon(AppIcons.settings));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('adhkar_font_preview')), findsOneWidget);
  });

  testWidgets('the reminder entry opens the reminder sheet', (tester) async {
    await pumpView(tester);

    await tester.tap(find.byIcon(AppIcons.clock));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('tasbeeh_reminder_toggle')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('tasbeeh_reminder_time')), findsOneWidget);
    expect(find.text('Ø­ÙØ¸'), findsOneWidget);
  });

  testWidgets('tapping the dhikr text opens the item actions sheet', (
    tester,
  ) async {
    await pumpView(tester);

    await tester.tap(find.byKey(const ValueKey('tasbeeh_active_text')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('tasbeeh_item_edit_action')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('tasbeeh_item_delete_action')),
      findsOneWidget,
    );
  });

  testWidgets('the stats row shows above the tasbeeh card', (tester) async {
    repository = FakeTasbeehRepository(
      saved: const SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'Ø³Ø¨Ø­Ø§Ù† Ø§Ù„Ù„Ù‡')],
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
    expect(find.text('Ø§Ù„ÙŠÙˆÙ…'), findsOneWidget);
    expect(find.text('Ø£ÙØ¶Ù„ ÙŠÙˆÙ…'), findsOneWidget);
    expect(find.text('Ø£ÙŠØ§Ù… Ù…ØªØªØ§Ù„ÙŠØ©'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('tasbeeh_stat_today')),
        matching: find.text('Ù¥'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('tasbeeh_stat_best')),
        matching: find.text('Ù¨'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a free-counting item never shows the item goal dialog', (
    tester,
  ) async {
    repository = FakeTasbeehRepository(
      saved: const SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'Ø°ÙƒØ±')],
        selectedId: 1,
      ),
    );
    await pumpView(tester);

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const ValueKey('tasbeeh_count_area_1')));
      await tester.pumpAndSettle();
    }

    expect(find.text('Ø®Ù„ØµØª Ù‡Ø¯Ù Ø§Ù„Ø³Ø¨Ø­Ø©'), findsNothing);
  });

  testWidgets('reaching an item target shows its dialog and starts a round', (
    tester,
  ) async {
    repository = FakeTasbeehRepository(
      saved: const SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'Ø°ÙƒØ±', targetCount: 2)],
        selectedId: 1,
      ),
    );
    final cubit = await pumpView(tester, now: () => DateTime(2026, 12, 19));

    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byKey(const ValueKey('tasbeeh_count_area_1')));
      await tester.pumpAndSettle();
    }
    expect(find.text('Ø®Ù„ØµØª Ù‡Ø¯Ù Ø§Ù„Ø³Ø¨Ø­Ø©'), findsOneWidget);
    expect(find.textContaining('Ø°ÙƒØ±'), findsWidgets);
    expect(find.text('Ø¬ÙˆÙ„Ø© Ø¬Ø¯ÙŠØ¯Ø©'), findsOneWidget);

    await tester.tap(find.text('Ø¬ÙˆÙ„Ø© Ø¬Ø¯ÙŠØ¯Ø©'));
    await tester.pumpAndSettle();

    expect(find.text('Ø®Ù„ØµØª Ù‡Ø¯Ù Ø§Ù„Ø³Ø¨Ø­Ø©'), findsNothing);
    var state = cubit.state as TasbeehLoaded;
    expect(state.selected?.count, 0);
    expect(state.progress.todayCount, 2);
    expect(state.itemGoalReachedSignal, 1);

    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byKey(const ValueKey('tasbeeh_count_area_1')));
      await tester.pumpAndSettle();
    }
    expect(find.text('Ø®Ù„ØµØª Ù‡Ø¯Ù Ø§Ù„Ø³Ø¨Ø­Ø©'), findsOneWidget);
    state = cubit.state as TasbeehLoaded;
    expect(state.itemGoalReachedSignal, 2);
  });

  testWidgets('closing the item dialog leaves the counter running', (
    tester,
  ) async {
    repository = FakeTasbeehRepository(
      saved: const SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'Ø°ÙƒØ±', targetCount: 2)],
        selectedId: 1,
      ),
    );
    final cubit = await pumpView(tester, now: () => DateTime(2026, 12, 19));
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byKey(const ValueKey('tasbeeh_count_area_1')));
      await tester.pumpAndSettle();
    }
    expect(find.text('Ø®Ù„ØµØª Ù‡Ø¯Ù Ø§Ù„Ø³Ø¨Ø­Ø©'), findsOneWidget);

    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();
    expect(find.text('Ø®Ù„ØµØª Ù‡Ø¯Ù Ø§Ù„Ø³Ø¨Ø­Ø©'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('tasbeeh_count_area_1')));
    await tester.pumpAndSettle();

    final state = cubit.state as TasbeehLoaded;
    expect(state.selected?.count, 1);
    expect(state.itemGoalReachedSignal, 1);
    expect(find.text('Ø®Ù„ØµØª Ù‡Ø¯Ù Ø§Ù„Ø³Ø¨Ø­Ø©'), findsNothing);
  });

  testWidgets('volume buttons keep counting while the item dialog is open', (
    tester,
  ) async {
    final volume = FakeVolumeButtonsService();
    addTearDown(volume.dispose);
    repository = FakeTasbeehRepository(
      saved: const SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'Ø°ÙƒØ±', targetCount: 2)],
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
    expect(find.text('Ø®Ù„ØµØª Ù‡Ø¯Ù Ø§Ù„Ø³Ø¨Ø­Ø©'), findsOneWidget);

    volume.controller.add(VolumeDirection.up);
    await tester.pumpAndSettle();

    expect(find.text('Ø®Ù„ØµØª Ù‡Ø¯Ù Ø§Ù„Ø³Ø¨Ø­Ø©'), findsOneWidget);
    expect((cubit.state as TasbeehLoaded).progress.todayCount, 3);
  });

  testWidgets('a failed item round keeps the dialog and reports an error', (
    tester,
  ) async {
    repository = FakeTasbeehRepository(
      saved: const SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'Ø°ÙƒØ±', targetCount: 2)],
        selectedId: 1,
      ),
    );
    final cubit = await pumpView(tester, now: () => DateTime(2026, 12, 19));
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byKey(const ValueKey('tasbeeh_count_area_1')));
      await tester.pumpAndSettle();
    }
    repository.writeFailure = const UnknownFailure();

    await tester.tap(find.text('Ø¬ÙˆÙ„Ø© Ø¬Ø¯ÙŠØ¯Ø©'));
    await tester.pumpAndSettle();

    expect(find.text('Ø®Ù„ØµØª Ù‡Ø¯Ù Ø§Ù„Ø³Ø¨Ø­Ø©'), findsOneWidget);
    expect(find.text('Ø­Ø¯Ø« Ø®Ø·Ø£ ØºÙŠØ± Ù…ØªÙˆÙ‚Ø¹'), findsOneWidget);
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
        items: [TasbeehItem(id: 1, text: 'Ø°ÙƒØ±', count: 3)],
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
      find.descendant(of: todayCell, matching: find.text('Ù£')),
      findsOneWidget,
    );

    clock = DateTime(2026, 12, 20, 0, 1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: todayCell, matching: find.text('Ù ')),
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
            child: TasbeehView(),
          ),
        ),
      ),
    );

    expect(find.text('Ø³Ø¨Ø­Ø§Ù† Ø§Ù„Ù„Ù‡ ÙˆØ¨Ø­Ù…Ø¯Ù‡'), findsOneWidget);
    expect(find.byKey(const ValueKey('tasbeeh_count_area_1')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}


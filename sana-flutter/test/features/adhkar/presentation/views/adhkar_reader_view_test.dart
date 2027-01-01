import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/core/widgets/controls/app_arrow_button.dart';

import '../../../../helpers/fake_adhkar_repository.dart';

import 'package:sana/features/adhkar/domain/entities/custom_azkar_data.dart';

import '../../../../helpers/fake_adhkar_settings_repository.dart';
import '../../../../helpers/fake_custom_azkar_repository.dart';
import '../../../../helpers/fake_favorites_repository.dart';
import '../../../../helpers/fake_notification_service.dart';
import '../../../../helpers/fake_reminders_repository.dart';

import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_group.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_shelf.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_surah.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_repository.dart';
import 'package:sana/features/adhkar/presentation/cubits/reader/reader_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/reader/reader_state.dart';
import 'package:sana/features/adhkar/presentation/cubits/reminder/reminder_cubit.dart';
import 'package:sana/features/adhkar/presentation/views/adhkar_reader_view.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_item.dart';

import '../../../../helpers/pump_app.dart';

const _categoryKey = 'morning_evening';
const _category = AzkarCategory(
  key: _categoryKey,
  title: 'Ø£Ø°ÙƒØ§Ø± Ø§Ù„ØµØ¨Ø§Ø­ ÙˆØ§Ù„Ù…Ø³Ø§Ø¡',
  cardTitle: 'Ø§Ù„ØµØ¨Ø§Ø­ ÙˆØ§Ù„Ù…Ø³Ø§Ø¡',
);

const _items = [
  AzkarItem(id: '1', text: 'Ø£ØµØ¨Ø­Ù†Ø§ ÙˆØ£ØµØ¨Ø­ Ø§Ù„Ù…Ù„Ùƒ Ù„Ù„Ù‡', targetCount: 2),
  AzkarItem(id: '2', text: 'Ø§Ù„Ù„Ù‡Ù… Ø¨Ùƒ Ø£ØµØ¨Ø­Ù†Ø§', targetCount: 1),
];

final class _StubRepository implements AdhkarRepository {
  Failure? failure;

  @override
  Future<Result<List<AzkarCategory>>> getCategories() async {
    return const Success([_category]);
  }

  @override
  Future<Result<List<AzkarItem>>> getItems(String categoryKey) async {
    final failure = this.failure;
    if (failure != null) return FailureResult(failure);
    return const Success(_items);
  }

  @override
  Future<Result<List<AzkarGroup>>> getGroups() async => const Success([]);

  @override
  Future<Result<List<AzkarShelf>>> getShelves() async => const Success([]);

  @override
  Future<Result<List<AzkarSurah>>> getQuranSurahs() async => const Success([]);
}

GoRouter _router(ReaderCubit cubit, {required bool readerFirst}) => GoRouter(
  initialLocation: readerFirst ? '/reader' : '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) =>
          const Scaffold(body: Center(child: Text('Ù‡ÙˆÙ…'))),
    ),
    GoRoute(
      path: '/reader',
      builder: (context, state) => MultiBlocProvider(
        providers: [
          BlocProvider<ReaderCubit>.value(value: cubit),
          BlocProvider<CategoriesCubit>(
            create: (_) => CategoriesCubit(
              FakeAdhkarRepository(
                itemsByKey: {_categoryKey: _items},
                categories: const [_category],
              ),
              FakeFavoritesRepository(),
              FakeCustomAzkarRepository(),
            )..load(),
          ),
        ],
        child: AdhkarReaderView(categoryKey: _categoryKey),
      ),
    ),
    GoRoute(
      path: '/editor/:categoryKey',
      name: 'adhkarEditor',
      builder: (context, state) => const Scaffold(body: Text('Ù…Ø­Ø±Ø± Ø§Ù„Ù‚Ø³Ù…')),
    ),
  ],
);

void main() {
  GetIt.instance.registerSingleton<ReminderCubit>(
    ReminderCubit(
      repository: FakeRemindersRepository(),
      notifications: FakeNotificationService(),
    ),
  );
  Future<void> tapResetAction(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('adhkar_reset_0')));
    await tester.pumpAndSettle();
  }

  ReaderCubit makeCubit({
    List<AzkarItem> items = _items,
    AdhkarRepository? repository,
    FakeCustomAzkarRepository? custom,
  }) {
    return ReaderCubit(
      repository:
          repository ??
          FakeAdhkarRepository(
            itemsByKey: {_categoryKey: items},
            categories: const [_category],
          ),
      settingsRepository: FakeAdhkarSettingsRepository(),
      hapticFeedback: (_) async {},
      customRepository: custom,
    );
  }

  Future<ReaderCubit> loadedCubit({
    List<AzkarItem> items = _items,
    AdhkarRepository? repository,
    FakeCustomAzkarRepository? custom,
  }) async {
    final cubit = makeCubit(
      items: items,
      repository: repository,
      custom: custom,
    );
    addTearDown(cubit.close);
    await cubit.load(_categoryKey);
    return cubit;
  }

  Future<void> pumpView(
    WidgetTester tester,
    ReaderCubit cubit, {
    bool settle = true,
  }) async {
    final router = _router(cubit, readerFirst: true);
    await pumpRouterApp(tester, router);
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  Future<void> pumpPushedView(WidgetTester tester, ReaderCubit cubit) async {
    final router = _router(cubit, readerFirst: false);
    await pumpRouterApp(tester, router);
    router.push('/reader');
    await tester.pumpAndSettle();
  }

  String counterText(WidgetTester tester, [int card = 0]) {
    final text = tester.widget<Text>(
      find.descendant(
        of: find.descendant(
          of: find.byType(AdhkarReaderItem).at(card),
          matching: find.byKey(const ValueKey('adhkar_count_area_0')),
        ),
        matching: find.byType(Text),
      ),
    );
    return text.data ?? text.textSpan?.toPlainText() ?? '';
  }

  testWidgets('shows the loading skeleton before data arrives', (tester) async {
    final cubit = makeCubit();
    addTearDown(cubit.close);

    await pumpView(tester, cubit, settle: false);

    expect(find.byType(AppSkeleton), findsOneWidget);
  });

  testWidgets('shows every zikr with its virtue', (tester) async {
    await pumpView(tester, await loadedCubit());

    expect(find.text('Ø£ØµØ¨Ø­Ù†Ø§ ÙˆØ£ØµØ¨Ø­ Ø§Ù„Ù…Ù„Ùƒ Ù„Ù„Ù‡'), findsOneWidget);
    expect(find.text('Ø§Ù„Ù„Ù‡Ù… Ø¨Ùƒ Ø£ØµØ¨Ø­Ù†Ø§'), findsOneWidget);
    expect(find.byType(AppDivider), findsWidgets);
  });

  testWidgets('counting an item completes it and focuses the next', (
    tester,
  ) async {
    final cubit = await loadedCubit();
    await pumpView(tester, cubit);
    final firstTap = find.descendant(
      of: find.byType(AdhkarReaderItem).first,
      matching: find.byKey(const ValueKey('adhkar_count_area_0')),
    );

    await tester.tap(firstTap);
    await tester.pumpAndSettle();
    await tester.tap(firstTap);
    await tester.pumpAndSettle();

    final state = cubit.state as ReaderLoaded;
    expect(state.counts, [2, 0]);
    expect(state.currentIndex, 1);
  });

  testWidgets('tapping a completed item keeps counting above its target', (
    tester,
  ) async {
    final cubit = await loadedCubit();
    await pumpView(tester, cubit);
    final tap = find.descendant(
      of: find.byType(AdhkarReaderItem).first,
      matching: find.byKey(const ValueKey('adhkar_count_area_0')),
    );

    await tester.tap(tap);
    await tester.pumpAndSettle();
    await tester.tap(tap);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('adhkar_counter_done')), findsOneWidget);

    await tester.tap(tap);
    await tester.pumpAndSettle();
    expect(counterText(tester), 'Ù£ / Ù¢');
    await tester.tap(tap);
    await tester.pumpAndSettle();
    expect(counterText(tester), 'Ù¤ / Ù¢');

    final state = cubit.state as ReaderLoaded;
    expect(state.counts, [4, 0]);
    expect(state.currentIndex, 0);
    expect(find.text('Ø£ØµØ¨Ø­Ù†Ø§ ÙˆØ£ØµØ¨Ø­ Ø§Ù„Ù…Ù„Ùƒ Ù„Ù„Ù‡'), findsOneWidget);
  });

  testWidgets('decrement and reset adjust the current counter', (tester) async {
    await pumpView(
      tester,
      await loadedCubit(
        items: const [AzkarItem(id: '1', text: 'Ø°ÙƒØ±', targetCount: 3)],
      ),
    );
    expect(counterText(tester), 'Ù  / Ù£');

    await tester.tap(find.byKey(const ValueKey('adhkar_count_area_0')));
    await tester.pumpAndSettle();
    expect(counterText(tester), 'Ù¡ / Ù£');

    await tester.tap(find.byKey(const ValueKey('adhkar_decrement_0')));
    await tester.pumpAndSettle();
    expect(counterText(tester), 'Ù  / Ù£');

    await tester.tap(find.byKey(const ValueKey('adhkar_count_area_0')));
    await tester.tap(find.byKey(const ValueKey('adhkar_count_area_0')));
    await tester.pumpAndSettle();
    expect(counterText(tester), 'Ù¢ / Ù£');

    await tapResetAction(tester);
    expect(find.text('ØªØµÙÙŠØ± Ø§Ù„Ø¹Ø¯Ø§Ø¯ØŸ'), findsOneWidget);
    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();
    expect(counterText(tester), 'Ù¢ / Ù£');

    await tapResetAction(tester);
    await tester.tap(find.text('ØªØµÙÙŠØ±'));
    await tester.pumpAndSettle();
    expect(counterText(tester), 'Ù  / Ù£');
  });

  testWidgets('the reading counter shows a large remaining count compactly', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpView(
      tester,
      await loadedCubit(
        items: const [AzkarItem(id: '1', text: 'Ø°ÙƒØ±', targetCount: 12345)],
      ),
    );

    expect(counterText(tester), 'Ù  / Ù¡Ù¢Ù«Ù£ Ø£Ù„Ù');
    final node = tester.getSemantics(
      find.byKey(const ValueKey('adhkar_count_area_0')),
    );
    expect(node.value, 'Ù  / Ù¡Ù¢Ù£Ù¤Ù¥');
    expect(find.bySemanticsLabel('Ù¡Ù¢Ù«Ù£ Ø£Ù„Ù'), findsNothing);
    semantics.dispose();
  });

  testWidgets('there is no previous/next header', (tester) async {
    await pumpView(tester, await loadedCubit());

    expect(find.byKey(const ValueKey('adhkar_previous')), findsNothing);
    expect(find.byKey(const ValueKey('adhkar_next')), findsNothing);
  });

  testWidgets('options opens the menu with settings and edit', (tester) async {
    await pumpView(tester, await loadedCubit());

    await tester.tap(find.byIcon(AppIcons.more));
    await tester.pumpAndSettle();

    expect(find.text('Ø§Ù„Ø¥Ø¹Ø¯Ø§Ø¯Ø§Øª'), findsOneWidget);
    expect(find.text('ØªØ¹Ø¯ÙŠÙ„ Ø§Ù„Ù‚Ø³Ù…'), findsOneWidget);
    expect(find.byKey(const ValueKey('reader_menu_delete')), findsNothing);
    expect(find.byKey(const ValueKey('reader_menu_restore')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('reader_menu_edit')));
    await tester.pumpAndSettle();
  });

  testWidgets('the settings entry opens the shared settings sheet', (
    tester,
  ) async {
    await pumpView(tester, await loadedCubit());

    await tester.tap(find.byIcon(AppIcons.more));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ø§Ù„Ø¥Ø¹Ø¯Ø§Ø¯Ø§Øª'));
    await tester.pumpAndSettle();

    expect(find.text('Ø§Ù„Ø§Ù‡ØªØ²Ø§Ø² Ø¹Ù†Ø¯ Ø§Ù„Ø¹Ø¯Ù‘'), findsOneWidget);
    expect(find.text('Ø§Ù„Ø¹Ø¯Ù‘ Ø¨Ø£Ø²Ø±Ø§Ø± Ø§Ù„ØµÙˆØª'), findsOneWidget);
    expect(find.text('Ø­Ø¬Ù… Ø§Ù„Ø®Ø·'), findsOneWidget);
  });

  testWidgets('custom categories offer delete, which confirms first', (
    tester,
  ) async {
    final custom = FakeCustomAzkarRepository(
      saved: const CustomAzkarData(
        customCategories: [
          CustomCategory(
            category: AzkarCategory(
              key: _categoryKey,
              title: 'Ø£Ø°ÙƒØ§Ø±ÙŠ',
              cardTitle: 'Ø£Ø°ÙƒØ§Ø±ÙŠ',
            ),
            items: _items,
          ),
        ],
      ),
    );
    final cubit = await loadedCubit(custom: custom);
    // Pushed over the home, like the real app, so deleting can leave it.
    await pumpPushedView(tester, cubit);

    await tester.tap(find.byIcon(AppIcons.more));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reader_menu_delete')));
    await tester.pumpAndSettle();

    expect(find.text('Ø­Ø°Ù Ø§Ù„Ù‚Ø³Ù…ØŸ'), findsOneWidget);

    await tester.tap(find.text('Ø­Ø°Ù'));
    await tester.pumpAndSettle();

    expect(custom.saved.customCategories, isEmpty);
  });

  testWidgets('edited built-in categories offer restore', (tester) async {
    final custom = FakeCustomAzkarRepository(
      saved: const CustomAzkarData(
        builtInEdits: {
          _categoryKey: BuiltInEdit(targetOverrides: {'1': 5}),
        },
      ),
    );
    final cubit = await loadedCubit(custom: custom);
    await pumpView(tester, cubit);

    await tester.tap(find.byIcon(AppIcons.more));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('reader_menu_restore')), findsOneWidget);
    expect(find.byKey(const ValueKey('reader_menu_delete')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('reader_menu_restore')));
    await tester.pumpAndSettle();
    expect(find.text('Ø§Ø³ØªØ¹Ø§Ø¯Ø© Ø§Ù„Ø£ØµÙ„ØŸ'), findsOneWidget);

    await tester.tap(find.text('Ø§Ø³ØªØ¹Ø§Ø¯Ø©'));
    await tester.pumpAndSettle();

    expect(custom.saved.builtInEdits, isEmpty);
  });

  testWidgets('long zikr text grows the list instead of an inner card', (
    tester,
  ) async {
    await pumpView(
      tester,
      await loadedCubit(
        items: [
          AzkarItem(id: '1', text: 'Ø³Ø¨Ø­Ø§Ù† Ø§Ù„Ù„Ù‡ ÙˆØ¨Ø­Ù…Ø¯Ù‡ ' * 200, targetCount: 1),
        ],
      ),
    );

    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    expect(scrollable.position.maxScrollExtent, greaterThan(0));
  });

  testWidgets('completing everything offers exit but keeps the reader open', (
    tester,
  ) async {
    final cubit = await loadedCubit(
      items: const [AzkarItem(id: '1', text: 'Ø°ÙƒØ± ÙˆØ§Ø­Ø¯', targetCount: 1)],
    );
    await pumpPushedView(tester, cubit);

    await tester.tap(find.byKey(const ValueKey('adhkar_count_area_0')));
    await tester.pumpAndSettle();

    expect(find.byType(AdhkarReaderView), findsOneWidget);
    expect(find.text('ØªÙ… Ø¥ØªÙ…Ø§Ù… Ø§Ù„Ø£Ø°ÙƒØ§Ø±'), findsOneWidget);
    expect(find.text('Ø®Ø±ÙˆØ¬'), findsWidgets);

    // Closing from the header keeps the reader and counting freely.
    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();
    expect(find.text('ØªÙ… Ø¥ØªÙ…Ø§Ù… Ø§Ù„Ø£Ø°ÙƒØ§Ø±'), findsNothing);
    expect(find.byType(AdhkarReaderView), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('adhkar_count_area_0')));
    await tester.pumpAndSettle();
    expect(cubit.state, isA<ReaderLoaded>());
    expect((cubit.state as ReaderLoaded).counts.first, 2);
  });

  testWidgets('the completion dialog can exit the reader', (tester) async {
    final cubit = await loadedCubit(
      items: const [AzkarItem(id: '1', text: 'Ø°ÙƒØ± ÙˆØ§Ø­Ø¯', targetCount: 1)],
    );
    await pumpPushedView(tester, cubit);

    await tester.tap(find.byKey(const ValueKey('adhkar_count_area_0')));
    await tester.pumpAndSettle();
    expect(find.text('ØªÙ… Ø¥ØªÙ…Ø§Ù… Ø§Ù„Ø£Ø°ÙƒØ§Ø±'), findsOneWidget);

    await tester.tap(find.text('Ø®Ø±ÙˆØ¬').last);
    await tester.pumpAndSettle();

    expect(find.byType(AdhkarReaderView), findsNothing);
  });

  testWidgets('exiting without progress leaves immediately', (tester) async {
    await pumpPushedView(tester, await loadedCubit());

    await tester.tap(find.byType(AppArrowButton));
    await tester.pumpAndSettle();

    expect(find.byType(AdhkarReaderView), findsNothing);
    expect(find.text('Ø¥Ù†Ù‡Ø§Ø¡ Ø§Ù„Ù‚Ø±Ø§Ø¡Ø©ØŸ'), findsNothing);
  });

  testWidgets('exiting with progress asks for confirmation', (tester) async {
    await pumpPushedView(tester, await loadedCubit());
    await tester.tap(
      find.descendant(
        of: find.byType(AdhkarReaderItem).first,
        matching: find.byKey(const ValueKey('adhkar_count_area_0')),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AppArrowButton));
    await tester.pumpAndSettle();
    expect(find.text('Ø¥Ù†Ù‡Ø§Ø¡ Ø§Ù„Ù‚Ø±Ø§Ø¡Ø©ØŸ'), findsOneWidget);

    // The header X is the only way to stay now that the cancel button is gone.
    await tester.tap(find.byTooltip('Ø§Ø³ØªÙ…Ø±Ø§Ø±'));
    await tester.pumpAndSettle();
    expect(find.byType(AdhkarReaderView), findsOneWidget);

    await tester.tap(find.byType(AppArrowButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ø®Ø±ÙˆØ¬'));
    await tester.pumpAndSettle();
    expect(find.byType(AdhkarReaderView), findsNothing);
  });

  testWidgets('failure shows the error state and retry reloads', (
    tester,
  ) async {
    final repository = _StubRepository()..failure = const UnknownFailure();
    await pumpView(tester, await loadedCubit(repository: repository));

    expect(find.text('Ø­Ø¯Ø« Ø®Ø·Ø£'), findsOneWidget);
    expect(find.text('Ø­Ø¯Ø« Ø®Ø·Ø£ ØºÙŠØ± Ù…ØªÙˆÙ‚Ø¹'), findsOneWidget);

    repository.failure = null;
    await tester.tap(find.text('Ø­Ø§ÙˆÙ„ Ù…Ø±Ø© Ø£Ø®Ø±Ù‰'));
    await tester.pumpAndSettle();

    expect(find.text('Ø£ØµØ¨Ø­Ù†Ø§ ÙˆØ£ØµØ¨Ø­ Ø§Ù„Ù…Ù„Ùƒ Ù„Ù„Ù‡'), findsOneWidget);
  });

  testWidgets('empty category shows the empty state with a back action', (
    tester,
  ) async {
    await pumpPushedView(tester, await loadedCubit(items: const []));

    expect(find.text('Ù„Ø§ ØªÙˆØ¬Ø¯ Ø£Ø°ÙƒØ§Ø± ÙÙŠ Ù‡Ø°Ø§ Ø§Ù„Ù‚Ø³Ù…'), findsOneWidget);

    await tester.tap(find.text('Ø±Ø¬ÙˆØ¹'));
    await tester.pumpAndSettle();

    expect(find.byType(AdhkarReaderView), findsNothing);
  });

  testWidgets('loaded reader meets tap-target guidelines', (tester) async {
    await pumpView(tester, await loadedCubit());

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  });

  testWidgets('holds up at 200% text scale', (tester) async {
    final cubit = await loadedCubit();
    await pumpApp(
      tester,
      BlocProvider<ReaderCubit>.value(
        value: cubit,
        child: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: AdhkarReaderView(categoryKey: _categoryKey),
          ),
        ),
      ),
    );

    expect(find.text('Ø£ØµØ¨Ø­Ù†Ø§ ÙˆØ£ØµØ¨Ø­ Ø§Ù„Ù…Ù„Ùƒ Ù„Ù„Ù‡'), findsOneWidget);
  });

  testWidgets('completing an item scrolls to the next incomplete', (
    tester,
  ) async {
    final items = [
      for (var i = 1; i <= 12; i++)
        AzkarItem(id: '$i', text: 'Ø°ÙƒØ± Ø±Ù‚Ù… $i ' * 6, targetCount: 1),
    ];
    await pumpView(tester, await loadedCubit(items: items));
    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    expect(scrollable.position.pixels, 0);

    await tester.tap(
      find.descendant(
        of: find.byType(AdhkarReaderItem).first,
        matching: find.byKey(const ValueKey('adhkar_count_area_0')),
      ),
    );
    await tester.pumpAndSettle();

    expect(scrollable.position.pixels, greaterThan(0));
  });
}


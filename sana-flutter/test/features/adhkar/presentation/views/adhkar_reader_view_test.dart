import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/core/widgets/controls/app_back_button.dart';

import '../../../../helpers/fake_adhkar_repository.dart';

import 'package:sana/features/adhkar/domain/entities/custom_azkar_data.dart';

import '../../../../helpers/fake_adhkar_settings_repository.dart';
import '../../../../helpers/fake_custom_azkar_repository.dart';

import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_repository.dart';
import 'package:sana/features/adhkar/presentation/cubits/reader/reader_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/reader/reader_state.dart';
import 'package:sana/features/adhkar/presentation/views/adhkar_reader_view.dart';

import '../../../../helpers/fake_adhkar_audio_player.dart';
import '../../../../helpers/pump_app.dart';

const _categoryKey = 'morning_evening';
const _category = AzkarCategory(
  key: _categoryKey,
  title: 'أذكار الصباح والمساء',
  cardTitle: 'الصباح والمساء',
);

const _items = [
  AzkarItem(
    id: 1,
    text: 'أصبحنا وأصبح الملك لله',
    targetCount: 2,
    description: 'من قالها حين يصبح كُفي',
    audioAsset: 'assets/audio/azkar/morning-evening_01.mp3',
  ),
  AzkarItem(id: 2, text: 'اللهم بك أصبحنا', targetCount: 1),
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
}

GoRouter _router(
  ReaderCubit cubit, {
  required bool readerFirst,
  Future<void> Function()? onEditPressed,
}) => GoRouter(
  initialLocation: readerFirst ? '/reader' : '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) =>
          const Scaffold(body: Center(child: Text('هوم'))),
    ),
    GoRoute(
      path: '/reader',
      builder: (context, state) => BlocProvider<ReaderCubit>.value(
        value: cubit,
        child: AdhkarReaderView(
          categoryKey: _categoryKey,
          onEditPressed: onEditPressed ?? () async {},
        ),
      ),
    ),
  ],
);

void main() {
  late FakeAdhkarAudioPlayer audio;

  setUp(() => audio = FakeAdhkarAudioPlayer());
  tearDown(() => audio.dispose());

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
      audioPlayer: audio,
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
    Future<void> Function()? onEditPressed,
  }) async {
    final router = _router(
      cubit,
      readerFirst: true,
      onEditPressed: onEditPressed,
    );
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

  String counterText(WidgetTester tester) {
    return tester
        .widget<Text>(
          find.descendant(
            of: find.byKey(const ValueKey('adhkar_counter_tap')),
            matching: find.byType(Text),
          ),
        )
        .data!;
  }

  testWidgets('shows the loading skeleton before data arrives', (tester) async {
    final cubit = makeCubit();
    addTearDown(cubit.close);

    await pumpView(tester, cubit, settle: false);

    expect(find.byType(AppSkeleton), findsOneWidget);
  });

  testWidgets('shows the zikr, virtue divider, and read progress', (
    tester,
  ) async {
    await pumpView(tester, await loadedCubit());

    expect(find.text('أصبحنا وأصبح الملك لله'), findsOneWidget);
    expect(find.text('الفضل'), findsOneWidget);
    expect(find.text('من قالها حين يصبح كُفي'), findsOneWidget);
    expect(find.byType(AppDivider), findsOneWidget);
    expect(find.text('تم قراءة 0 من 2'), findsOneWidget);
  });

  testWidgets('counting completes an item and moves to the first incomplete', (
    tester,
  ) async {
    await pumpView(tester, await loadedCubit());

    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    await tester.pumpAndSettle();
    expect(find.text('أصبحنا وأصبح الملك لله'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    await tester.pumpAndSettle();

    expect(find.text('اللهم بك أصبحنا'), findsOneWidget);
    expect(find.text('تم قراءة 1 من 2'), findsOneWidget);
  });

  testWidgets('tapping a completed item keeps counting above its target', (
    tester,
  ) async {
    final cubit = await loadedCubit();
    await pumpView(tester, cubit);
    final tap = find.byKey(const ValueKey('adhkar_counter_tap'));

    await tester.tap(tap);
    await tester.pumpAndSettle();
    await tester.tap(tap);
    await tester.pumpAndSettle();
    expect(find.text('اللهم بك أصبحنا'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('adhkar_previous')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('adhkar_counter_done')), findsOneWidget);
    expect(find.text('٣'), findsNothing);

    await tester.tap(tap);
    await tester.pumpAndSettle();
    expect(counterText(tester), '٣');
    await tester.tap(tap);
    await tester.pumpAndSettle();
    expect(counterText(tester), '٤');

    final state = cubit.state as ReaderLoaded;
    expect(state.counts, [4, 0]);
    expect(state.currentIndex, 0);
    expect(find.text('أصبحنا وأصبح الملك لله'), findsOneWidget);
    expect(find.byKey(const ValueKey('adhkar_counter_done')), findsOneWidget);
    expect(find.text('٤'), findsOneWidget);
  });

  testWidgets('decrement and reset adjust the current counter', (tester) async {
    await pumpView(
      tester,
      await loadedCubit(
        items: const [AzkarItem(id: 1, text: 'ذكر', targetCount: 3)],
      ),
    );
    expect(counterText(tester), '٣');

    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    await tester.pumpAndSettle();
    expect(counterText(tester), '٢');

    await tester.tap(find.byKey(const ValueKey('adhkar_decrement')));
    await tester.pumpAndSettle();
    expect(counterText(tester), '٣');

    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    await tester.pumpAndSettle();
    expect(counterText(tester), '١');

    await tester.tap(find.byKey(const ValueKey('adhkar_reset')));
    await tester.pumpAndSettle();
    expect(find.text('تصفير العداد؟'), findsOneWidget);
    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();
    expect(counterText(tester), '١');

    await tester.tap(find.byKey(const ValueKey('adhkar_reset')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تصفير'));
    await tester.pumpAndSettle();
    expect(counterText(tester), '٣');
  });

  testWidgets('the reading counter shows a large remaining count compactly', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpView(
      tester,
      await loadedCubit(
        items: const [AzkarItem(id: 1, text: 'ذكر', targetCount: 12345)],
      ),
    );

    expect(counterText(tester), '١٢٫٣ ألف');
    final node = tester.getSemantics(
      find.byKey(const ValueKey('adhkar_counter_tap')),
    );
    expect(node.value, 'باقي ١٢٣٤٥ من ١٢٣٤٥');
    expect(find.bySemanticsLabel('١٢٫٣ ألف'), findsNothing);
    semantics.dispose();
  });

  testWidgets('previous and next navigate between cards', (tester) async {
    await pumpView(tester, await loadedCubit());

    await tester.tap(find.byKey(const ValueKey('adhkar_next')));
    await tester.pumpAndSettle();
    expect(find.text('اللهم بك أصبحنا'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('adhkar_previous')));
    await tester.pumpAndSettle();
    expect(find.text('أصبحنا وأصبح الملك لله'), findsOneWidget);
  });

  testWidgets('copy chip copies the formatted zikr text', (tester) async {
    final calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        calls.add(call);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await pumpView(tester, await loadedCubit());
    await tester.tap(find.byKey(const ValueKey('adhkar_copy_chip')));
    await tester.pumpAndSettle();

    final copied =
        (calls
                    .firstWhere((call) => call.method == 'Clipboard.setData')
                    .arguments
                as Map<Object?, Object?>)['text']
            as String;
    expect(
      copied,
      '«أذكار الصباح والمساء»\n\n'
      '«أصبحنا وأصبح الملك لله»\n\n'
      '«الفضل: من قالها حين يصبح كُفي»',
    );
    expect(find.text('تم النسخ'), findsNothing);
  });

  testWidgets('playback chip shows for audio items and toggles playback', (
    tester,
  ) async {
    await pumpView(tester, await loadedCubit());

    await tester.tap(find.byKey(const ValueKey('adhkar_playback_chip')));
    await tester.pumpAndSettle();
    expect(audio.playCalls, hasLength(1));
    expect(audio.playCalls.single.startIndex, 0);

    audio.emitPlaying(true);
    await tester.pumpAndSettle();
    expect(find.byIcon(AppIcons.pause), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('adhkar_next')));
    await tester.pumpAndSettle();
    // The second item has no audio: no control.
    expect(find.byKey(const ValueKey('adhkar_playback_chip')), findsNothing);
  });

  testWidgets('options opens the menu with settings and edit', (tester) async {
    var edits = 0;
    await pumpView(
      tester,
      await loadedCubit(),
      onEditPressed: () async => edits++,
    );

    await tester.tap(find.byIcon(AppIcons.more));
    await tester.pumpAndSettle();

    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('تعديل القسم'), findsOneWidget);
    expect(find.byKey(const ValueKey('reader_menu_delete')), findsNothing);
    expect(find.byKey(const ValueKey('reader_menu_restore')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('reader_menu_edit')));
    await tester.pumpAndSettle();
    expect(edits, 1);
  });

  testWidgets('the settings entry opens the shared settings sheet', (
    tester,
  ) async {
    await pumpView(tester, await loadedCubit());

    await tester.tap(find.byIcon(AppIcons.more));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();

    expect(find.text('الاهتزاز عند العدّ'), findsOneWidget);
    expect(find.text('العدّ بأزرار الصوت'), findsOneWidget);
    expect(find.text('حجم الخط'), findsOneWidget);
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
              title: 'أذكاري',
              cardTitle: 'أذكاري',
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

    expect(find.text('حذف القسم؟'), findsOneWidget);

    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();

    expect(custom.saved.customCategories, isEmpty);
  });

  testWidgets('edited built-in categories offer restore', (tester) async {
    final custom = FakeCustomAzkarRepository(
      saved: const CustomAzkarData(
        builtInEdits: {
          _categoryKey: BuiltInEdit(targetOverrides: {1: 5}),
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
    expect(find.text('استعادة الأصل؟'), findsOneWidget);

    await tester.tap(find.text('استعادة'));
    await tester.pumpAndSettle();

    expect(custom.saved.builtInEdits, isEmpty);
  });

  testWidgets('long zikr text scrolls inside the card, not the screen', (
    tester,
  ) async {
    await pumpView(
      tester,
      await loadedCubit(
        items: [
          AzkarItem(id: 1, text: 'سبحان الله وبحمده ' * 200, targetCount: 1),
        ],
      ),
    );

    expect(find.byType(Scrollable), findsOneWidget);
    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(scrollable.position.maxScrollExtent, greaterThan(0));
  });

  testWidgets('completing everything offers exit but keeps the reader open', (
    tester,
  ) async {
    final cubit = await loadedCubit(
      items: const [AzkarItem(id: 1, text: 'ذكر واحد', targetCount: 1)],
    );
    await pumpPushedView(tester, cubit);

    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    await tester.pumpAndSettle();

    expect(find.byType(AdhkarReaderView), findsOneWidget);
    expect(find.text('تم إتمام الأذكار'), findsOneWidget);
    expect(find.text('خروج'), findsWidgets);

    // Closing from the header keeps the reader and counting freely.
    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();
    expect(find.text('تم إتمام الأذكار'), findsNothing);
    expect(find.byType(AdhkarReaderView), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    await tester.pumpAndSettle();
    expect(cubit.state, isA<ReaderLoaded>());
    expect((cubit.state as ReaderLoaded).counts.first, 2);
  });

  testWidgets('the completion dialog can exit the reader', (tester) async {
    final cubit = await loadedCubit(
      items: const [AzkarItem(id: 1, text: 'ذكر واحد', targetCount: 1)],
    );
    await pumpPushedView(tester, cubit);

    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    await tester.pumpAndSettle();
    expect(find.text('تم إتمام الأذكار'), findsOneWidget);

    await tester.tap(find.text('خروج').last);
    await tester.pumpAndSettle();

    expect(find.byType(AdhkarReaderView), findsNothing);
  });

  testWidgets('exiting without progress leaves immediately', (tester) async {
    await pumpPushedView(tester, await loadedCubit());

    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();

    expect(find.byType(AdhkarReaderView), findsNothing);
    expect(find.text('إنهاء القراءة؟'), findsNothing);
  });

  testWidgets('exiting with progress asks for confirmation', (tester) async {
    await pumpPushedView(tester, await loadedCubit());
    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();
    expect(find.text('إنهاء القراءة؟'), findsOneWidget);

    // The header X is the only way to stay now that the cancel button is gone.
    await tester.tap(find.byTooltip('استمرار'));
    await tester.pumpAndSettle();
    expect(find.byType(AdhkarReaderView), findsOneWidget);

    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('خروج'));
    await tester.pumpAndSettle();
    expect(find.byType(AdhkarReaderView), findsNothing);
  });

  testWidgets('failure shows the error state and retry reloads', (
    tester,
  ) async {
    final repository = _StubRepository()..failure = const UnknownFailure();
    await pumpView(tester, await loadedCubit(repository: repository));

    expect(find.text('حدث خطأ'), findsOneWidget);
    expect(find.text('حدث خطأ غير متوقع'), findsOneWidget);

    repository.failure = null;
    await tester.tap(find.text('حاول مرة أخرى'));
    await tester.pumpAndSettle();

    expect(find.text('أصبحنا وأصبح الملك لله'), findsOneWidget);
  });

  testWidgets('empty category shows the empty state with a back action', (
    tester,
  ) async {
    await pumpPushedView(tester, await loadedCubit(items: const []));

    expect(find.text('لا توجد أذكار في هذا القسم'), findsOneWidget);

    await tester.tap(find.text('رجوع'));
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
            child: AdhkarReaderView(
              categoryKey: _categoryKey,
              onEditPressed: () async {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('أصبحنا وأصبح الملك لله'), findsOneWidget);
    expect(find.text('تم قراءة 0 من 2'), findsOneWidget);
  });
}

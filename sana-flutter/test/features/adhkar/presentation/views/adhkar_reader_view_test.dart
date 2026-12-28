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
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_button.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_item.dart';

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

  Future<void> tapCounterAction(WidgetTester tester, String actionKey) async {
    await tester.tap(
      find.byKey(const ValueKey('adhkar_counter_actions')).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey(actionKey)));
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

  String counterText(WidgetTester tester, [int card = 0]) {
    return tester
        .widget<Text>(
          find.descendant(
            of: find.descendant(
              of: find.byType(AdhkarReaderItem).at(card),
              matching: find.byKey(const ValueKey('adhkar_counter_tap')),
            ),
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

  testWidgets('shows every zikr with its virtue', (tester) async {
    await pumpView(tester, await loadedCubit());

    expect(find.text('أصبحنا وأصبح الملك لله'), findsOneWidget);
    expect(find.text('اللهم بك أصبحنا'), findsOneWidget);
    expect(find.text('الفضل'), findsOneWidget);
    expect(find.text('من قالها حين يصبح كُفي'), findsOneWidget);
    expect(find.byType(AppDivider), findsWidgets);
  });

  testWidgets('counting an item completes it and focuses the next', (
    tester,
  ) async {
    final cubit = await loadedCubit();
    await pumpView(tester, cubit);
    final firstTap = find.descendant(
      of: find.byType(AdhkarReaderItem).first,
      matching: find.byKey(const ValueKey('adhkar_counter_tap')),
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
      matching: find.byKey(const ValueKey('adhkar_counter_tap')),
    );

    await tester.tap(tap);
    await tester.pumpAndSettle();
    await tester.tap(tap);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('adhkar_counter_done')), findsOneWidget);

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

    await tapCounterAction(tester, 'adhkar_reset');
    expect(find.text('تصفير العداد؟'), findsOneWidget);
    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();
    expect(counterText(tester), '١');

    await tapCounterAction(tester, 'adhkar_reset');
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

  testWidgets('there is no previous/next header', (tester) async {
    await pumpView(tester, await loadedCubit());

    expect(find.byKey(const ValueKey('adhkar_previous')), findsNothing);
    expect(find.byKey(const ValueKey('adhkar_next')), findsNothing);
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
    await tapCounterAction(tester, 'adhkar_copy_0');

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

  testWidgets('the audio action shows for audio items and toggles playback', (
    tester,
  ) async {
    await pumpView(tester, await loadedCubit());

    await tapCounterAction(tester, 'adhkar_playback_0');
    expect(audio.playCalls, hasLength(1));
    expect(audio.playCalls.single.startIndex, 0);

    audio.emitPlaying(true);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('adhkar_counter_actions')).first,
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(AppIcons.pause), findsOneWidget);

    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('adhkar_counter_actions')).at(1),
    );
    await tester.pumpAndSettle();
    // The second item has no audio: no control.
    expect(find.byKey(const ValueKey('adhkar_playback_1')), findsNothing);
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

  testWidgets('long zikr text grows the list instead of an inner card', (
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

    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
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
    await tester.tap(
      find.descendant(
        of: find.byType(AdhkarReaderItem).first,
        matching: find.byKey(const ValueKey('adhkar_counter_tap')),
      ),
    );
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

  testWidgets('counter action targets never overlap', (tester) async {
    await pumpView(tester, await loadedCubit());

    final rects = [
      for (final button in tester.widgetList<AdhkarCounterButton>(
        find.byType(AdhkarCounterButton),
      ))
        tester.getRect(find.byWidget(button)),
    ];

    expect(rects.length, greaterThanOrEqualTo(4));
    for (var i = 0; i < rects.length; i++) {
      for (var j = i + 1; j < rects.length; j++) {
        expect(
          rects[i].overlaps(rects[j]),
          isFalse,
          reason: 'action $i overlaps action $j: ${rects[i]} / ${rects[j]}',
        );
      }
    }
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
  });

  testWidgets('completing an item scrolls to the next incomplete', (
    tester,
  ) async {
    final items = [
      for (var i = 1; i <= 12; i++)
        AzkarItem(id: i, text: 'ذكر رقم $i ' * 6, targetCount: 1),
    ];
    await pumpView(tester, await loadedCubit(items: items));
    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    expect(scrollable.position.pixels, 0);

    await tester.tap(
      find.descendant(
        of: find.byType(AdhkarReaderItem).first,
        matching: find.byKey(const ValueKey('adhkar_counter_tap')),
      ),
    );
    await tester.pumpAndSettle();

    expect(scrollable.position.pixels, greaterThan(0));
  });
}

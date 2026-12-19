import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/features/adhkar/domain/entities/saved_tasbeeh.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_state.dart';
import 'package:sana/features/adhkar/presentation/views/tasbeeh_view.dart';

import '../../../../helpers/fake_adhkar_settings_repository.dart';
import '../../../../helpers/fake_tasbeeh_repository.dart';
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

  Future<TasbeehCubit> pumpView(
    WidgetTester tester, {
    bool load = true,
    bool settle = true,
  }) async {
    final cubit = TasbeehCubit(
      repository: repository,
      settingsRepository: FakeAdhkarSettingsRepository(),
    );
    addTearDown(cubit.close);
    if (load) await cubit.load();
    final router = GoRouter(
      initialLocation: '/tasbeeh',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(body: Text('هوم')),
        ),
        GoRoute(
          path: '/tasbeeh',
          builder: (context, state) => BlocProvider<TasbeehCubit>.value(
            value: cubit,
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
    // The bones mirror the loaded layout, actions row included.
    expect(find.byKey(const ValueKey('tasbeeh_list_action')), findsOneWidget);
    expect(find.byKey(const ValueKey('tasbeeh_edit')), findsOneWidget);
    expect(find.byKey(const ValueKey('tasbeeh_delete')), findsOneWidget);
  });

  testWidgets('shows the selected zikr and counts', (tester) async {
    await pumpView(tester);

    expect(find.text('سبحان الله وبحمده'), findsOneWidget);
    expect(find.text('٣'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    await tester.pumpAndSettle();

    expect(find.text('٢'), findsOneWidget);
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

    await tester.tap(find.byKey(const ValueKey('tasbeeh_edit')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('tasbeeh_delete')));
    await tester.pump();

    expect(edited.single.id, 1);
    expect(deleted.single.id, 1);
  });

  testWidgets('list and create actions fire', (tester) async {
    await pumpView(tester);

    await tester.tap(find.byKey(const ValueKey('tasbeeh_list_action')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('tasbeeh_create_action')));
    await tester.pump();

    expect(listCalls, 1);
    expect(createCalls, 1);
  });

  testWidgets('options opens the shared settings sheet', (tester) async {
    await pumpView(tester);

    await tester.tap(find.byIcon(AppIcons.more));
    await tester.pumpAndSettle();

    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('حجم الخط'), findsOneWidget);
  });

  testWidgets('a preset on the initial card is saved and shown', (
    tester,
  ) async {
    repository = FakeTasbeehRepository();
    await pumpView(tester);

    expect(find.text('اختر ذكر'), findsOneWidget);

    await tester.tap(find.text('سبحان الله'));
    await tester.pumpAndSettle();

    expect(repository.saved.items.single.targetCount, 33);
    expect(find.text('اختر ذكر'), findsNothing);
  });

  testWidgets('tapping at the target starts a new cycle', (tester) async {
    await pumpView(tester);

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const ValueKey('adhkar_counter_done')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    await tester.pumpAndSettle();

    expect(find.text('٢'), findsOneWidget);
  });

  testWidgets('free counting keeps going past the gauge wrap', (tester) async {
    repository = FakeTasbeehRepository(
      saved: const SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'سبحان الله', count: 1000)],
        selectedId: 1,
      ),
    );
    final cubit = await pumpView(tester);

    expect(find.text('١ ألف'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    await tester.pumpAndSettle();

    expect((cubit.state as TasbeehLoaded).selected?.count, 1001);
    expect(find.text('١ ألف'), findsOneWidget);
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

    expect(find.text('١٢٫٣ ألف'), findsOneWidget);
    final node = tester.getSemantics(
      find.byKey(const ValueKey('adhkar_counter_tap')),
    );
    expect(node.value, '١٢٣٤٥');

    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    await tester.pumpAndSettle();

    expect((cubit.state as TasbeehLoaded).selected?.count, 12346);
    expect(find.text('١٢٫٣ ألف'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a failed preset save shows an error and stays initial', (
    tester,
  ) async {
    repository = FakeTasbeehRepository(writeFailure: const UnknownFailure());
    await pumpView(tester);

    await tester.tap(find.text('سبحان الله'));
    await tester.pumpAndSettle();

    expect(find.text('حدث خطأ غير متوقع'), findsOneWidget);
    expect(find.text('اختر ذكر'), findsOneWidget);
    expect(repository.saved.items, isEmpty);
    // Let the toast auto-close so no timer outlives the test.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('holds up at 200% text scale', (tester) async {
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
    expect(find.byKey(const ValueKey('adhkar_counter_tap')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

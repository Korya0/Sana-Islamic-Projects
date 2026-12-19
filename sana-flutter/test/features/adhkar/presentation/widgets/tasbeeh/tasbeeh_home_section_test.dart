import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/features/adhkar/domain/entities/saved_tasbeeh.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_home_section.dart';

import '../../../../../helpers/fake_adhkar_settings_repository.dart';
import '../../../../../helpers/fake_tasbeeh_repository.dart';
import '../../../../../helpers/pump_app.dart';

void main() {
  late FakeTasbeehRepository repository;
  late List<String> presetSelections;
  late int createCalls;
  late int continueCalls;

  setUp(() {
    repository = FakeTasbeehRepository();
    presetSelections = [];
    createCalls = 0;
    continueCalls = 0;
  });

  Future<TasbeehCubit> pumpCard(WidgetTester tester, {bool load = true}) async {
    final cubit = TasbeehCubit(
      repository: repository,
      settingsRepository: FakeAdhkarSettingsRepository(),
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

    expect(find.byType(AppSkeleton), findsOneWidget);
  });

  testWidgets('empty state shows the presets with 33 beneath each', (
    tester,
  ) async {
    await pumpCard(tester);

    expect(find.text('السبحة'), findsOneWidget);
    expect(find.text('اختر ذكر'), findsOneWidget);
    expect(find.text('سبحان الله'), findsOneWidget);
    expect(find.text('أستغفر الله'), findsOneWidget);
    expect(find.text('الحمد لله'), findsOneWidget);
    expect(find.text('33'), findsNWidgets(3));
  });

  testWidgets('preset taps are reported and create action fires', (
    tester,
  ) async {
    await pumpCard(tester);

    await tester.tap(find.text('سبحان الله'));
    await tester.pump();
    await tester.tap(find.text('إنشاء سبحة'));
    await tester.pump();

    expect(presetSelections, ['سبحان الله']);
    expect(createCalls, 1);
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
    expect(find.text('٥'), findsOneWidget);
    expect(find.text('متابعة التسبيح'), findsOneWidget);

    await tester.tap(find.text('متابعة التسبيح'));
    await tester.pump();
    expect(continueCalls, 1);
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

    expect(find.text('١٢٫٣ ألف'), findsOneWidget);
    expect(find.bySemanticsLabel('١٢٣٤٥'), findsOneWidget);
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

import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';
import 'package:sana/features/adhkar/domain/entities/saved_tasbeeh.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_state.dart';
import 'package:sana/features/adhkar/presentation/utils/adhkar_haptics.dart';

import '../../../../helpers/fake_adhkar_settings_repository.dart';
import '../../../../helpers/fake_tasbeeh_repository.dart';

void main() {
  late FakeTasbeehRepository repository;
  late List<AdhkarHapticKind> haptics;

  setUp(() {
    repository = FakeTasbeehRepository(
      saved: const SavedTasbeeh(
        items: [
          TasbeehItem(id: 1, text: 'سبحان الله', targetCount: 2),
          TasbeehItem(id: 2, text: 'الحمد لله'),
        ],
        selectedId: 1,
      ),
    );
    haptics = [];
  });

  TasbeehCubit makeCubit() => TasbeehCubit(
    repository: repository,
    settingsRepository: FakeAdhkarSettingsRepository(),
    hapticFeedback: (kind) async => haptics.add(kind),
  );

  Future<TasbeehLoaded> loaded(TasbeehCubit cubit) async {
    await cubit.load();
    return cubit.state as TasbeehLoaded;
  }

  test('load emits the saved items and the selection', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);

    final state = await loaded(cubit);

    expect(state.items, hasLength(2));
    expect(state.selected?.id, 1);
  });

  test('load selects the first item when nothing is selected', () async {
    repository = FakeTasbeehRepository(
      saved: const SavedTasbeeh(items: [TasbeehItem(id: 4, text: 'ذكر')]),
    );
    final cubit = makeCubit();
    addTearDown(cubit.close);

    final state = await loaded(cubit);

    expect(state.selectedId, 4);
  });

  test('increment follows the item rules and persists the count', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await loaded(cubit);

    cubit.increment();
    await Future<void>.delayed(Duration.zero);
    expect((cubit.state as TasbeehLoaded).selected?.count, 1);
    expect(repository.saved.items.first.count, 1);

    cubit.increment(); // completes the target
    cubit.increment(); // next tap starts a new cycle at one
    await Future<void>.delayed(Duration.zero);

    expect((cubit.state as TasbeehLoaded).selected?.count, 1);
  });

  test('haptics fire per count and double on completion', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await loaded(cubit);

    cubit.increment();
    expect(haptics, [AdhkarHapticKind.count]);

    cubit.increment(); // reaches the target
    expect(haptics, [
      AdhkarHapticKind.count,
      AdhkarHapticKind.count,
      AdhkarHapticKind.completion,
    ]);
  });

  test('a failed write reverts the count silently', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await loaded(cubit);
    repository.writeFailure = const UnknownFailure();

    cubit.increment();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect((cubit.state as TasbeehLoaded).selected?.count, 0);
  });

  test('select switches the shown item and persists it', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await loaded(cubit);

    cubit.select(2);
    await Future<void>.delayed(Duration.zero);

    expect((cubit.state as TasbeehLoaded).selected?.id, 2);
    expect(repository.saved.selectedId, 2);
  });

  test('addItem appends with a fresh id and selects it', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await loaded(cubit);

    cubit.addItem('لا إله إلا الله', targetCount: 10);
    await Future<void>.delayed(Duration.zero);

    final state = cubit.state as TasbeehLoaded;
    expect(state.items, hasLength(3));
    expect(state.selected?.text, 'لا إله إلا الله');
    expect(state.selected?.targetCount, 10);
    expect(state.selected?.id, greaterThan(2));
  });

  test('addPreset saves the preset with a target of 33', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await loaded(cubit);

    cubit.addPreset('سبحان الله وبحمده');
    await Future<void>.delayed(Duration.zero);

    expect((cubit.state as TasbeehLoaded).selected?.targetCount, 33);
  });

  test('editItem updates the text and target', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await loaded(cubit);

    cubit.editItem(1, text: 'لا إله إلا الله', targetCount: () => 7);
    await Future<void>.delayed(Duration.zero);

    final item = (cubit.state as TasbeehLoaded).items.first;
    expect(item.text, 'لا إله إلا الله');
    expect(item.targetCount, 7);
  });

  test('deleteItem removes it and moves the selection', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await loaded(cubit);

    cubit.deleteItem(1);
    await Future<void>.delayed(Duration.zero);

    final state = cubit.state as TasbeehLoaded;
    expect(state.items.map((item) => item.id), [2]);
    expect(state.selectedId, 2);
  });

  test('deleteItem with the last item clears the selection', () async {
    repository = FakeTasbeehRepository(
      saved: const SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'ذكر')],
        selectedId: 1,
      ),
    );
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await loaded(cubit);

    cubit.deleteItem(1);
    await Future<void>.delayed(Duration.zero);

    expect((cubit.state as TasbeehLoaded).selectedId, isNull);
  });

  test('updateSettings persists and applies on success', () async {
    final settingsRepository = FakeAdhkarSettingsRepository();
    final cubit = TasbeehCubit(
      repository: repository,
      settingsRepository: settingsRepository,
      hapticFeedback: (kind) async => haptics.add(kind),
    );
    addTearDown(cubit.close);
    await loaded(cubit);
    final updated = const ReadingSettings.defaults().copyWith(fontSizeStep: 4);

    final result = await cubit.updateSettings(updated);

    expect(result, isA<Success<void>>());
    expect(settingsRepository.lastWritten, updated);
    expect((cubit.state as TasbeehLoaded).settings, updated);
  });
}

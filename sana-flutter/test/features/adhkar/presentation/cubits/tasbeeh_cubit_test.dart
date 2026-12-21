import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';
import 'package:sana/features/adhkar/domain/entities/saved_tasbeeh.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/domain/services/count_cooldown.dart';
import 'package:sana/features/adhkar/domain/services/volume_direction.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_state.dart';
import 'package:sana/features/adhkar/presentation/utils/adhkar_haptics.dart';

import '../../../../helpers/fake_adhkar_settings_repository.dart';
import '../../../../helpers/fake_tasbeeh_repository.dart';
import '../../../../helpers/fake_volume_buttons_service.dart';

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

  TasbeehCubit makeCubit({
    FakeAdhkarSettingsRepository? settingsRepository,
    FakeVolumeButtonsService? volumeButtons,
    CountCooldown? countCooldown,
    DateTime Function()? now,
  }) => TasbeehCubit(
    repository: repository,
    settingsRepository: settingsRepository ?? FakeAdhkarSettingsRepository(),
    hapticFeedback: (kind) async => haptics.add(kind),
    volumeButtons: volumeButtons,
    countCooldown: countCooldown,
    now: now,
  );

  Future<void> flush() async {
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
  }

  Future<TasbeehLoaded> loaded(TasbeehCubit cubit) async {
    await cubit.load();
    return cubit.state as TasbeehLoaded;
  }

  group('count cooldown', () {
    test('rapid taps count once until the gap passes', () async {
      var clock = DateTime(2026, 12, 20, 12);
      final cubit = makeCubit(
        settingsRepository: FakeAdhkarSettingsRepository(
          initialSettings: const ReadingSettings.defaults().copyWith(
            countCooldownEnabled: true,
          ),
        ),
        countCooldown: CountCooldown(),
        now: () => clock,
      );
      addTearDown(cubit.close);
      await loaded(cubit);

      cubit.increment();
      await flush();
      cubit.increment();
      await flush();
      expect((cubit.state as TasbeehLoaded).selected!.count, 1);

      clock = clock.add(const Duration(milliseconds: 400));
      cubit.increment();
      await flush();
      expect((cubit.state as TasbeehLoaded).selected!.count, 2);
    });

    test('the adaptive setting off keeps the shared minimum', () async {
      var clock = DateTime(2026, 12, 20, 12);
      final cubit = makeCubit(
        settingsRepository: FakeAdhkarSettingsRepository(
          initialSettings: const ReadingSettings(
            fontSizeStep: 2,
            hapticsEnabled: true,
            volumeCountingEnabled: false,
            countCooldownEnabled: false,
          ),
        ),
        countCooldown: CountCooldown(),
        now: () => clock,
      );
      addTearDown(cubit.close);
      await loaded(cubit);

      cubit.increment();
      await flush();
      cubit.increment();
      await flush();
      expect((cubit.state as TasbeehLoaded).selected!.count, 1);

      clock = clock.add(const Duration(milliseconds: 260));
      cubit.increment();
      await flush();
      expect((cubit.state as TasbeehLoaded).selected!.count, 2);
    });
  });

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

  test(
    'load falls back to the first item when the selection is dangling',
    () async {
      repository = FakeTasbeehRepository(
        saved: const SavedTasbeeh(
          items: [
            TasbeehItem(id: 1, text: 'سبحان الله'),
            TasbeehItem(id: 2, text: 'الحمد لله'),
          ],
          selectedId: 999,
        ),
      );
      final cubit = makeCubit();
      addTearDown(cubit.close);

      final state = await loaded(cubit);

      expect(state.selectedId, 1);
      expect(state.selected, isNotNull);
    },
  );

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

    final result = await cubit.select(2);

    expect(result, isA<Success<void>>());
    expect((cubit.state as TasbeehLoaded).selected?.id, 2);
    expect(repository.saved.selectedId, 2);
  });

  test('a failed select returns the failure and keeps the selection', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await loaded(cubit);
    repository.writeFailure = const UnknownFailure();

    final result = await cubit.select(2);

    expect(result, isA<FailureResult<void>>());
    expect((cubit.state as TasbeehLoaded).selected?.id, 1);
    expect(repository.saved.selectedId, 1);
  });

  test('addItem appends with a fresh id and selects it', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await loaded(cubit);

    final result = await cubit.addItem('لا إله إلا الله', targetCount: 10);

    expect(result, isA<Success<void>>());
    final state = cubit.state as TasbeehLoaded;
    expect(state.items, hasLength(3));
    expect(state.selected?.text, 'لا إله إلا الله');
    expect(state.selected?.targetCount, 10);
    expect(state.selected?.id, greaterThan(2));
    expect(repository.saved.items, hasLength(3));
  });

  test('a failed addItem returns the failure and rolls back', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await loaded(cubit);
    repository.writeFailure = const UnknownFailure();

    final result = await cubit.addItem('لا إله إلا الله', targetCount: 10);

    expect(result, isA<FailureResult<void>>());
    final state = cubit.state as TasbeehLoaded;
    expect(state.items, hasLength(2));
    expect(state.selected?.id, 1);
    expect(repository.saved.items, hasLength(2));
  });

  test('addPreset saves the preset as a free-counting item', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await loaded(cubit);

    final result = await cubit.addPreset('سبحان الله وبحمده');

    expect(result, isA<Success<void>>());
    expect((cubit.state as TasbeehLoaded).selected?.targetCount, isNull);
    expect((cubit.state as TasbeehLoaded).selected?.hasTarget, isFalse);
  });

  test(
    'addPreset for an existing text selects it instead of duplicating',
    () async {
      final cubit = makeCubit();
      addTearDown(cubit.close);
      await loaded(cubit);
      await cubit.select(2);

      final result = await cubit.addPreset('سبحان الله');

      expect(result, isA<Success<void>>());
      final state = cubit.state as TasbeehLoaded;
      expect(state.items, hasLength(2));
      expect(state.selected?.id, 1);
      expect(repository.saved.items, hasLength(2));
    },
  );

  test('addItem with a duplicate text selects the existing item', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await loaded(cubit);
    await cubit.select(2);

    await cubit.addItem('  سبحان   الله  ');

    final state = cubit.state as TasbeehLoaded;
    expect(state.items, hasLength(2));
    expect(state.selected?.id, 1);
  });

  test('editItem updates the text and target', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await loaded(cubit);

    final result = await cubit.editItem(
      1,
      text: 'لا إله إلا الله',
      targetCount: () => 7,
    );

    expect(result, isA<Success<void>>());
    final item = (cubit.state as TasbeehLoaded).items.first;
    expect(item.text, 'لا إله إلا الله');
    expect(item.targetCount, 7);
    expect(repository.saved.items.first.text, 'لا إله إلا الله');
  });

  test('a failed editItem returns the failure and rolls back', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await loaded(cubit);
    repository.writeFailure = const UnknownFailure();

    final result = await cubit.editItem(
      1,
      text: 'لا إله إلا الله',
      targetCount: () => 7,
    );

    expect(result, isA<FailureResult<void>>());
    final item = (cubit.state as TasbeehLoaded).items.first;
    expect(item.text, 'سبحان الله');
    expect(item.targetCount, 2);
    expect(repository.saved.items.first.text, 'سبحان الله');
  });

  test('deleteItem removes it and moves the selection', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await loaded(cubit);

    final result = await cubit.deleteItem(1);

    expect(result, isA<Success<void>>());
    final state = cubit.state as TasbeehLoaded;
    expect(state.items.map((item) => item.id), [2]);
    expect(state.selectedId, 2);
    expect(repository.saved.items.map((item) => item.id), [2]);
  });

  test('deleteItem keeps the loaded reading settings', () async {
    final cubit = makeCubit(
      settingsRepository: FakeAdhkarSettingsRepository(
        initialSettings: const ReadingSettings(
          fontSizeStep: 4,
          hapticsEnabled: false,
          volumeCountingEnabled: false,
        ),
      ),
    );
    addTearDown(cubit.close);
    await loaded(cubit);

    await cubit.deleteItem(1);

    final state = cubit.state as TasbeehLoaded;
    expect(state.settings.fontSizeStep, 4);
    expect(state.settings.hapticsEnabled, isFalse);
  });

  test('a failed deleteItem returns the failure and keeps the item', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await loaded(cubit);
    repository.writeFailure = const UnknownFailure();

    final result = await cubit.deleteItem(1);

    expect(result, isA<FailureResult<void>>());
    final state = cubit.state as TasbeehLoaded;
    expect(state.items.map((item) => item.id), [1, 2]);
    expect(state.selectedId, 1);
    expect(repository.saved.items, hasLength(2));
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

    await cubit.deleteItem(1);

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

  test('a rapid burst of taps ends persisted with coalesced writes', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await loaded(cubit);
    await cubit.select(2); // the free-counting item (no target cycle)

    for (var i = 0; i < 5; i++) {
      cubit.increment();
    }
    await flush();

    expect((cubit.state as TasbeehLoaded).selected?.count, 5);
    expect(repository.saved.items.last.count, 5);
    expect(repository.writeCalls, lessThanOrEqualTo(3));
  });

  test('a failed burst reverts every tap count', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await loaded(cubit);
    repository.writeFailure = const UnknownFailure();

    cubit.increment();
    cubit.increment();
    cubit.increment();
    await flush();
    await flush();

    expect((cubit.state as TasbeehLoaded).selected?.count, 0);
    expect(repository.saved.items.first.count, 0);
  });

  test(
    'a failed counter write reverts only count on the latest item',
    () async {
      final cubit = makeCubit();
      addTearDown(cubit.close);
      await loaded(cubit);
      repository.writeGate = Completer<void>();
      repository.failNextWrite = true;

      cubit.increment();
      final editResult = cubit.editItem(1, text: 'ذكر جديد');
      repository.writeGate!.complete();
      final result = await editResult;
      await flush();

      expect(result, isA<Success<void>>());
      final item = (cubit.state as TasbeehLoaded).items.first;
      expect(item.text, 'ذكر جديد');
      expect(item.count, 0);
      expect(repository.saved.items.first.text, 'ذكر جديد');
      expect(repository.saved.items.first.count, 0);
    },
  );

  test('close waits for the pending write to settle', () async {
    final cubit = makeCubit();
    await loaded(cubit);
    repository.writeGate = Completer<void>();

    cubit.increment();
    var closed = false;
    final closing = cubit.close().then((_) => closed = true);
    await flush();

    expect(closed, isFalse);
    repository.writeGate!.complete();
    await closing;

    expect(closed, isTrue);
    expect(repository.saved.items.first.count, 1);
  });

  test('mutators before load report failure instead of success', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);

    expect(await cubit.select(1), isA<FailureResult<void>>());
    expect(await cubit.addItem('ذكر جديد'), isA<FailureResult<void>>());
    expect(
      await cubit.editItem(1, text: 'ذكر جديد'),
      isA<FailureResult<void>>(),
    );
    expect(await cubit.deleteItem(1), isA<FailureResult<void>>());
    expect(cubit.state, isA<TasbeehLoading>());
  });

  test('a failed follow-up write rolls back only the user change and '
      're-persists so memory matches storage', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await loaded(cubit);
    repository.writeGate = Completer<void>();
    repository.failOnWriteCall = 2;

    final deleting = cubit.deleteItem(1);
    cubit.increment(); // counts the newly selected item during flight
    repository.writeGate!.complete();
    final result = await deleting;
    await flush();

    expect(result, isA<FailureResult<void>>());
    final state = cubit.state as TasbeehLoaded;
    expect(state.items.map((item) => item.id), [1, 2]);
    // The tap's own write failed, so its count reverted (Part 5)...
    expect(state.items.last.count, 0);
    // ...and the corrective persist makes storage match memory again:
    // the restored item must not be missing from the saved state.
    expect(repository.saved.items.map((item) => item.id), [1, 2]);
    expect(repository.saved.items.last.count, 0);
  });

  group('daily stats and item goals', () {
    final day = DateTime(2026, 12, 19, 9);
    final nextDay = DateTime(2026, 12, 20, 0, 1);

    test('counting any item updates the shared today and best day', () async {
      final cubit = makeCubit(now: () => day);
      addTearDown(cubit.close);
      await loaded(cubit);

      cubit.increment();
      await cubit.select(2);
      cubit.increment();

      final state = cubit.state as TasbeehLoaded;
      expect(state.progress.todayCount, 2);
      expect(state.progress.bestDayCount, 2);
      expect(state.items.first.count, 1);
      expect(state.items.last.count, 1);
    });

    test('decrement subtracts from today, never below zero', () async {
      final cubit = makeCubit(now: () => day);
      addTearDown(cubit.close);
      await loaded(cubit);
      cubit.increment();
      cubit.increment();

      cubit.decrement();
      cubit.decrement();
      cubit.decrement();

      final state = cubit.state as TasbeehLoaded;
      expect(state.progress.todayCount, 0);
      expect(state.selected?.count, 0);
    });

    test('a manual reset leaves today and the stats unchanged', () async {
      final cubit = makeCubit(now: () => day);
      addTearDown(cubit.close);
      await loaded(cubit);
      cubit.increment();
      cubit.increment();

      cubit.reset();

      final state = cubit.state as TasbeehLoaded;
      expect(state.selected?.count, 0);
      expect(state.progress.todayCount, 2);
      expect(state.progress.bestDayCount, 2);
    });

    test('reaching an item target signals its own dialog', () async {
      final cubit = makeCubit(now: () => day);
      addTearDown(cubit.close);
      await loaded(cubit);

      cubit.increment();
      expect((cubit.state as TasbeehLoaded).itemGoalReachedSignal, 0);

      cubit.increment();
      var state = cubit.state as TasbeehLoaded;
      expect(state.itemGoalReachedSignal, 1);
      expect(state.goalReachedItemId, 1);

      // The next tap starts the item cycle again at one, with no new dialog.
      cubit.increment();
      state = cubit.state as TasbeehLoaded;
      expect(state.selected?.count, 1);
      expect(state.itemGoalReachedSignal, 1);

      // A new item round from the dialog resets only that item; reaching the
      // target again signals again.
      final result = await cubit.startItemRound(1);
      expect(result, isA<Success<void>>());
      expect((cubit.state as TasbeehLoaded).selected?.count, 0);
      cubit.increment();
      cubit.increment();
      expect((cubit.state as TasbeehLoaded).itemGoalReachedSignal, 2);
    });

    test('a failed item round restores the item count', () async {
      final cubit = makeCubit(now: () => day);
      addTearDown(cubit.close);
      await loaded(cubit);
      cubit.increment();
      await flush();
      repository.writeFailure = const UnknownFailure();

      final result = await cubit.startItemRound(1);

      expect(result, isA<FailureResult<void>>());
      expect((cubit.state as TasbeehLoaded).selected?.count, 1);
    });

    test('rollover resets the item counters and keeps the best day', () async {
      var clock = day;
      final cubit = makeCubit(now: () => clock);
      addTearDown(cubit.close);
      await loaded(cubit);
      cubit.increment();
      cubit.increment();
      await flush();

      clock = nextDay;
      await cubit.refreshDay();

      final state = cubit.state as TasbeehLoaded;
      expect(state.progress.todayCount, 0);
      expect(state.progress.bestDayCount, 2);
      expect(state.items.first.count, 0);
    });

    test('a count after midnight rolls the day first', () async {
      var clock = day;
      final cubit = makeCubit(now: () => clock);
      addTearDown(cubit.close);
      await loaded(cubit);
      cubit.increment();
      await flush();

      clock = nextDay;
      cubit.increment();

      final state = cubit.state as TasbeehLoaded;
      expect(state.items.first.count, 1, reason: 'reset then counted');
      expect(state.progress.todayCount, 1);
      expect(state.progress.bestDayCount, 1);
      expect(state.progress.streakDays, 1);
    });

    test('a decrement after midnight rolls the day first', () async {
      var clock = day;
      final cubit = makeCubit(now: () => clock);
      addTearDown(cubit.close);
      await loaded(cubit);
      cubit.increment();
      cubit.increment();
      await flush();

      clock = nextDay;
      cubit.decrement();

      final state = cubit.state as TasbeehLoaded;
      expect(state.items.first.count, 0);
      expect(state.progress.todayCount, 0);
      expect(state.progress.bestDayCount, 2);
    });

    test('resume rollover updates no disk', () async {
      var clock = day;
      final cubit = makeCubit(now: () => clock);
      addTearDown(cubit.close);
      await loaded(cubit);
      cubit.increment();
      await flush();
      final writes = repository.writeCalls;

      await cubit.refreshDay();
      expect((cubit.state as TasbeehLoaded).progress.todayCount, 1);
      expect(repository.writeCalls, writes);

      clock = nextDay;
      await cubit.refreshDay();
      final rolledState = cubit.state;
      await cubit.refreshDay();

      final state = cubit.state as TasbeehLoaded;
      expect(state, same(rolledState), reason: 'second refresh is a no-op');
      expect(state.progress.todayCount, 0);
      expect(state.progress.bestDayCount, 1);
      expect(repository.writeCalls, writes, reason: 'refresh never writes');
    });

    test(
      'consecutive days increase the streak; a skipped day resets it',
      () async {
        var clock = day;
        final cubit = makeCubit(now: () => clock);
        addTearDown(cubit.close);
        await loaded(cubit);

        cubit.increment(); // day 1: first day starts at 0
        expect((cubit.state as TasbeehLoaded).progress.streakDays, 0);

        clock = DateTime(2026, 12, 20, 9);
        await cubit.refreshDay();
        cubit.increment();
        expect((cubit.state as TasbeehLoaded).progress.streakDays, 1);

        clock = DateTime(2026, 12, 22, 9); // skipped the 21st
        await cubit.refreshDay();
        cubit.increment();
        expect((cubit.state as TasbeehLoaded).progress.streakDays, 0);
      },
    );

    test('a failed burst reverts the progress snapshot too', () async {
      final cubit = makeCubit(now: () => day);
      addTearDown(cubit.close);
      await loaded(cubit);
      repository.writeFailure = const UnknownFailure();

      cubit.increment();
      cubit.increment();
      cubit.increment();
      await flush();
      await flush();

      final state = cubit.state as TasbeehLoaded;
      expect(state.progress.todayCount, 0);
      expect(state.progress.bestDayCount, 0);
      expect(state.selected?.count, 0);
    });

    test('progress survives a reload on the same day', () async {
      final cubit = makeCubit(now: () => day);
      addTearDown(cubit.close);
      await loaded(cubit);
      cubit.increment();
      await flush();

      final restarted = makeCubit(now: () => day);
      addTearDown(restarted.close);
      final state = await loaded(restarted);

      expect(state.progress.todayCount, 1);
      expect(state.progress.bestDayCount, 1);
      expect(state.selected?.count, 1);
    });

    test('a reload on the next day resets today and the item counts', () async {
      final cubit = makeCubit(now: () => day);
      addTearDown(cubit.close);
      await loaded(cubit);
      cubit.increment();
      await flush();

      final restarted = makeCubit(now: () => nextDay);
      addTearDown(restarted.close);
      final state = await loaded(restarted);

      expect(state.progress.todayCount, 0);
      expect(state.progress.bestDayCount, 1);
      expect(state.selected?.count, 0);
    });
  });

  group('volume-button counting', () {
    const countingSettings = ReadingSettings(
      fontSizeStep: 2,
      hapticsEnabled: true,
      volumeCountingEnabled: true,
    );

    TasbeehCubit makeVolumeCubit(
      FakeVolumeButtonsService volume, {
      ReadingSettings settings = countingSettings,
    }) => makeCubit(
      settingsRepository: FakeAdhkarSettingsRepository(
        initialSettings: settings,
      ),
      volumeButtons: volume,
    );

    test(
      'interception stays off until the counter screen is visible',
      () async {
        final volume = FakeVolumeButtonsService();
        addTearDown(volume.dispose);
        final cubit = makeVolumeCubit(volume);
        addTearDown(cubit.close);
        await loaded(cubit);

        expect(volume.setEnabledCalls, everyElement(isFalse));

        volume.controller.add(VolumeDirection.up);
        await flush();

        expect((cubit.state as TasbeehLoaded).selected?.count, 0);
      },
    );

    test('volume up and down count the selected item while visible', () async {
      final volume = FakeVolumeButtonsService();
      addTearDown(volume.dispose);
      final cubit = makeVolumeCubit(volume);
      addTearDown(cubit.close);
      await loaded(cubit);

      await cubit.setVolumeInterceptionActive(true);
      expect(volume.lastEnabled, isTrue);

      volume.controller.add(VolumeDirection.up);
      await flush();
      expect((cubit.state as TasbeehLoaded).selected?.count, 1);
      expect((cubit.state as TasbeehLoaded).progress.todayCount, 1);

      volume.controller.add(VolumeDirection.down);
      await flush();
      expect((cubit.state as TasbeehLoaded).selected?.count, 0);
      expect((cubit.state as TasbeehLoaded).progress.todayCount, 0);
    });

    test('a covering sheet ignores volume presses until it closes', () async {
      final volume = FakeVolumeButtonsService();
      addTearDown(volume.dispose);
      final cubit = makeVolumeCubit(volume);
      addTearDown(cubit.close);
      await loaded(cubit);
      await cubit.setVolumeInterceptionActive(true);

      await cubit.pushVolumeCover();
      expect(volume.lastEnabled, isFalse);

      volume.controller.add(VolumeDirection.up);
      await flush();
      expect((cubit.state as TasbeehLoaded).selected?.count, 0);

      await cubit.popVolumeCover();
      expect(volume.lastEnabled, isTrue);

      volume.controller.add(VolumeDirection.up);
      await flush();
      expect((cubit.state as TasbeehLoaded).selected?.count, 1);
    });

    test('enabling the setting while visible turns interception on', () async {
      final volume = FakeVolumeButtonsService();
      addTearDown(volume.dispose);
      final cubit = makeVolumeCubit(
        volume,
        settings: const ReadingSettings.defaults(),
      );
      addTearDown(cubit.close);
      await loaded(cubit);
      await cubit.setVolumeInterceptionActive(true);
      expect(volume.lastEnabled, isFalse);

      await cubit.updateSettings(
        const ReadingSettings.defaults().copyWith(volumeCountingEnabled: true),
      );

      expect(volume.lastEnabled, isTrue);
    });
  });
}

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';

import '../../../../helpers/fake_adhkar_repository.dart';
import '../../../../helpers/fake_adhkar_settings_repository.dart';

import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';
import 'package:sana/features/adhkar/domain/entities/custom_azkar_data.dart';
import 'package:sana/features/adhkar/domain/services/count_cooldown.dart';
import 'package:sana/features/adhkar/domain/services/volume_buttons_service.dart';
import 'package:sana/features/adhkar/domain/services/volume_direction.dart';
import 'package:sana/features/adhkar/presentation/cubits/reader/reader_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/reader/reader_state.dart';
import 'package:sana/features/adhkar/presentation/utils/adhkar_haptics.dart';

import '../../../../helpers/fake_adhkar_audio_player.dart';
import '../../../../helpers/fake_custom_azkar_repository.dart';

final class _FakeVolumeButtons implements VolumeButtonsService {
  final StreamController<VolumeDirection> controller =
      StreamController<VolumeDirection>.broadcast();
  final List<bool> setEnabledCalls = [];

  @override
  Stream<VolumeDirection> get events => controller.stream;

  @override
  Future<void> setEnabled(bool enabled) async => setEnabledCalls.add(enabled);

  @override
  Future<void> dispose() => controller.close();
}

const _items = [
  AzkarItem(id: 1, text: 'أول', targetCount: 2),
  AzkarItem(id: 2, text: 'ثانٍ', targetCount: 1),
  AzkarItem(id: 3, text: 'ثالث', targetCount: 3),
];

// Volume counting defaults off; tests that exercise it opt in.
const _countingSettings = ReadingSettings(
  fontSizeStep: 2,
  hapticsEnabled: true,
  volumeCountingEnabled: true,
);

void main() {
  final hapticKinds = <AdhkarHapticKind>[];

  late FakeAdhkarAudioPlayer audio;
  late _FakeVolumeButtons volume;

  setUp(() {
    hapticKinds.clear();
    audio = FakeAdhkarAudioPlayer();
    volume = _FakeVolumeButtons();
  });

  tearDown(() async {
    await audio.dispose();
    await volume.dispose();
  });

  ReaderCubit makeCubit({
    List<AzkarItem> items = _items,
    Failure? itemsFailure,
    ReadingSettings? initialSettings,
    FakeAdhkarSettingsRepository? settings,
    List<AzkarCategory> categories = const [],
    Failure? categoriesFailure,
    FakeCustomAzkarRepository? custom,
    CountCooldown? countCooldown,
    DateTime Function()? now,
  }) {
    return ReaderCubit(
      repository: FakeAdhkarRepository(
        itemsByKey: {'test': items},
        itemsFailure: itemsFailure,
        categories: categories,
        categoriesFailure: categoriesFailure,
      ),
      settingsRepository:
          settings ??
          FakeAdhkarSettingsRepository(
            initialSettings:
                initialSettings ?? const ReadingSettings.defaults(),
          ),
      audioPlayer: audio,
      hapticFeedback: (kind) async => hapticKinds.add(kind),
      volumeButtons: volume,
      customRepository: custom,
      countCooldown: countCooldown,
      now: now,
    );
  }

  Future<ReaderLoaded> load(ReaderCubit cubit) async {
    await cubit.load('test');
    return cubit.state as ReaderLoaded;
  }

  Future<void> flush() async {
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
  }

  test('count cooldown blocks rapid taps until the gap passes', () async {
    var clock = DateTime(2026, 12, 20, 12);
    final cubit = makeCubit(
      initialSettings: const ReadingSettings.defaults().copyWith(
        countCooldownEnabled: true,
      ),
      countCooldown: CountCooldown(),
      now: () => clock,
    );
    addTearDown(cubit.close);
    await load(cubit);

    cubit.incrementAt((cubit.state as ReaderLoaded).currentIndex);
    cubit.incrementAt((cubit.state as ReaderLoaded).currentIndex);
    expect((cubit.state as ReaderLoaded).counts.first, 1);

    clock = clock.add(const Duration(milliseconds: 260));
    cubit.incrementAt((cubit.state as ReaderLoaded).currentIndex);
    expect((cubit.state as ReaderLoaded).counts.first, 2);
  });

  test('load success emits counts at zero with repo settings', () async {
    final cubit = makeCubit(
      initialSettings: const ReadingSettings(
        fontSizeStep: 3,
        hapticsEnabled: true,
        volumeCountingEnabled: true,
      ),
    );
    addTearDown(cubit.close);

    final state = await load(cubit);

    expect(state.items, _items);
    expect(state.counts, [0, 0, 0]);
    expect(state.currentIndex, 0);
    expect(state.settings.fontSizeStep, 3);
    expect(state.completedItems, 0);
    expect(state.needsExitConfirmation, isFalse);
  });

  test('load failure emits ReaderFailed', () async {
    final cubit = makeCubit(itemsFailure: const UnknownFailure());
    addTearDown(cubit.close);

    await cubit.load('test');

    expect(cubit.state, isA<ReaderFailed>());
    expect((cubit.state as ReaderFailed).failure, isA<UnknownFailure>());
  });

  test('load with no items yields an empty loaded state', () async {
    final cubit = makeCubit(items: const []);
    addTearDown(cubit.close);

    final state = await load(cubit);

    expect(state.totalItems, 0);
    expect(state.currentItem, isNull);
    expect(state.isComplete, isFalse);
    expect(state.needsExitConfirmation, isFalse);
  });

  test('increment counts the current item with a light haptic', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await load(cubit);

    cubit.incrementAt((cubit.state as ReaderLoaded).currentIndex);
    await flush();

    final state = cubit.state as ReaderLoaded;
    expect(state.counts, [1, 0, 0]);
    expect(state.currentCount, 1);
    expect(state.needsExitConfirmation, isTrue);
    expect(hapticKinds, [AdhkarHapticKind.count]);
  });

  test('completing an item jumps to the first incomplete', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await load(cubit);

    cubit.incrementAt((cubit.state as ReaderLoaded).currentIndex);
    cubit.incrementAt((cubit.state as ReaderLoaded).currentIndex);
    await flush();

    final state = cubit.state as ReaderLoaded;
    expect(state.counts, [2, 0, 0]);
    expect(state.currentIndex, 1);
    expect(state.completedItems, 1);
    expect(hapticKinds, contains(AdhkarHapticKind.completion));
    // Jump by completion is not manual navigation: audio keeps playing.
    expect(audio.stopCalls, 1); // only the stop issued by load()
  });

  test('counting a card focuses it without moving the list', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await load(cubit);
    final before = (cubit.state as ReaderLoaded).focusSignal;

    cubit.incrementAt(2);
    await flush();

    final state = cubit.state as ReaderLoaded;
    expect(state.counts, [0, 0, 1]);
    expect(state.currentIndex, 2);
    expect(state.focusSignal, before);
  });

  test('completing an item bumps the focus signal', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await load(cubit);
    final before = (cubit.state as ReaderLoaded).focusSignal;

    cubit.incrementAt(0);
    cubit.incrementAt(0);
    await flush();

    final state = cubit.state as ReaderLoaded;
    expect(state.currentIndex, 1);
    expect(state.focusSignal, greaterThan(before));
  });

  test('completing everything signals completion exactly once', () async {
    final cubit = makeCubit(
      items: const [AzkarItem(id: 1, text: 'أول', targetCount: 1)],
    );
    addTearDown(cubit.close);
    await load(cubit);

    cubit.incrementAt((cubit.state as ReaderLoaded).currentIndex);
    await flush();
    cubit.incrementAt((cubit.state as ReaderLoaded).currentIndex);
    await flush();

    final state = cubit.state as ReaderLoaded;
    expect(state.isComplete, isTrue);
    expect(state.completionSignal, 1);
    expect(state.needsExitConfirmation, isFalse);
    expect(hapticKinds, contains(AdhkarHapticKind.completion));
  });

  test('decrement floors at zero', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await load(cubit);

    cubit.decrementAt(
      (cubit.state as ReaderLoaded).currentIndex,
    ); // already zero: stays zero
    cubit.incrementAt((cubit.state as ReaderLoaded).currentIndex);
    cubit.decrementAt((cubit.state as ReaderLoaded).currentIndex);
    cubit.decrementAt(
      (cubit.state as ReaderLoaded).currentIndex,
    ); // floors at zero again

    final state = cubit.state as ReaderLoaded;
    expect(state.counts, [0, 0, 0]);
  });

  test('increment stops at the 999,999,999 cap', () async {
    const item = AzkarItem(
      id: 1,
      text: 'ذكر',
      targetCount: AdhkarLimits.countCap + 1,
    );
    ReaderCubit seeded(int count) => ReaderCubit(
      repository: FakeAdhkarRepository(
        itemsByKey: const {
          'test': [item],
        },
      ),
      settingsRepository: FakeAdhkarSettingsRepository(),
      audioPlayer: audio,
      hapticFeedback: (kind) async => hapticKinds.add(kind),
      volumeButtons: volume,
      initialState: ReaderLoaded(
        items: const [item],
        counts: [count],
        currentIndex: 0,
        settings: const ReadingSettings.defaults(),
      ),
    );

    final below = seeded(AdhkarLimits.countCap - 1);
    addTearDown(below.close);
    below.incrementAt((below.state as ReaderLoaded).currentIndex);
    await flush();
    expect((below.state as ReaderLoaded).counts.single, AdhkarLimits.countCap);
    expect(hapticKinds, [AdhkarHapticKind.count]);

    below.incrementAt((below.state as ReaderLoaded).currentIndex);
    await flush();
    expect((below.state as ReaderLoaded).counts.single, AdhkarLimits.countCap);
    expect(hapticKinds, [AdhkarHapticKind.count]);
  });

  test('incrementing a completed item continues above its target', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await load(cubit);

    cubit.incrementAt((cubit.state as ReaderLoaded).currentIndex);
    cubit.incrementAt(
      (cubit.state as ReaderLoaded).currentIndex,
    ); // completes item 1 (target 2), moves to item 2
    await flush();
    cubit.previous(); // back to the completed item 1
    cubit.incrementAt((cubit.state as ReaderLoaded).currentIndex);
    await flush();

    var state = cubit.state as ReaderLoaded;
    expect(state.counts, [3, 0, 0]);
    expect(state.currentIndex, 0);
    expect(state.completionSignal, 0);

    cubit.incrementAt((cubit.state as ReaderLoaded).currentIndex);
    await flush();
    state = cubit.state as ReaderLoaded;
    expect(state.counts, [4, 0, 0]);
    expect(state.currentIndex, 0);
    expect(
      hapticKinds.where((kind) => kind == AdhkarHapticKind.completion),
      hasLength(1),
    );
  });

  test('volume up on a completed item counts above its target', () async {
    final cubit = makeCubit(
      items: const [AzkarItem(id: 1, text: 'ذكر', targetCount: 1)],
      initialSettings: _countingSettings,
    );
    addTearDown(cubit.close);
    await load(cubit);

    cubit.incrementAt(
      (cubit.state as ReaderLoaded).currentIndex,
    ); // completes the only item, signal 1
    await flush();
    volume.controller.add(VolumeDirection.up);
    await flush();

    final state = cubit.state as ReaderLoaded;
    expect(state.counts, [2]);
    expect(state.currentIndex, 0);
    expect(state.completionSignal, 1);
  });

  test('decrement never changes the completion signal', () async {
    final cubit = makeCubit(
      items: const [AzkarItem(id: 1, text: 'ذكر', targetCount: 1)],
    );
    addTearDown(cubit.close);
    await load(cubit);

    cubit.incrementAt(
      (cubit.state as ReaderLoaded).currentIndex,
    ); // completes: signal 1
    cubit.decrementAt((cubit.state as ReaderLoaded).currentIndex);

    final state = cubit.state as ReaderLoaded;
    expect(state.counts.single, 0);
    expect(state.completionSignal, 1);
  });

  test('reset clears only the current item', () async {
    final cubit = makeCubit(
      items: const [
        AzkarItem(id: 1, text: 'أول', targetCount: 3),
        AzkarItem(id: 2, text: 'ثانٍ', targetCount: 3),
        AzkarItem(id: 3, text: 'ثالث', targetCount: 3),
      ],
    );
    addTearDown(cubit.close);
    await load(cubit);

    cubit.incrementAt((cubit.state as ReaderLoaded).currentIndex);
    cubit.incrementAt((cubit.state as ReaderLoaded).currentIndex);
    cubit.next();
    cubit.incrementAt((cubit.state as ReaderLoaded).currentIndex);
    cubit.incrementAt((cubit.state as ReaderLoaded).currentIndex);
    cubit.resetAt((cubit.state as ReaderLoaded).currentIndex);

    final state = cubit.state as ReaderLoaded;
    expect(state.counts, [2, 0, 0]);
  });

  test('manual navigation clamps and stops audio', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await load(cubit);
    final stopsAfterLoad = audio.stopCalls;

    cubit.previous();
    expect((cubit.state as ReaderLoaded).currentIndex, 0);
    cubit.next();
    cubit.next();

    final state = cubit.state as ReaderLoaded;
    expect(state.currentIndex, 2);
    expect(audio.stopCalls, stopsAfterLoad + 2);
  });

  test('next at the end returns to the first incomplete item', () async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await load(cubit);
    cubit.next();
    cubit.next(); // last card, item 1 is still incomplete

    expect((cubit.state as ReaderLoaded).currentIndex, 2);

    cubit.next();

    expect((cubit.state as ReaderLoaded).currentIndex, 0);
  });

  test('volume up counts the first incomplete item', () async {
    final cubit = makeCubit(initialSettings: _countingSettings);
    addTearDown(cubit.close);
    await load(cubit);

    cubit.incrementAt((cubit.state as ReaderLoaded).currentIndex);
    cubit.incrementAt(
      (cubit.state as ReaderLoaded).currentIndex,
    ); // completes item 1, lands on item 2
    cubit.previous(); // manual: back to completed item 1
    volume.controller.add(VolumeDirection.up);
    await flush();

    final state = cubit.state as ReaderLoaded;
    expect(state.counts, [2, 1, 0]);
    expect(state.currentIndex, 2);
  });

  test('volume up focuses the counted card', () async {
    final cubit = makeCubit(initialSettings: _countingSettings);
    addTearDown(cubit.close);
    await load(cubit);

    cubit.incrementAt(2); // the user is on another card
    volume.controller.add(VolumeDirection.up);
    await flush();

    final state = cubit.state as ReaderLoaded;
    expect(state.counts[0], 1); // volume-up counts the first incomplete
    expect(state.currentIndex, 0); // and the list is told to scroll there
  });

  test('volume down decrements the current item, floored at zero', () async {
    final cubit = makeCubit(initialSettings: _countingSettings);
    addTearDown(cubit.close);
    await load(cubit);

    cubit.incrementAt((cubit.state as ReaderLoaded).currentIndex);
    volume.controller.add(VolumeDirection.down);
    await flush();
    volume.controller.add(VolumeDirection.down);
    await flush();

    expect((cubit.state as ReaderLoaded).counts, [0, 0, 0]);
  });

  test('volume counting is ignored when the setting is off', () async {
    final cubit = makeCubit(
      initialSettings: const ReadingSettings(
        fontSizeStep: 2,
        hapticsEnabled: true,
        volumeCountingEnabled: false,
      ),
    );
    addTearDown(cubit.close);
    await load(cubit);

    volume.controller.add(VolumeDirection.up);
    await flush();

    expect((cubit.state as ReaderLoaded).counts, [0, 0, 0]);
  });

  test('haptics off means no feedback calls', () async {
    final cubit = makeCubit(
      initialSettings: const ReadingSettings(
        fontSizeStep: 2,
        hapticsEnabled: false,
        volumeCountingEnabled: true,
      ),
    );
    addTearDown(cubit.close);
    await load(cubit);

    cubit.incrementAt((cubit.state as ReaderLoaded).currentIndex);
    await flush();

    expect((cubit.state as ReaderLoaded).counts, [1, 0, 0]);
    expect(hapticKinds, isEmpty);
  });

  test('updateSettings persists and applies on success', () async {
    final settings = FakeAdhkarSettingsRepository();
    final cubit = makeCubit(settings: settings);
    addTearDown(cubit.close);
    await load(cubit);

    final updated = const ReadingSettings.defaults().copyWith(
      fontSizeStep: 4,
      hapticsEnabled: false,
    );
    final result = await cubit.updateSettings(updated);

    expect(result, isA<Success<void>>());
    expect(settings.lastWritten, updated);
    expect((cubit.state as ReaderLoaded).settings, updated);
  });

  test('updateSettings keeps state when writing fails', () async {
    final settings = FakeAdhkarSettingsRepository(
      writeFailure: const UnknownFailure(),
    );
    final cubit = makeCubit(settings: settings);
    addTearDown(cubit.close);
    final loaded = await load(cubit);

    final result = await cubit.updateSettings(
      const ReadingSettings.defaults().copyWith(fontSizeStep: 0),
    );

    expect(result, isA<FailureResult<void>>());
    expect((cubit.state as ReaderLoaded).settings, loaded.settings);
  });

  test('close stops audio and unsubscribes volume', () async {
    final cubit = makeCubit();
    await load(cubit);
    final stopsBeforeClose = audio.stopCalls;

    await cubit.close();
    volume.controller.add(VolumeDirection.up);
    await flush();

    expect(audio.stopCalls, greaterThan(stopsBeforeClose));
    expect(cubit.isClosed, isTrue);
  });

  group('audio playback', () {
    const audioItems = [
      AzkarItem(
        id: 1,
        text: 'أول',
        targetCount: 2,
        audioAsset: 'assets/audio/azkar/a.mp3',
      ),
      AzkarItem(id: 2, text: 'ثانٍ', targetCount: 2),
      AzkarItem(
        id: 3,
        text: 'ثالث',
        targetCount: 2,
        audioAsset: 'assets/audio/azkar/c.mp3',
      ),
    ];

    test('the playing stream updates the loaded state', () async {
      final cubit = makeCubit(items: audioItems);
      addTearDown(cubit.close);
      await load(cubit);

      audio.emitPlaying(true);
      await flush();
      expect((cubit.state as ReaderLoaded).isPlaying, isTrue);

      audio.emitPlaying(false);
      await flush();
      expect((cubit.state as ReaderLoaded).isPlaying, isFalse);
    });

    test('togglePlayback plays the playlist from the current item', () async {
      final cubit = makeCubit(items: audioItems);
      addTearDown(cubit.close);
      await load(cubit);

      await cubit.togglePlaybackForItem(3);

      expect(audio.playCalls, hasLength(1));
      expect(audio.playCalls.single.paths, [
        'assets/audio/azkar/a.mp3',
        'assets/audio/azkar/c.mp3',
      ]);
      expect(audio.playCalls.single.startIndex, 1);
    });

    test('toggling the active item pauses while audio is playing', () async {
      final cubit = makeCubit(items: audioItems);
      addTearDown(cubit.close);
      await load(cubit);
      await cubit.togglePlaybackForItem(1);
      audio.emitCurrentIndex(0);
      audio.emitPlaying(true);
      await flush();

      await cubit.togglePlaybackForItem(1);

      expect(audio.pauseCalls, 1);
      expect(audio.playCalls, hasLength(1));
    });

    test(
      'togglePlayback resumes a paused playlist instead of restarting',
      () async {
        final cubit = makeCubit(items: audioItems);
        addTearDown(cubit.close);
        await load(cubit);

        await cubit.togglePlaybackForItem(1); // starts the playlist
        audio.emitCurrentIndex(0);
        audio.emitPlaying(true);
        await flush();
        await cubit.togglePlaybackForItem(1); // pause
        audio.emitPlaying(false);
        await flush();
        await cubit.togglePlaybackForItem(1); // resume

        expect(audio.playCalls, hasLength(1));
        expect(audio.resumeCalls, 1);
      },
    );

    test('playing another item after a pause starts that item', () async {
      final cubit = makeCubit(items: audioItems);
      addTearDown(cubit.close);
      await load(cubit);

      await cubit.togglePlaybackForItem(1);
      audio.emitCurrentIndex(0);
      audio.emitPlaying(true);
      await flush();
      await cubit.togglePlaybackForItem(1); // pause
      audio.emitPlaying(false);
      await flush();
      await cubit.togglePlaybackForItem(3); // another card

      expect(audio.resumeCalls, 0);
      expect(audio.playCalls, hasLength(2));
      expect(audio.playCalls.last.startIndex, 1);
    });

    test('the playlist index marks the active card', () async {
      final cubit = makeCubit(items: audioItems);
      addTearDown(cubit.close);
      await load(cubit);
      await cubit.togglePlaybackForItem(1);

      audio.emitCurrentIndex(0);
      await flush();
      expect((cubit.state as ReaderLoaded).playingItemId, 1);

      audio.emitCurrentIndex(1); // auto-continue to the next audio item
      await flush();
      expect((cubit.state as ReaderLoaded).playingItemId, 3);
    });

    test('the end of the playlist frees the control to play again', () async {
      final cubit = makeCubit(items: audioItems);
      addTearDown(cubit.close);
      await load(cubit);
      await cubit.togglePlaybackForItem(1);
      audio.emitCurrentIndex(0);
      audio.emitCompleted(true);
      audio.emitPlaying(false);
      await flush();
      await cubit.togglePlaybackForItem(1);

      expect(audio.playCalls, hasLength(2));
    });

    test('toggling a silent item is a no-op', () async {
      final cubit = makeCubit(
        items: const [
          AzkarItem(
            id: 1,
            text: 'أول',
            targetCount: 1,
            audioAsset: 'assets/audio/azkar/a.mp3',
          ),
          AzkarItem(id: 2, text: 'ثانٍ', targetCount: 1),
        ],
      );
      addTearDown(cubit.close);
      await load(cubit);

      await cubit.togglePlaybackForItem(2);

      expect(audio.playCalls, isEmpty);
    });
  });

  group('volume interception', () {
    test('load enables interception when the setting is on', () async {
      final cubit = makeCubit(initialSettings: _countingSettings);
      addTearDown(cubit.close);

      await load(cubit);

      expect(volume.setEnabledCalls, [true]);
    });

    test('resync re-sends the current interception state', () async {
      final cubit = makeCubit(initialSettings: _countingSettings);
      addTearDown(cubit.close);
      await load(cubit);

      await cubit.resyncVolumeInterception();

      expect(volume.setEnabledCalls, [true, true]);
    });

    test('interception stays off when the setting is off', () async {
      final cubit = makeCubit(
        initialSettings: const ReadingSettings(
          fontSizeStep: 2,
          hapticsEnabled: true,
          volumeCountingEnabled: false,
        ),
      );
      addTearDown(cubit.close);

      await load(cubit);

      expect(volume.setEnabledCalls, [false]);
    });

    test(
      'hiding the counter disables interception until shown again',
      () async {
        final cubit = makeCubit(initialSettings: _countingSettings);
        addTearDown(cubit.close);
        await load(cubit);

        await cubit.setVolumeInterceptionActive(false);
        await cubit.setVolumeInterceptionActive(true);

        expect(volume.setEnabledCalls, [true, false, true]);
      },
    );

    test(
      'turning the setting off through updateSettings disables interception',
      () async {
        final cubit = makeCubit(initialSettings: _countingSettings);
        addTearDown(cubit.close);
        await load(cubit);

        await cubit.updateSettings(
          const ReadingSettings.defaults().copyWith(
            volumeCountingEnabled: false,
          ),
        );

        expect(volume.setEnabledCalls.last, isFalse);
      },
    );

    test('close disables interception', () async {
      final cubit = makeCubit(initialSettings: _countingSettings);
      await load(cubit);

      await cubit.close();

      expect(volume.setEnabledCalls.last, isFalse);
    });
  });

  group('category title', () {
    test('load resolves the category title for copying', () async {
      final cubit = makeCubit(
        categories: const [
          AzkarCategory(
            key: 'test',
            title: 'أذكار الصباح',
            cardTitle: 'الصباح',
          ),
        ],
      );
      addTearDown(cubit.close);

      final state = await load(cubit);

      expect(state.categoryTitle, 'أذكار الصباح');
    });

    test('load keeps an empty title when categories fail', () async {
      final cubit = makeCubit(categoriesFailure: const UnknownFailure());
      addTearDown(cubit.close);

      final state = await load(cubit);

      expect(state.categoryTitle, isEmpty);
      expect(state.items, _items);
    });
  });

  group('custom category session', () {
    const customCategory = CustomCategory(
      category: AzkarCategory(
        key: 'test',
        title: 'أذكاري',
        cardTitle: 'أذكاري',
      ),
      items: [AzkarItem(id: 1, text: 'ذكر خاص', targetCount: 5)],
    );

    test(
      'applyUpdatedItems keeps counts by id, even above a lowered target',
      () async {
        final cubit = makeCubit();
        addTearDown(cubit.close);
        await load(cubit);
        cubit.incrementAt((cubit.state as ReaderLoaded).currentIndex);
        cubit.incrementAt(
          (cubit.state as ReaderLoaded).currentIndex,
        ); // completes item 1 (target 2), moves to item 2
        await flush();
        final stopsBefore = audio.stopCalls;

        cubit.applyUpdatedItems(const [
          AzkarItem(id: 2, text: 'ثانٍ', targetCount: 1),
          AzkarItem(id: 1, text: 'أول', targetCount: 1),
        ]);

        final state = cubit.state as ReaderLoaded;
        expect(state.items.first.id, 2);
        // Item 1 had 2 counts and its new target is 1: the above-target
        // progress is kept, not clamped away.
        expect(state.counts, [0, 2]);
        expect(state.currentIndex, inInclusiveRange(0, state.items.length - 1));
        expect(state.isPlaying, isFalse);
        // The playlist no longer matches the items: playback was stopped.
        expect(audio.stopCalls, greaterThan(stopsBefore));
      },
    );

    test(
      'applyUpdatedItems with identical items leaves audio playing',
      () async {
        final cubit = makeCubit();
        addTearDown(cubit.close);
        await load(cubit);
        final state = cubit.state as ReaderLoaded;
        final stopsBefore = audio.stopCalls;

        cubit.applyUpdatedItems(
          state.items,
          categoryTitle: state.categoryTitle,
        );

        expect(audio.stopCalls, stopsBefore);
      },
    );

    test('applyUpdatedItems on an emptied list keeps the state safe', () async {
      final cubit = makeCubit();
      addTearDown(cubit.close);
      await load(cubit);

      cubit.applyUpdatedItems(const []);

      final state = cubit.state as ReaderLoaded;
      expect(state.items, isEmpty);
      expect(state.counts, isEmpty);
      expect(state.currentIndex, 0);
      expect(state.currentItem, isNull);
    });

    test('refreshCategory re-reads items keeping progress', () async {
      final repositoryItems = {
        'test': [const AzkarItem(id: 1, text: 'أول', targetCount: 3)],
      };
      final repository = FakeAdhkarRepository(itemsByKey: repositoryItems);
      final cubit = ReaderCubit(
        repository: repository,
        settingsRepository: FakeAdhkarSettingsRepository(),
        audioPlayer: audio,
        hapticFeedback: (kind) async => hapticKinds.add(kind),
      );
      addTearDown(cubit.close);
      await cubit.load('test');
      cubit.incrementAt((cubit.state as ReaderLoaded).currentIndex);
      await flush();

      repository.itemsByKey = {
        'test': [
          const AzkarItem(id: 1, text: 'أول معدل', targetCount: 1),
          const AzkarItem(id: 2, text: 'جديد', targetCount: 2),
        ],
      };
      await cubit.refreshCategory();

      final state = cubit.state as ReaderLoaded;
      expect(state.items, hasLength(2));
      expect(state.items.first.text, 'أول معدل');
      expect(state.counts, [1, 0]); // kept by id, clamped to the new target
    });

    test('load flags a custom category and a modified built-in', () async {
      final custom = FakeCustomAzkarRepository(
        saved: const CustomAzkarData(
          customCategories: [customCategory],
          builtInEdits: {
            'test': BuiltInEdit(targetOverrides: {1: 4}),
          },
        ),
      );
      final cubit = makeCubit(custom: custom);
      addTearDown(cubit.close);

      final state = await load(cubit);

      expect(state.isCustomCategory, isTrue);
      expect(state.isBuiltInModified, isTrue);
    });

    test('deleteCustomCategory removes the open category', () async {
      final custom = FakeCustomAzkarRepository(
        saved: const CustomAzkarData(customCategories: [customCategory]),
      );
      final cubit = makeCubit(custom: custom);
      addTearDown(cubit.close);
      await load(cubit);

      final result = await cubit.deleteCustomCategory();

      expect(result, isA<Success<void>>());
      expect(custom.saved.customCategories, isEmpty);
    });

    test('a failed delete returns the failure and keeps the data', () async {
      final custom = FakeCustomAzkarRepository(
        saved: const CustomAzkarData(customCategories: [customCategory]),
        writeFailure: const UnknownFailure(),
      );
      final cubit = makeCubit(custom: custom);
      addTearDown(cubit.close);
      await load(cubit);

      final result = await cubit.deleteCustomCategory();

      expect(result, isA<FailureResult<void>>());
      expect(custom.saved.customCategories, hasLength(1));
    });

    test('restoreBuiltInCategory drops the edit and refreshes', () async {
      final custom = FakeCustomAzkarRepository(
        saved: const CustomAzkarData(
          builtInEdits: {
            'test': BuiltInEdit(targetOverrides: {1: 4}),
          },
        ),
      );
      final repository = FakeAdhkarRepository(
        itemsByKey: {
          'test': [const AzkarItem(id: 1, text: 'أول', targetCount: 4)],
        },
      );
      final cubit = ReaderCubit(
        repository: repository,
        settingsRepository: FakeAdhkarSettingsRepository(),
        audioPlayer: audio,
        hapticFeedback: (kind) async => hapticKinds.add(kind),
        customRepository: custom,
      );
      addTearDown(cubit.close);
      await cubit.load('test');

      repository.itemsByKey = {
        'test': [const AzkarItem(id: 1, text: 'أول', targetCount: 2)],
      };
      final result = await cubit.restoreBuiltInCategory();

      expect(result, isA<Success<void>>());
      expect(custom.saved.builtInEdits, isEmpty);
      final state = cubit.state as ReaderLoaded;
      expect(state.items.single.targetCount, 2);
      expect(state.isBuiltInModified, isFalse);
    });
  });
}

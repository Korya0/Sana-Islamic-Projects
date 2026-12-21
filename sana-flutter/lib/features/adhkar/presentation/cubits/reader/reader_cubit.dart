import 'dart:async';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';
import 'package:sana/features/adhkar/domain/entities/custom_azkar_data.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_settings_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/custom_azkar_repository.dart';
import 'package:sana/features/adhkar/domain/services/adhkar_audio_player.dart';
import 'package:sana/features/adhkar/domain/services/count_cooldown.dart';
import 'package:sana/features/adhkar/domain/services/volume_buttons_service.dart';
import 'package:sana/features/adhkar/domain/services/volume_direction.dart';
import 'package:sana/features/adhkar/presentation/cubits/reader/reader_state.dart';
import 'package:sana/features/adhkar/presentation/utils/adhkar_haptics.dart';

/// Reading session logic (spec Parts 1, 5, 6): session-only counters,
/// navigation to the first incomplete item, exit-confirmation and
/// completion signals, haptics, and volume-button counting hooks.
/// Audio itself is owned by [AdhkarAudioPlayer] (task 6); this cubit only
/// stops it on manual navigation, load, and close.
class ReaderCubit extends Cubit<ReaderState> {
  ReaderCubit({
    required this._repository,
    required this._settingsRepository,
    required this._audioPlayer,
    this._hapticFeedback,
    this._customRepository,
    VolumeButtonsService? volumeButtons,
    this._countCooldown,
    DateTime Function()? now,
    ReaderState initialState = const ReaderInitial(),
  }) : _volumeButtons = volumeButtons,
       _now = now ?? DateTime.now,
       super(initialState) {
    _volumeSubscription = volumeButtons?.events.listen(_onVolumeDirection);
    _playingSubscription = _audioPlayer.playingStream.listen(_onPlayingChanged);
    _playlistIndexSubscription = _audioPlayer.currentIndexStream.listen(
      _onPlaylistIndexChanged,
    );
    _completedSubscription = _audioPlayer.completedStream.listen(
      _onPlaybackCompleted,
    );
  }

  final AdhkarRepository _repository;
  final AdhkarSettingsRepository _settingsRepository;
  final AdhkarAudioPlayer _audioPlayer;
  final AdhkarHapticFeedback? _hapticFeedback;
  final CustomAzkarRepository? _customRepository;
  final VolumeButtonsService? _volumeButtons;
  final CountCooldown? _countCooldown;
  final DateTime Function() _now;
  StreamSubscription<VolumeDirection>? _volumeSubscription;
  StreamSubscription<bool>? _playingSubscription;
  StreamSubscription<int>? _playlistIndexSubscription;
  StreamSubscription<bool>? _completedSubscription;

  /// Whether the counter is actually visible (no sheet or dialog over it).
  bool _volumeInterceptionActive = true;

  /// How many sheets or dialogs currently cover the counter; volume
  /// counting pauses while any is open.
  int _volumeCoverCount = 0;

  /// The open category key, for custom/edit lookups after an edit.
  String _categoryKey = '';

  /// Whether the audio playlist for this session is loaded, so toggling
  /// resumes it instead of restarting from the current card.
  bool _hasPlaylist = false;

  /// Item ids parallel to the loaded playlist's sources, so the player's
  /// current index resolves to the card that is actually playing.
  List<int> _playlistItemIds = const [];

  Future<void> load(String categoryKey) async {
    emit(const ReaderLoading());
    _categoryKey = categoryKey;
    await _stopAudio();
    final (settings, result, categoriesResult, custom) = await (
      _settingsRepository.readSettings(),
      _repository.getItems(categoryKey),
      _repository.getCategories(),
      _readCustom(),
    ).wait;
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        emit(
          ReaderLoaded(
            items: value,
            counts: List<int>.filled(value.length, 0),
            currentIndex: 0,
            settings: settings,
            categoryTitle: _titleOf(categoriesResult, categoryKey),
            isCustomCategory: custom.hasCustomCategory(categoryKey),
            isBuiltInModified: custom.isBuiltInModified(categoryKey),
          ),
        );
        await _syncVolumeInterception();
      case FailureResult(:final failure):
        emit(ReaderFailed(failure));
    }
  }

  /// Custom data for the session flags; the read never fails (defaults).
  Future<CustomAzkarData> _readCustom() async {
    final customRepository = _customRepository;
    if (customRepository == null) return const CustomAzkarData();
    return customRepository.read();
  }

  /// Replaces the session items after a category edit (spec Part 3): counts
  /// follow each item by id, keeping any above-target progress (clamped only
  /// to the shared count cap), and the current index stays in range.
  /// Playing audio is stopped because the playlist may no longer match the
  /// items.
  void applyUpdatedItems(List<AzkarItem> items, {String? categoryTitle}) {
    final current = state;
    if (isClosed || current is! ReaderLoaded) return;
    // A visit to the editor that changed nothing must not disturb the
    // session (or kill playback).
    if (listEquals(items, current.items) &&
        (categoryTitle == null || categoryTitle == current.categoryTitle)) {
      return;
    }
    final countsById = <int, int>{
      for (var i = 0; i < current.items.length; i++)
        current.items[i].id: current.counts[i],
    };
    final counts = [
      for (final item in items)
        (countsById[item.id] ?? 0).clamp(0, AdhkarLimits.countCap),
    ];
    final currentIndex = items.isEmpty
        ? 0
        : current.currentIndex.clamp(0, items.length - 1);
    // Deliberately unawaited: the playlist may no longer match the items,
    // so the player is stopped in the background before the new state.
    unawaited(_stopAudio());
    emit(
      current.copyWith(
        items: items,
        counts: counts,
        currentIndex: currentIndex,
        categoryTitle: categoryTitle,
        isPlaying: false,
      ),
    );
  }

  /// Re-reads the category after an edit elsewhere (spec Part 3 line 91),
  /// keeping the session counts, and refreshes the custom/edit flags.
  Future<void> refreshCategory() async {
    if (isClosed || state is! ReaderLoaded) return;
    final categoryKey = _categoryKey;
    final (itemsResult, categoriesResult, custom) = await (
      _repository.getItems(categoryKey),
      _repository.getCategories(),
      _readCustom(),
    ).wait;
    if (isClosed || itemsResult is! Success<List<AzkarItem>>) return;
    applyUpdatedItems(
      itemsResult.value,
      categoryTitle: _titleOf(categoriesResult, categoryKey),
    );
    final current = state;
    if (current is ReaderLoaded) {
      emit(
        current.copyWith(
          isCustomCategory: custom.hasCustomCategory(categoryKey),
          isBuiltInModified: custom.isBuiltInModified(categoryKey),
        ),
      );
    }
  }

  /// Deletes the open custom category (spec Part 3). The view confirms and
  /// leaves the reader on success; the draft-free content is gone for good.
  Future<Result<void>> deleteCustomCategory() async {
    final customRepository = _customRepository;
    if (customRepository == null) return const Success<void>(null);
    final custom = await customRepository.read();
    final result = await customRepository.write(
      custom.withoutCustomCategory(_categoryKey),
    );
    return result;
  }

  /// Drops the saved edits of the open built-in category and refreshes the
  /// session with the original bundled content.
  Future<Result<void>> restoreBuiltInCategory() async {
    final customRepository = _customRepository;
    if (customRepository == null) return const Success<void>(null);
    final custom = await customRepository.read();
    final result = await customRepository.write(
      custom.withoutBuiltInEdit(_categoryKey),
    );
    if (isClosed) return result;
    if (result is Success<void>) await refreshCategory();
    return result;
  }

  /// Full category name for the header and copied text; empty when the
  /// categories lookup fails, since the reader itself still works.
  String _titleOf(Result<List<AzkarCategory>> result, String categoryKey) {
    switch (result) {
      case Success(:final value):
        return value.titleForKey(categoryKey) ?? '';
      case FailureResult():
        return '';
    }
  }

  /// Persists [settings] and applies them to the live session. On failure
  /// the current state is kept and the [Result] is returned for the view.
  Future<Result<void>> updateSettings(ReadingSettings settings) async {
    final result = await _settingsRepository.writeSettings(settings);
    if (isClosed) return result;
    final current = state;
    if (result is Success<void> && current is ReaderLoaded) {
      emit(current.copyWith(settings: settings));
      await _syncVolumeInterception();
    }
    return result;
  }

  /// Marks the counter visible (or hidden on exit), so volume interception
  /// only runs while the reader is actually on screen.
  Future<void> setVolumeInterceptionActive(bool active) async {
    if (isClosed) return;
    _volumeInterceptionActive = active;
    await _syncVolumeInterception();
  }

  /// Pauses volume counting while a sheet or dialog covers the counter.
  Future<void> pushVolumeCover() async {
    if (isClosed) return;
    _volumeCoverCount++;
    await _syncVolumeInterception();
  }

  /// Resumes volume counting once the covering sheet or dialog closes.
  Future<void> popVolumeCover() async {
    if (isClosed) return;
    if (_volumeCoverCount > 0) _volumeCoverCount--;
    await _syncVolumeInterception();
  }

  /// Runs [body] with volume counting paused, resuming it afterwards even
  /// when [body] throws.
  Future<void> withVolumeCovered(Future<void> Function() body) async {
    await pushVolumeCover();
    try {
      await body();
    } finally {
      if (!isClosed) await popVolumeCover();
    }
  }

  Future<void> _syncVolumeInterception() async {
    final current = state;
    final enabled =
        current is ReaderLoaded &&
        _volumeInterceptionActive &&
        _volumeCoverCount == 0 &&
        current.settings.volumeCountingEnabled;
    await _volumeButtons?.setEnabled(enabled);
  }

  /// Re-sends the current interception state: the native side drops it when
  /// the app is backgrounded, so the view calls this on resume.
  Future<void> resyncVolumeInterception() async {
    if (isClosed) return;
    await _syncVolumeInterception();
  }

  /// One tap on the card at [index]: counts it (respecting the cooldown)
  /// and focuses it, moving on to the first incomplete item when it
  /// completes. [reveal] also asks the list to scroll to it (the volume-up
  /// jump); a plain tap never moves the list.
  void incrementAt(int index, {bool reveal = false}) {
    final current = state;
    if (isClosed || current is! ReaderLoaded) return;
    if (index < 0 || index >= current.items.length) return;
    final count = current.counts[index];
    if (count >= AdhkarLimits.countCap) return;
    final item = current.items[index];
    final cooldown = _countCooldown;
    if (cooldown != null) {
      final now = _now();
      if (!cooldown.canCount(
        item.text,
        adaptive: current.settings.countCooldownEnabled,
        now: now,
      )) {
        return;
      }
      cooldown.markCounted(now);
    }
    final wasIncomplete = count < item.targetCount;

    final counts = [...current.counts]..[index] = count + 1;
    _hapticCount(current.settings);

    var currentIndex = index;
    var focusSignal = current.focusSignal;
    if (reveal) focusSignal++;
    var completionSignal = current.completionSignal;
    // Only the tap that reaches the target completes the item and moves on;
    // later taps on a completed item keep counting above its target.
    if (wasIncomplete && counts[index] >= item.targetCount) {
      _hapticCompletion(current.settings);
      final firstIncomplete = current.firstIncompleteIndexIn(counts);
      if (firstIncomplete == -1) {
        completionSignal++;
      } else {
        currentIndex = firstIncomplete;
        focusSignal++;
      }
    }
    emit(
      current.copyWith(
        counts: counts,
        currentIndex: currentIndex,
        focusSignal: focusSignal,
        completionSignal: completionSignal,
      ),
    );
  }

  /// One decrement on the card at [index], floored at zero; focuses it.
  void decrementAt(int index) {
    final current = state;
    if (isClosed || current is! ReaderLoaded) return;
    if (index < 0 || index >= current.items.length) return;
    if (current.counts[index] == 0) return;
    final counts = [...current.counts];
    counts[index]--;
    _hapticCount(current.settings);
    emit(
      current.copyWith(
        counts: counts,
        currentIndex: index,
        focusSignal: index == current.currentIndex
            ? current.focusSignal
            : current.focusSignal + 1,
      ),
    );
  }

  /// Clears the counter of the card at [index] after the view confirmed it.
  void resetAt(int index) {
    final current = state;
    if (isClosed || current is! ReaderLoaded) return;
    if (index < 0 || index >= current.items.length) return;
    if (current.counts[index] == 0) return;
    final counts = [...current.counts]..[index] = 0;
    _hapticCount(current.settings);
    emit(
      current.copyWith(
        counts: counts,
        currentIndex: index,
        focusSignal: index == current.currentIndex
            ? current.focusSignal
            : current.focusSignal + 1,
      ),
    );
  }

  void next() => _navigate(1);

  void previous() => _navigate(-1);

  /// Play/pause for the bundled audio (spec Part 6) of the current card.
  Future<void> togglePlayback() async {
    final current = state;
    if (current is! ReaderLoaded) return;
    final item = current.currentItem;
    if (item == null) return;
    await togglePlaybackForItem(item.id);
  }

  /// Play/pause for one item's recording: starts a playlist at [itemId],
  /// pauses the active item, or resumes it. Another item always starts its
  /// own playlist, never the paused one of a different card.
  Future<void> togglePlaybackForItem(int itemId) async {
    final current = state;
    if (isClosed || current is! ReaderLoaded) return;
    final index = current.items.indexWhere((item) => item.id == itemId);
    if (index < 0 || current.items[index].audioAsset == null) return;
    final isActive = current.playingItemId == itemId;
    if (isActive && current.isPlaying) {
      await _audioPlayer.pause();
      return;
    }
    if (isActive && _hasPlaylist) {
      await _audioPlayer.resume();
      return;
    }
    final paths = <String>[];
    final ids = <int>[];
    var startIndex = -1;
    for (final item in current.items) {
      final asset = item.audioAsset;
      if (asset == null) continue;
      if (item.id == itemId) startIndex = paths.length;
      paths.add(asset);
      ids.add(item.id);
    }
    if (paths.isEmpty || startIndex < 0) return;
    await _stopAudio();
    if (isClosed) return;
    _hasPlaylist = true;
    _playlistItemIds = ids;
    await _audioPlayer.playItems(paths, startIndex: startIndex);
  }

  void _onPlaylistIndexChanged(int index) {
    if (!_hasPlaylist || index < 0 || index >= _playlistItemIds.length) return;
    final current = state;
    final itemId = _playlistItemIds[index];
    if (isClosed ||
        current is! ReaderLoaded ||
        current.playingItemId == itemId) {
      return;
    }
    emit(current.copyWith(playingItemId: () => itemId));
  }

  void _onPlayingChanged(bool isPlaying) {
    final current = state;
    if (isClosed || current is! ReaderLoaded) return;
    if (current.isPlaying == isPlaying) return;
    emit(current.copyWith(isPlaying: isPlaying));
  }

  void _onPlaybackCompleted(bool completed) {
    if (!completed) return;
    // The playlist ended: a later play must start over from the card
    // instead of resuming a finished playlist.
    _hasPlaylist = false;
    _playlistItemIds = const [];
    final current = state;
    if (isClosed || current is! ReaderLoaded) return;
    if (!current.isPlaying && current.playingItemId == null) return;
    emit(current.copyWith(isPlaying: false, playingItemId: () => null));
  }

  void _navigate(int delta) {
    final current = state;
    if (isClosed || current is! ReaderLoaded || current.items.isEmpty) {
      return;
    }
    var target = current.currentIndex + delta;
    if (target > current.items.length - 1) {
      // Reaching the end returns to the first incomplete zikr (Part 1).
      final firstIncomplete = current.firstIncompleteIndex;
      if (firstIncomplete == -1 || firstIncomplete == current.currentIndex) {
        return;
      }
      target = firstIncomplete;
    }
    target = target.clamp(0, current.items.length - 1);
    if (target == current.currentIndex) return;
    // Manual card navigation stops playback, like leaving (Part 6); the
    // card's control must reflect that instead of a stuck pause icon.
    unawaited(_stopAudio());
    emit(current.copyWith(currentIndex: target, isPlaying: false));
  }

  void _onVolumeDirection(VolumeDirection direction) {
    final current = state;
    if (isClosed || current is! ReaderLoaded) return;
    if (!_volumeInterceptionActive || _volumeCoverCount > 0) return;
    if (!current.settings.volumeCountingEnabled) return;
    switch (direction) {
      case VolumeDirection.up:
        final firstIncomplete = current.firstIncompleteIndex;
        incrementAt(
          firstIncomplete == -1 ? current.currentIndex : firstIncomplete,
          reveal: true,
        );
      case VolumeDirection.down:
        decrementAt(current.currentIndex);
    }
  }

  void _hapticCount(ReadingSettings settings) => unawaited(
    playAdhkarHaptics(
      settings,
      AdhkarHapticKind.count,
      feedback: _hapticFeedback,
    ),
  );

  void _hapticCompletion(ReadingSettings settings) => unawaited(
    playAdhkarHaptics(
      settings,
      AdhkarHapticKind.completion,
      feedback: _hapticFeedback,
    ),
  );

  Future<void> _stopAudio({bool notify = true}) async {
    _hasPlaylist = false;
    _playlistItemIds = const [];
    if (notify && !isClosed) {
      final current = state;
      if (current is ReaderLoaded && current.playingItemId != null) {
        emit(current.copyWith(playingItemId: () => null));
      }
    }
    try {
      await _audioPlayer.stop();
    } on Object {
      // Best effort: stopping already-finished playback must not break
      // navigation, loading, or closing.
      return;
    }
  }

  @override
  Future<void> close() async {
    await _volumeSubscription?.cancel();
    await _playingSubscription?.cancel();
    await _playlistIndexSubscription?.cancel();
    await _completedSubscription?.cancel();
    await _volumeButtons?.setEnabled(false);
    await _stopAudio(notify: false);
    return super.close();
  }
}

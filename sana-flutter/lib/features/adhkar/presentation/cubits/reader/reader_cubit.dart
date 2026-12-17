import 'dart:async';

import 'package:flutter/services.dart'
    show HapticFeedback, MissingPluginException;
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_settings_repository.dart';
import 'package:sana/features/adhkar/domain/services/adhkar_audio_player.dart';
import 'package:sana/features/adhkar/domain/services/volume_buttons_service.dart';
import 'package:sana/features/adhkar/domain/services/volume_direction.dart';
import 'package:sana/features/adhkar/presentation/cubits/reader/reader_state.dart';

/// Kind of haptic feedback the reader requests while counting: a strong
/// pulse per count and a double strong pulse when an item completes
/// (the old app's proven pattern).
enum ReaderHapticKind { count, completion }

/// Performs haptic feedback. Injectable so cubit tests fake it instead
/// of going through platform channels; defaults to [HapticFeedback].
typedef ReaderHapticFeedback = Future<void> Function(ReaderHapticKind kind);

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
    VolumeButtonsService? volumeButtons,
  }) : _volumeButtons = volumeButtons,
       super(const ReaderInitial()) {
    _volumeSubscription = volumeButtons?.events.listen(_onVolumeDirection);
    _playingSubscription = _audioPlayer.playingStream.listen(_onPlayingChanged);
    _completedSubscription = _audioPlayer.completedStream.listen(
      _onPlaybackCompleted,
    );
  }

  final AdhkarRepository _repository;
  final AdhkarSettingsRepository _settingsRepository;
  final AdhkarAudioPlayer _audioPlayer;
  final ReaderHapticFeedback? _hapticFeedback;
  final VolumeButtonsService? _volumeButtons;
  StreamSubscription<VolumeDirection>? _volumeSubscription;
  StreamSubscription<bool>? _playingSubscription;
  StreamSubscription<bool>? _completedSubscription;

  /// Whether the counter is actually visible (no sheet or dialog over it).
  bool _volumeInterceptionActive = true;

  /// Whether the audio playlist for this session is loaded, so toggling
  /// resumes it instead of restarting from the current card.
  bool _hasPlaylist = false;

  Future<void> load(String categoryKey) async {
    emit(const ReaderLoading());
    await _stopAudio();
    final (settings, result, categoriesResult) = await (
      _settingsRepository.readSettings(),
      _repository.getItems(categoryKey),
      _repository.getCategories(),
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
          ),
        );
        await _syncVolumeInterception();
      case FailureResult(:final failure):
        emit(ReaderFailed(failure));
    }
  }

  /// Full category name for the header and copied text; empty when the
  /// categories lookup fails, since the reader itself still works.
  String _titleOf(Result<List<AzkarCategory>> result, String categoryKey) {
    switch (result) {
      case Success(:final value):
        for (final category in value) {
          if (category.key == categoryKey) return category.title;
        }
      case FailureResult():
        break;
    }
    return '';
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

  /// Disables hardware volume interception while a sheet or dialog covers
  /// the counter, and restores it afterwards (spec Part 5).
  Future<void> setVolumeInterceptionActive(bool active) async {
    if (isClosed) return;
    _volumeInterceptionActive = active;
    await _syncVolumeInterception();
  }

  Future<void> _syncVolumeInterception() async {
    final current = state;
    final enabled =
        current is ReaderLoaded &&
        _volumeInterceptionActive &&
        current.settings.volumeCountingEnabled;
    try {
      await _volumeButtons?.setEnabled(enabled);
    } on MissingPluginException {
      // Platform without the native bridge (non-Android).
    }
  }

  /// Re-sends the current interception state: the native side drops it when
  /// the app is backgrounded, so the view calls this on resume.
  Future<void> resyncVolumeInterception() async {
    if (isClosed) return;
    await _syncVolumeInterception();
  }

  void increment() {
    final current = state;
    if (isClosed || current is! ReaderLoaded) return;
    _incrementAt(current, current.currentIndex);
  }

  void decrement() {
    final current = state;
    if (isClosed || current is! ReaderLoaded) return;
    _decrementAt(current, current.currentIndex);
  }

  void resetCurrent() {
    final current = state;
    if (isClosed || current is! ReaderLoaded || current.items.isEmpty) {
      return;
    }
    if (current.counts[current.currentIndex] == 0) return;
    final counts = [...current.counts]..[current.currentIndex] = 0;
    _hapticCount(current.settings);
    emit(current.copyWith(counts: counts));
  }

  void next() => _navigate(1);

  void previous() => _navigate(-1);

  /// Play/pause for the bundled audio (spec Part 6): starts the playlist at
  /// the current card, resumes a paused one, or pauses while playing.
  Future<void> togglePlayback() async {
    final current = state;
    if (isClosed || current is! ReaderLoaded || current.items.isEmpty) return;
    if (current.isPlaying) {
      await _audioPlayer.pause();
      return;
    }
    if (_hasPlaylist) {
      await _audioPlayer.resume();
      return;
    }
    final paths = <String>[];
    var startIndex = -1;
    for (var i = 0; i < current.items.length; i++) {
      final asset = current.items[i].audioAsset;
      if (asset == null) continue;
      if (i >= current.currentIndex && startIndex < 0) {
        startIndex = paths.length;
      }
      paths.add(asset);
    }
    if (paths.isEmpty || startIndex < 0) return;
    _hasPlaylist = true;
    await _audioPlayer.playItems(paths, startIndex: startIndex);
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
    final current = state;
    if (isClosed || current is! ReaderLoaded || !current.isPlaying) return;
    emit(current.copyWith(isPlaying: false));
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
    if (!current.settings.volumeCountingEnabled) return;
    switch (direction) {
      case VolumeDirection.up:
        final firstIncomplete = current.firstIncompleteIndex;
        _incrementAt(
          current,
          firstIncomplete == -1 ? current.currentIndex : firstIncomplete,
        );
      case VolumeDirection.down:
        _decrementAt(current, current.currentIndex);
    }
  }

  void _incrementAt(ReaderLoaded current, int index) {
    if (index < 0 || index >= current.items.length) return;
    final item = current.items[index];
    if (current.counts[index] >= item.targetCount) return;
    if (current.counts[index] >= AdhkarLimits.countCap) return;

    final counts = [...current.counts];
    counts[index]++;
    _hapticCount(current.settings);

    var currentIndex = current.currentIndex;
    var completionSignal = current.completionSignal;
    if (counts[index] >= item.targetCount) {
      _hapticCompletion(current.settings);
      final firstIncomplete = _firstIncompleteIndex(current, counts);
      if (firstIncomplete == -1) {
        completionSignal++;
      } else {
        currentIndex = firstIncomplete;
      }
    }
    emit(
      current.copyWith(
        counts: counts,
        currentIndex: currentIndex,
        completionSignal: completionSignal,
      ),
    );
  }

  void _decrementAt(ReaderLoaded current, int index) {
    if (index < 0 || index >= current.items.length) return;
    if (current.counts[index] == 0) return;
    final counts = [...current.counts];
    counts[index]--;
    _hapticCount(current.settings);
    emit(current.copyWith(counts: counts));
  }

  int _firstIncompleteIndex(ReaderLoaded current, List<int> counts) {
    for (var i = 0; i < current.items.length; i++) {
      if (counts[i] < current.items[i].targetCount) return i;
    }
    return -1;
  }

  void _hapticCount(ReadingSettings settings) =>
      unawaited(_haptic(ReaderHapticKind.count, settings));

  void _hapticCompletion(ReadingSettings settings) =>
      unawaited(_haptic(ReaderHapticKind.completion, settings));

  Future<void> _haptic(ReaderHapticKind kind, ReadingSettings settings) async {
    if (!settings.hapticsEnabled) return;
    try {
      await (_hapticFeedback ?? _systemHaptics)(kind);
    } on MissingPluginException {
      // Platform without haptics (e.g. desktop/web debug runs).
      return;
    }
  }

  static Future<void> _systemHaptics(ReaderHapticKind kind) async {
    switch (kind) {
      case ReaderHapticKind.count:
        await HapticFeedback.vibrate();
      case ReaderHapticKind.completion:
        await HapticFeedback.vibrate();
        await Future<void>.delayed(AppDurations.ms200);
        await HapticFeedback.vibrate();
    }
  }

  Future<void> _stopAudio() async {
    _hasPlaylist = false;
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
    await _completedSubscription?.cancel();
    try {
      await _volumeButtons?.setEnabled(false);
    } on MissingPluginException {
      // Platform without the native bridge (non-Android).
    }
    await _stopAudio();
    return super.close();
  }
}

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
import 'package:sana/features/adhkar/domain/services/count_cooldown.dart';
import 'package:sana/features/adhkar/domain/services/volume_buttons_service.dart';
import 'package:sana/features/adhkar/domain/services/volume_direction.dart';
import 'package:sana/features/adhkar/presentation/cubits/reader/reader_state.dart';
import 'package:sana/features/adhkar/presentation/utils/adhkar_haptics.dart';

/// Reading session logic (spec Parts 1 and 5): session-only counters,
/// navigation to the first incomplete item, exit-confirmation and
/// completion signals, haptics, and volume-button counting hooks.
class ReaderCubit extends Cubit<ReaderState> {
  ReaderCubit({
    required this._repository,
    required this._settingsRepository,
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
  }

  final AdhkarRepository _repository;
  final AdhkarSettingsRepository _settingsRepository;
  final AdhkarHapticFeedback? _hapticFeedback;
  final CustomAzkarRepository? _customRepository;
  final VolumeButtonsService? _volumeButtons;
  final CountCooldown? _countCooldown;
  final DateTime Function() _now;
  StreamSubscription<VolumeDirection>? _volumeSubscription;

  /// Whether the counter is actually visible (no sheet or dialog over it).
  bool _volumeInterceptionActive = true;

  /// How many sheets or dialogs currently cover the counter; volume
  /// counting pauses while any is open.
  int _volumeCoverCount = 0;

  /// The open category key, for custom/edit lookups after an edit.
  String _categoryKey = '';

  Future<void> load(String categoryKey) async {
    emit(const ReaderLoading());
    _categoryKey = categoryKey;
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
  void applyUpdatedItems(List<AzkarItem> items, {String? categoryTitle}) {
    final current = state;
    if (isClosed || current is! ReaderLoaded) return;
    // A visit to the editor that changed nothing must not disturb the
    // session.
    if (listEquals(items, current.items) &&
        (categoryTitle == null || categoryTitle == current.categoryTitle)) {
      return;
    }
    final countsById = <String, int>{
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
    emit(
      current.copyWith(
        items: items,
        counts: counts,
        currentIndex: currentIndex,
        categoryTitle: categoryTitle,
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
  void goToIndex(int index) {
    final current = state;
    if (isClosed || current is! ReaderLoaded) return;
    if (index < 0 || index >= current.items.length) return;
    if (index == current.currentIndex) return;
    emit(current.copyWith(currentIndex: index));
  }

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
    emit(current.copyWith(currentIndex: target));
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

  @override
  Future<void> close() async {
    await _volumeSubscription?.cancel();
    await _volumeButtons?.setEnabled(false);
    return super.close();
  }
}

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';
import 'package:sana/features/adhkar/domain/entities/saved_tasbeeh.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_progress.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_settings_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/tasbeeh_repository.dart';
import 'package:sana/features/adhkar/domain/services/count_cooldown.dart';
import 'package:sana/features/adhkar/domain/services/volume_buttons_service.dart';
import 'package:sana/features/adhkar/domain/services/volume_direction.dart';
import 'package:sana/features/adhkar/domain/utils/next_positive_id.dart';
import 'package:sana/features/adhkar/domain/validators/tasbeeh_validators.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_state.dart';
import 'package:sana/features/adhkar/presentation/utils/adhkar_haptics.dart';

/// Snapshot of the earliest unpersisted counter change for silent reverts.
typedef _CounterRevert = ({TasbeehItem item, TasbeehProgress progress});

/// Tasbeeh logic (spec Part 2): the saved items, the selected one, its
/// persisted counter (tap cycle, free cap, decrement/reset), item
/// management, and volume-button counting (spec Part 5).
///
/// Counter taps persist through a coalescing write pump: bursts produce at
/// most one in-flight write plus one follow-up, and a failed counter write
/// reverts only the count and daily snapshot on the latest item. User-
/// initiated mutations (select/add/edit/delete) await the pump and roll back
/// on failure, returning the [Result] for the caller to report.
class TasbeehCubit extends Cubit<TasbeehState> {
  TasbeehCubit({
    required this._repository,
    required this._settingsRepository,
    DateTime Function()? now,
    this._hapticFeedback,
    VolumeButtonsService? volumeButtons,
    this._countCooldown,
  }) : _now = now ?? DateTime.now,
       _volumeButtons = volumeButtons,
       super(const TasbeehLoading()) {
    _volumeSubscription = volumeButtons?.events.listen(_onVolumeDirection);
  }

  final TasbeehRepository _repository;
  final AdhkarSettingsRepository _settingsRepository;

  /// Injectable clock so day rollover and streaks are deterministic in tests.
  final DateTime Function() _now;

  final AdhkarHapticFeedback? _hapticFeedback;
  final VolumeButtonsService? _volumeButtons;
  final CountCooldown? _countCooldown;
  StreamSubscription<VolumeDirection>? _volumeSubscription;

  ReadingSettings _settings = const ReadingSettings.defaults();

  /// Whether the coalesced write pump still has work to settle.
  bool _needsWrite = false;
  Future<void>? _pumpFuture;
  Result<void> _lastWriteResult = const Success<void>(null);

  /// Earliest not-yet-persisted counter change; its count and progress are
  /// the revert target if the write carrying them fails.
  _CounterRevert? _pendingRevert;

  /// Whether the tasbeeh screen itself is showing. Unlike [ReaderCubit]
  /// this defaults to false: this cubit also serves the home section,
  /// where volume presses must keep adjusting the device volume.
  bool _counterScreenVisible = false;

  /// Sheets/dialogs covering the counter screen (settings, items, form,
  /// delete confirmation); volume counting pauses while any is open.
  int _volumeCoverCount = 0;

  Future<void> load() async {
    final (saved, settings) = await (
      _repository.read(),
      _settingsRepository.readSettings(),
    ).wait;
    if (isClosed) return;
    _settings = settings;
    final selectedId = saved.items.any((item) => item.id == saved.selectedId)
        ? saved.selectedId
        : (saved.items.isEmpty ? null : saved.items.first.id);
    // Rollover on load is kept in memory only; the next mutation writes it,
    // so opening the app never writes by itself.
    final rolled = _rollDay(saved.items, saved.progress, _now());
    emit(
      TasbeehLoaded(
        items: rolled.items,
        selectedId: selectedId,
        settings: settings,
        progress: rolled.progress,
      ),
    );
    await _syncVolumeInterception();
  }

  /// Applies a pending local-day rollover without writing to disk. The view
  /// and the home section call this on app resume; counts call it too.
  Future<void> refreshDay() async {
    if (isClosed) return;
    final current = state;
    if (current is! TasbeehLoaded) return;
    final rolled = _rollDay(current.items, current.progress, _now());
    if (rolled.progress == current.progress &&
        identical(rolled.items, current.items)) {
      return;
    }
    emit(current.copyWith(items: rolled.items, progress: rolled.progress));
  }

  /// Rolls the global stats and every item counter to [now]'s local day.
  /// Items reset only when a saved day key exists and is a different day, so
  /// legacy payloads without a date keep their counts until the first count.
  ({List<TasbeehItem> items, TasbeehProgress progress}) _rollDay(
    List<TasbeehItem> items,
    TasbeehProgress progress,
    DateTime now,
  ) {
    final dayChanged =
        progress.lastCountedDate != null && !progress.isSameLocalDay(now);
    final needsItemReset = dayChanged && items.any((item) => item.count != 0);
    return (
      items: needsItemReset
          ? [for (final item in items) item.copyWith(count: 0)]
          : items,
      progress: progress.rolledOver(now),
    );
  }

  TasbeehItem? _itemById(List<TasbeehItem> items, int? id) =>
      id == null ? null : items.itemById(id);

  /// Emits the day-rolled items/progress when the roll actually changed
  /// anything, so a same-day tap emits nothing extra.
  void _emitRolledOver(
    TasbeehLoaded current,
    ({List<TasbeehItem> items, TasbeehProgress progress}) rolled,
  ) {
    if (rolled.progress != current.progress ||
        !identical(rolled.items, current.items)) {
      emit(current.copyWith(items: rolled.items, progress: rolled.progress));
    }
  }

  /// Persists [settings] and applies them to the live screen. On failure the
  /// current state is kept and the [Result] is returned for the view.
  Future<Result<void>> updateSettings(ReadingSettings settings) async {
    final result = await _settingsRepository.writeSettings(settings);
    if (isClosed) return result;
    final current = state;
    if (result is Success<void> && current is TasbeehLoaded) {
      _settings = settings;
      emit(current.copyWith(settings: settings));
      await _syncVolumeInterception();
    }
    return result;
  }

  /// Marks the counter screen visible (or hidden on exit), so volume
  /// interception only runs while tasbeeh is actually on screen.
  Future<void> setVolumeInterceptionActive(bool active) async {
    if (isClosed) return;
    _counterScreenVisible = active;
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

  /// Re-sends the current interception state: the native side drops it when
  /// the app is backgrounded, so the view calls this on resume.
  Future<void> resyncVolumeInterception() async {
    if (isClosed) return;
    await _syncVolumeInterception();
  }

  Future<void> _syncVolumeInterception() async {
    final current = state;
    final enabled =
        current is TasbeehLoaded &&
        _counterScreenVisible &&
        _volumeCoverCount == 0 &&
        current.settings.volumeCountingEnabled;
    await _volumeButtons?.setEnabled(enabled);
  }

  void _onVolumeDirection(VolumeDirection direction) {
    final current = state;
    if (isClosed || current is! TasbeehLoaded) return;
    if (!_counterScreenVisible || _volumeCoverCount > 0) return;
    if (!current.settings.volumeCountingEnabled) return;
    switch (direction) {
      case VolumeDirection.up:
        increment();
      case VolumeDirection.down:
        decrement();
    }
  }

  Future<Result<void>> select(int id) async {
    final current = state;
    if (current is! TasbeehLoaded) {
      return const FailureResult<void>(UnknownFailure());
    }
    if (current.selectedId == id) return const Success<void>(null);
    emit(current.copyWith(selectedId: () => id));
    return _persistUserChange(
      rollback: (latest) => _restoreSelection(latest, current.selectedId),
    );
  }

  /// Shared selection rollback: point back at [previousId] when that item
  /// still exists in the latest state.
  void _restoreSelection(TasbeehLoaded latest, int? previousId) {
    final exists =
        previousId == null || latest.items.any((item) => item.id == previousId);
    if (exists) emit(latest.copyWith(selectedId: () => previousId));
  }

  void selectItem(int? id) {
    final current = state;
    if (isClosed || current is! TasbeehLoaded) return;
    emit(current.copyWith(selectedId: () => id));
  }

  void increment() => _incrementAt(null);

  /// Counts the item with [id] and selects it, so every list card owns its
  /// own counter.
  void incrementAt(int id) => _incrementAt(id);

  void _incrementAt(int? id) {
    final current = state;
    if (current is! TasbeehLoaded) return;
    final now = _now();
    final rolled = _rollDay(current.items, current.progress, now);
    final item = _itemById(rolled.items, id ?? current.selectedId);
    if (item == null) {
      _emitRolledOver(current, rolled);
      return;
    }
    final counted = item.counted();
    if (counted == item) {
      _emitRolledOver(current, rolled);
      return;
    }
    final cooldown = _countCooldown;
    if (cooldown != null) {
      if (!cooldown.canCount(
        item.text,
        adaptive: current.settings.countCooldownEnabled,
        now: now,
      )) {
        return;
      }
      cooldown.markCounted(now);
    }
    _haptic(AdhkarHapticKind.count);
    if (counted.isAtTarget) _haptic(AdhkarHapticKind.completion);
    _replace(
      counted,
      persistedBefore: item,
      baseItems: rolled.items,
      progress: rolled.progress.counted(now),
      goalReachedItemId: counted.isAtTarget ? counted.id : null,
      selectedId: id,
    );
  }

  void decrement() => _decrementAt(null);

  void decrementAt(int id) => _decrementAt(id);

  void _decrementAt(int? id) {
    final current = state;
    if (current is! TasbeehLoaded) return;
    final now = _now();
    final rolled = _rollDay(current.items, current.progress, now);
    final item = _itemById(rolled.items, id ?? current.selectedId);
    if (item == null) {
      _emitRolledOver(current, rolled);
      return;
    }
    final decremented = item.decremented();
    if (decremented == item) {
      _emitRolledOver(current, rolled);
      return;
    }
    _haptic(AdhkarHapticKind.count);
    _replace(
      decremented,
      persistedBefore: item,
      baseItems: rolled.items,
      progress: rolled.progress.decremented(now),
      selectedId: id,
    );
  }

  void reset() => _resetAt(null);

  void resetAt(int id) => _resetAt(id);

  void _resetAt(int? id) {
    final current = state;
    if (current is! TasbeehLoaded) return;
    final item = _itemById(current.items, id ?? current.selectedId);
    if (item == null) return;
    final cleared = item.reset();
    if (cleared == item) return;
    // Spec Part 2: a manual reset clears only the item counter; today's count
    // and the stats stay as they are.
    _replace(cleared, persistedBefore: item, selectedId: id);
  }

  /// Starts a fresh round for one item from its congratulation dialog: only
  /// that item counter goes back to zero. Returns the write result so the view
  /// can keep the dialog open and report a failure.
  Future<Result<void>> startItemRound(int id) async {
    final current = state;
    if (current is! TasbeehLoaded) {
      return const FailureResult<void>(UnknownFailure());
    }
    final previous = current.items.itemById(id);
    if (previous == null || previous.count == 0) {
      return const Success<void>(null);
    }
    emit(
      current.copyWith(
        items: [
          for (final item in current.items)
            if (item.id == id) item.reset() else item,
        ],
      ),
    );
    return _persistUserChange(
      rollback: (latest) => emit(
        latest.copyWith(
          items: [
            for (final item in latest.items)
              if (item.id == id) item.copyWith(count: previous.count) else item,
          ],
        ),
      ),
    );
  }

  /// Adds a preset with the default target (100).
  Future<Result<void>> addPreset(String text) =>
      addItem(text, targetCount: AdhkarLimits.tasbeehPresetDefaultTarget);

  Future<Result<void>> addItem(String text, {int? targetCount}) async {
    final current = state;
    if (current is! TasbeehLoaded) {
      return const FailureResult<void>(UnknownFailure());
    }
    // A preset (or a racing duplicate) selects the existing item instead
    // of appending a second copy of the same zikr.
    for (final item in current.items) {
      if (TasbeehValidators.isDuplicate(text, [item.text])) {
        if (current.selectedId == item.id) {
          return const Success<void>(null);
        }
        emit(current.copyWith(selectedId: () => item.id));
        return _persistUserChange(
          rollback: (latest) => _restoreSelection(latest, current.selectedId),
        );
      }
    }
    final nextId = nextPositiveId([for (final item in current.items) item.id]);
    final item = TasbeehItem(id: nextId, text: text, targetCount: targetCount);
    emit(
      current.copyWith(
        items: [...current.items, item],
        selectedId: () => item.id,
      ),
    );
    return _persistUserChange(
      rollback: (latest) {
        final items = [
          for (final each in latest.items)
            if (each.id != item.id) each,
        ];
        final selectedId = latest.selectedId == item.id
            ? _selectionAfterRemoval(items, current.selectedId)
            : latest.selectedId;
        emit(latest.copyWith(items: items, selectedId: () => selectedId));
      },
    );
  }

  int? _selectionAfterRemoval(List<TasbeehItem> items, int? previousId) {
    if (previousId != null && items.any((item) => item.id == previousId)) {
      return previousId;
    }
    return items.isEmpty ? null : items.first.id;
  }

  Future<Result<void>> editItem(
    int id, {
    String? text,
    int? Function()? targetCount,
  }) async {
    final current = state;
    if (current is! TasbeehLoaded) {
      return const FailureResult<void>(UnknownFailure());
    }
    final previousItem = current.items.itemById(id);
    emit(
      current.copyWith(
        items: [
          for (final item in current.items)
            if (item.id == id)
              item.copyWith(text: text, targetCount: targetCount)
            else
              item,
        ],
      ),
    );
    final before = previousItem;
    return _persistUserChange(
      rollback: (latest) {
        if (before == null) return;
        emit(
          latest.copyWith(
            items: [
              for (final item in latest.items)
                // Restore text/target only; a count changed in the
                // meantime (its own write) survives the rollback.
                if (item.id == id)
                  item.copyWith(
                    text: before.text,
                    targetCount: () => before.targetCount,
                  )
                else
                  item,
            ],
          ),
        );
      },
    );
  }

  Future<Result<void>> deleteItem(int id) async {
    final current = state;
    if (current is! TasbeehLoaded) {
      return const FailureResult<void>(UnknownFailure());
    }
    final deletedIndex = current.items.indexWhere((item) => item.id == id);
    final TasbeehItem? deleted = deletedIndex == -1
        ? null
        : current.items[deletedIndex];
    final items = [
      for (final item in current.items)
        if (item.id != id) item,
    ];
    final selectedId = current.selectedId == id
        ? (items.isEmpty ? null : items.first.id)
        : current.selectedId;
    emit(current.copyWith(items: items, selectedId: () => selectedId));
    final removed = deleted;
    final removedIndex = deletedIndex;
    final wasSelected = current.selectedId == id;
    return _persistUserChange(
      rollback: (latest) {
        if (removed == null || latest.items.any((item) => item.id == id)) {
          return;
        }
        final restoredItems = [...latest.items]
          ..insert(removedIndex.clamp(0, latest.items.length), removed);
        emit(
          latest.copyWith(
            items: restoredItems,
            selectedId: () => wasSelected ? id : latest.selectedId,
          ),
        );
      },
    );
  }

  void _replace(
    TasbeehItem item, {
    required TasbeehItem persistedBefore,
    List<TasbeehItem>? baseItems,
    TasbeehProgress? progress,
    int? goalReachedItemId,
    int? selectedId,
  }) {
    final current = state;
    if (current is! TasbeehLoaded) return;
    final items = baseItems ?? current.items;
    emit(
      current.copyWith(
        items: [
          for (final each in items)
            if (each.id == item.id) item else each,
        ],
        selectedId: selectedId == null ? null : () => selectedId,
        progress: progress,
        itemGoalReachedSignal: goalReachedItemId == null
            ? null
            : current.itemGoalReachedSignal + 1,
        goalReachedItemId: goalReachedItemId == null
            ? null
            : () => goalReachedItemId,
      ),
    );
    _schedulePersist(
      counterRevert: (item: persistedBefore, progress: current.progress),
    );
  }

  void _haptic(AdhkarHapticKind kind) =>
      unawaited(playAdhkarHaptics(_settings, kind, feedback: _hapticFeedback));

  /// Persists the current state through the coalescing pump and reports the
  /// drain's result. On failure [rollback] undoes only this change against
  /// the latest state (concurrent counter changes survive), and a corrective
  /// write persists the rolled-back state so memory matches storage even
  /// when an earlier write in the same drain already succeeded.
  Future<Result<void>> _persistUserChange({
    required void Function(TasbeehLoaded latest) rollback,
  }) async {
    _schedulePersist();
    await _ensurePump();
    final result = _lastWriteResult;
    if (isClosed || result is Success<void>) return result;
    final latest = state;
    if (latest is TasbeehLoaded) {
      rollback(latest);
      _schedulePersist();
      await _ensurePump();
    }
    return result;
  }

  void _schedulePersist({_CounterRevert? counterRevert}) {
    if (counterRevert != null) _pendingRevert ??= counterRevert;
    _needsWrite = true;
    unawaited(_ensurePump());
  }

  Future<void> _ensurePump() => _pumpFuture ??= _runPump();

  /// Serializes writes, coalescing bursts: while one write is in flight,
  /// further changes only set [_needsWrite], and the loop writes the latest
  /// state once more instead of once per tap.
  Future<void> _runPump() async {
    try {
      while (_needsWrite) {
        _needsWrite = false;
        final revert = _pendingRevert;
        _pendingRevert = null;
        final current = state;
        if (current is! TasbeehLoaded) {
          _lastWriteResult = const Success<void>(null);
          continue;
        }
        final result = await _repository.write(
          SavedTasbeeh(
            items: current.items,
            selectedId: current.selectedId,
            progress: current.progress,
          ),
        );
        _lastWriteResult = result;
        if (result is FailureResult<void> && revert != null && !isClosed) {
          _revertCounter(revert);
        }
      }
    } finally {
      _pumpFuture = null;
    }
  }

  /// Part 5: a failed counter change reverts silently, only the count and the
  /// daily snapshot, so taps or edits made in the meantime survive.
  void _revertCounter(_CounterRevert revert) {
    final latest = state;
    if (latest is! TasbeehLoaded) return;
    TasbeehItem? restored;
    final items = <TasbeehItem>[];
    for (final item in latest.items) {
      if (item.id == revert.item.id) {
        final copy = item.copyWith(count: revert.item.count);
        items.add(copy);
        restored = copy;
      } else {
        items.add(item);
      }
    }
    final progress = latest.progress.copyWith(
      todayCount: revert.progress.todayCount,
      bestDayCount: revert.progress.bestDayCount,
      streakDays: revert.progress.streakDays,
      lastCountedDate: () => revert.progress.lastCountedDate,
      lastPositiveDate: () => revert.progress.lastPositiveDate,
    );
    emit(latest.copyWith(items: items, progress: progress));
    // A follow-up write carrying later taps must revert to the count this
    // failure restored, not to the snapshot taken before those taps.
    final restoredItem = restored;
    if (restoredItem != null) {
      _pendingRevert = (item: restoredItem, progress: progress);
    }
  }

  @override
  Future<void> close() async {
    await _volumeSubscription?.cancel();
    // Settle the write pump first, so returning to the home (which re-reads
    // storage) never races a still-pending persistence.
    final pump = _pumpFuture;
    if (pump != null) await pump;
    await _volumeButtons?.setEnabled(false);
    return super.close();
  }
}

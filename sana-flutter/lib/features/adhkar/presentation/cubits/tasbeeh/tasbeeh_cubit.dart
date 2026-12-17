import 'dart:async';

import 'package:flutter/services.dart' show MissingPluginException;
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';
import 'package:sana/features/adhkar/domain/entities/saved_tasbeeh.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_settings_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/tasbeeh_repository.dart';
import 'package:sana/features/adhkar/domain/services/volume_buttons_service.dart';
import 'package:sana/features/adhkar/domain/services/volume_direction.dart';
import 'package:sana/features/adhkar/domain/validators/tasbeeh_validators.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_state.dart';
import 'package:sana/features/adhkar/presentation/utils/adhkar_haptics.dart';

/// Tasbeeh logic (spec Part 2): the saved items, the selected one, its
/// persisted counter (tap cycle, free cap, decrement/reset), item
/// management, and volume-button counting (spec Part 5).
///
/// Counter taps persist through a coalescing write pump: bursts produce at
/// most one in-flight write plus one follow-up, and a failed counter write
/// reverts only the count on the latest item. User-initiated mutations
/// (select/add/edit/delete) await the pump and roll back on failure,
/// returning the [Result] for the caller to report.
class TasbeehCubit extends Cubit<TasbeehState> {
  TasbeehCubit({
    required this._repository,
    required this._settingsRepository,
    this._hapticFeedback,
    VolumeButtonsService? volumeButtons,
  }) : _volumeButtons = volumeButtons,
       super(const TasbeehLoading()) {
    _volumeSubscription = volumeButtons?.events.listen(_onVolumeDirection);
  }

  final TasbeehRepository _repository;
  final AdhkarSettingsRepository _settingsRepository;
  final AdhkarHapticFeedback? _hapticFeedback;
  final VolumeButtonsService? _volumeButtons;
  StreamSubscription<VolumeDirection>? _volumeSubscription;

  ReadingSettings _settings = const ReadingSettings.defaults();

  /// Whether the coalesced write pump still has work to settle.
  bool _needsWrite = false;
  Future<void>? _pumpFuture;
  Result<void> _lastWriteResult = const Success<void>(null);

  /// Earliest not-yet-persisted counter change; its count is the revert
  /// target if the write carrying it fails.
  TasbeehItem? _pendingRevert;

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
    emit(
      TasbeehLoaded(
        items: saved.items,
        selectedId: selectedId,
        settings: settings,
      ),
    );
    await _syncVolumeInterception();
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
    try {
      await _volumeButtons?.setEnabled(enabled);
    } on MissingPluginException {
      // Platform without the native bridge (non-Android).
    }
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

  void increment() {
    final item = _selectedItem;
    if (item == null) return;
    final counted = item.counted();
    if (counted == item) return;
    _haptic(AdhkarHapticKind.count);
    if (counted.isAtTarget) _haptic(AdhkarHapticKind.completion);
    _replace(counted, persistedBefore: item);
  }

  void decrement() {
    final item = _selectedItem;
    if (item == null) return;
    final decremented = item.decremented();
    if (decremented == item) return;
    _haptic(AdhkarHapticKind.count);
    _replace(decremented, persistedBefore: item);
  }

  void reset() {
    final item = _selectedItem;
    if (item == null) return;
    final cleared = item.reset();
    if (cleared == item) return;
    _replace(cleared, persistedBefore: item);
  }

  Future<Result<void>> addPreset(String text) =>
      addItem(text, targetCount: AdhkarLimits.tasbeehPresetTarget);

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
    var nextId = 1;
    for (final item in current.items) {
      if (item.id >= nextId) nextId = item.id + 1;
    }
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
    TasbeehItem? previousItem;
    for (final item in current.items) {
      if (item.id == id) previousItem = item;
    }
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
    TasbeehItem? deleted;
    var deletedIndex = -1;
    for (var i = 0; i < current.items.length; i++) {
      if (current.items[i].id == id) {
        deleted = current.items[i];
        deletedIndex = i;
      }
    }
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

  TasbeehItem? get _selectedItem {
    final current = state;
    return current is TasbeehLoaded ? current.selected : null;
  }

  void _replace(TasbeehItem item, {required TasbeehItem persistedBefore}) {
    final current = state;
    if (current is! TasbeehLoaded) return;
    emit(
      current.copyWith(
        items: [
          for (final each in current.items)
            if (each.id == item.id) item else each,
        ],
      ),
    );
    _schedulePersist(counterRevert: persistedBefore);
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

  void _schedulePersist({TasbeehItem? counterRevert}) {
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
          SavedTasbeeh(items: current.items, selectedId: current.selectedId),
        );
        _lastWriteResult = result;
        if (result is FailureResult<void> && revert != null && !isClosed) {
          _revertCount(revert);
        }
      }
    } finally {
      _pumpFuture = null;
    }
  }

  /// Part 5: a failed counter change reverts silently, only the count and
  /// only on the latest item, so taps or edits made in the meantime survive.
  void _revertCount(TasbeehItem revertTo) {
    final latest = state;
    if (latest is! TasbeehLoaded) return;
    TasbeehItem? restored;
    final items = <TasbeehItem>[];
    for (final item in latest.items) {
      if (item.id == revertTo.id) {
        final copy = item.copyWith(count: revertTo.count);
        items.add(copy);
        restored = copy;
      } else {
        items.add(item);
      }
    }
    emit(latest.copyWith(items: items));
    // A follow-up write carrying later taps must revert to the count this
    // failure restored, not to the snapshot taken before those taps.
    final restoredItem = restored;
    if (restoredItem != null) _pendingRevert = restoredItem;
  }

  @override
  Future<void> close() async {
    await _volumeSubscription?.cancel();
    // Settle the write pump first, so returning to the home (which re-reads
    // storage) never races a still-pending persistence.
    final pump = _pumpFuture;
    if (pump != null) await pump;
    try {
      await _volumeButtons?.setEnabled(false);
    } on MissingPluginException {
      // Platform without the native bridge (non-Android).
    }
    return super.close();
  }
}

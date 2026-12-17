import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';
import 'package:sana/features/adhkar/domain/entities/saved_tasbeeh.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_settings_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/tasbeeh_repository.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_state.dart';
import 'package:sana/features/adhkar/presentation/utils/adhkar_haptics.dart';

/// Tasbeeh logic (spec Part 2): the saved items, the selected one, its
/// persisted counter (tap cycle, free cap, decrement/reset), and item
/// management. Writes are serialized so the latest state always wins.
class TasbeehCubit extends Cubit<TasbeehState> {
  TasbeehCubit({
    required this._repository,
    required this._settingsRepository,
    this._hapticFeedback,
  }) : super(const TasbeehLoading());

  final TasbeehRepository _repository;
  final AdhkarSettingsRepository _settingsRepository;
  final AdhkarHapticFeedback? _hapticFeedback;
  ReadingSettings _settings = const ReadingSettings.defaults();
  Future<void> _pendingWrite = Future<void>.value();

  Future<void> load() async {
    final (saved, settings) = await (
      _repository.read(),
      _settingsRepository.readSettings(),
    ).wait;
    if (isClosed) return;
    _settings = settings;
    emit(
      TasbeehLoaded(
        items: saved.items,
        selectedId:
            saved.selectedId ??
            (saved.items.isEmpty ? null : saved.items.first.id),
        settings: settings,
      ),
    );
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
    }
    return result;
  }

  void select(int id) {
    final current = state;
    if (current is! TasbeehLoaded || current.selectedId == id) return;
    emit(current.copyWith(selectedId: () => id));
    _schedulePersist();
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

  void addPreset(String text) =>
      addItem(text, targetCount: AdhkarLimits.tasbeehPresetTarget);

  void addItem(String text, {int? targetCount}) {
    final current = state;
    if (current is! TasbeehLoaded) return;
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
    _schedulePersist();
  }

  void editItem(int id, {String? text, int? Function()? targetCount}) {
    final current = state;
    if (current is! TasbeehLoaded) return;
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
    _schedulePersist();
  }

  void deleteItem(int id) {
    final current = state;
    if (current is! TasbeehLoaded) return;
    final items = [
      for (final item in current.items)
        if (item.id != id) item,
    ];
    final selectedId = current.selectedId == id
        ? (items.isEmpty ? null : items.first.id)
        : current.selectedId;
    emit(TasbeehLoaded(items: items, selectedId: selectedId));
    _schedulePersist();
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
    _schedulePersist(revertTo: persistedBefore);
  }

  void _haptic(AdhkarHapticKind kind) =>
      unawaited(playAdhkarHaptics(_settings, kind, feedback: _hapticFeedback));

  void _schedulePersist({TasbeehItem? revertTo}) {
    _pendingWrite = _pendingWrite.then((_) => _persist(revertTo: revertTo));
  }

  Future<void> _persist({TasbeehItem? revertTo}) async {
    final current = state;
    if (current is! TasbeehLoaded) return;
    final result = await _repository.write(
      SavedTasbeeh(items: current.items, selectedId: current.selectedId),
    );
    if (isClosed || result is! FailureResult<void> || revertTo == null) return;
    final latest = state;
    if (latest is! TasbeehLoaded) return;
    // Part 5: a failed counter change reverts silently, only the affected
    // item, against the latest state.
    emit(
      latest.copyWith(
        items: [
          for (final item in latest.items)
            if (item.id == revertTo.id) revertTo else item,
        ],
      ),
    );
  }
}

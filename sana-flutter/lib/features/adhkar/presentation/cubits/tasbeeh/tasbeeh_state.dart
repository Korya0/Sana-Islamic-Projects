import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_progress.dart';

sealed class TasbeehState {
  const TasbeehState();
}

final class TasbeehLoading extends TasbeehState {
  const TasbeehLoading();
}

final class TasbeehLoaded extends TasbeehState {
  const TasbeehLoaded({
    required this.items,
    this.selectedId,
    this.settings = const ReadingSettings.defaults(),
    this.progress = const TasbeehProgress(),
    this.itemGoalReachedSignal = 0,
    this.goalReachedItemId,
  });

  final List<TasbeehItem> items;
  final int? selectedId;
  final ReadingSettings settings;

  /// Shared daily stats across every tasbeeh item.
  final TasbeehProgress progress;

  /// Increments once when an item's own target is reached; the view shows the
  /// item congratulation once per value and never on a plain rebuild.
  final int itemGoalReachedSignal;

  /// The item whose target was reached with [itemGoalReachedSignal].
  final int? goalReachedItemId;

  bool get isEmpty => items.isEmpty;

  TasbeehItem? get selected {
    final id = selectedId;
    if (id == null) return null;
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  TasbeehLoaded copyWith({
    List<TasbeehItem>? items,
    int? Function()? selectedId,
    ReadingSettings? settings,
    TasbeehProgress? progress,
    int? itemGoalReachedSignal,
    int? Function()? goalReachedItemId,
  }) => TasbeehLoaded(
    items: items ?? this.items,
    selectedId: selectedId == null ? this.selectedId : selectedId(),
    settings: settings ?? this.settings,
    progress: progress ?? this.progress,
    itemGoalReachedSignal: itemGoalReachedSignal ?? this.itemGoalReachedSignal,
    goalReachedItemId: goalReachedItemId == null
        ? this.goalReachedItemId
        : goalReachedItemId(),
  );
}

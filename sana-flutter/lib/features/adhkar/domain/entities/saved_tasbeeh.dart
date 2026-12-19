import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_progress.dart';

/// Everything the tasbeeh feature persists in one place (spec Part 2):
/// the saved items, which one the home card and screen show, and the shared
/// daily stats.
class SavedTasbeeh {
  const SavedTasbeeh({
    this.items = const [],
    this.selectedId,
    this.progress = const TasbeehProgress(),
  });

  final List<TasbeehItem> items;

  /// Id of the shown item, or null when nothing is selected.
  final int? selectedId;

  /// Today, best day, and streak shared by all items.
  final TasbeehProgress progress;

  TasbeehItem? get selected {
    final id = selectedId;
    if (id == null) return null;
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  SavedTasbeeh copyWith({
    List<TasbeehItem>? items,
    int? Function()? selectedId,
    TasbeehProgress? progress,
  }) => SavedTasbeeh(
    items: items ?? this.items,
    selectedId: selectedId == null ? this.selectedId : selectedId(),
    progress: progress ?? this.progress,
  );

  @override
  String toString() =>
      'SavedTasbeeh(items: ${items.length}, selected: $selectedId, '
      'progress: $progress)';
}

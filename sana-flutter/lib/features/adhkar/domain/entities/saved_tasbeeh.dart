import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';

/// Everything the tasbeeh feature persists in one place (spec Part 2):
/// the saved items and which one the home card and screen show.
class SavedTasbeeh {
  const SavedTasbeeh({this.items = const [], this.selectedId});

  final List<TasbeehItem> items;

  /// Id of the shown item, or null when nothing is selected.
  final int? selectedId;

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
  }) => SavedTasbeeh(
    items: items ?? this.items,
    selectedId: selectedId == null ? this.selectedId : selectedId(),
  );

  @override
  String toString() =>
      'SavedTasbeeh(items: ${items.length}, selected: $selectedId)';
}

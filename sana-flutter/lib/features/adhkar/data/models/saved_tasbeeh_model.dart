import 'package:sana/features/adhkar/data/constants/tasbeeh_keys.dart';
import 'package:sana/features/adhkar/data/models/tasbeeh_item_model.dart';
import 'package:sana/features/adhkar/domain/entities/saved_tasbeeh.dart';

/// Manual JSON mapping for the whole persisted tasbeeh payload: the saved
/// items and the selected one. Tolerant like [TasbeehItemModel].
class SavedTasbeehModel extends SavedTasbeeh {
  const SavedTasbeehModel({super.items, super.selectedId});

  factory SavedTasbeehModel.fromEntity(SavedTasbeeh saved) =>
      SavedTasbeehModel(items: saved.items, selectedId: saved.selectedId);

  factory SavedTasbeehModel.fromJson(Map<String, dynamic> json) {
    final items = json[TasbeehKeys.itemsField];
    final selected = json[TasbeehKeys.selectedIdField];
    return SavedTasbeehModel(
      // Entries without a positive id or any text are unusable (they would
      // collapse onto duplicate id 0), so they are skipped on read.
      items: items is List
          ? [
                  for (final entry in items)
                    if (entry is Map)
                      TasbeehItemModel.fromJson(entry.cast<String, dynamic>()),
                ]
                .where((item) => item.id > 0 && item.text.trim().isNotEmpty)
                .toList()
          : const [],
      selectedId: selected is num ? selected.toInt() : null,
    );
  }

  Map<String, dynamic> toJson() => {
    TasbeehKeys.itemsField: [
      for (final item in items) TasbeehItemModel.fromEntity(item).toJson(),
    ],
    TasbeehKeys.selectedIdField: selectedId,
  };
}

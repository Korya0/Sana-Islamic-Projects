import 'package:sana/features/adhkar/data/constants/azkar_content_keys.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_shelf.dart';

/// One collection category inside a shelf, with its ordered item ids.
class AzkarShelfCategoryModel {
  const AzkarShelfCategoryModel({
    required this.id,
    required this.title,
    required this.itemIds,
  });

  final String id;
  final String title;
  final List<String> itemIds;

  factory AzkarShelfCategoryModel.fromJson(Map<String, dynamic> json) {
    final rawIds = json[AzkarCollectionKeys.itemIdsField];
    return AzkarShelfCategoryModel(
      id: json[AzkarCollectionKeys.idField] as String,
      title: json[AzkarCollectionKeys.titleField] as String,
      itemIds: rawIds is List ? rawIds.whereType<String>().toList() : const [],
    );
  }

  AzkarCategory toCategory() => AzkarCategory(
    key: id,
    title: title,
    cardTitle: title,
    kind: AzkarCategoryKind.collection,
  );
}

/// Manual JSON mapping for one shelf of
/// `assets/json/azkar/collections.json`.
class AzkarShelfModel extends AzkarShelf {
  const AzkarShelfModel({
    required super.id,
    required super.title,
    required super.categories,
    required this.entries,
  });

  final List<AzkarShelfCategoryModel> entries;

  factory AzkarShelfModel.fromJson(Map<String, dynamic> json) {
    final rawCategories = json[AzkarCollectionKeys.categoriesField];
    final entries = <AzkarShelfCategoryModel>[
      if (rawCategories is List)
        for (final entry in rawCategories)
          if (entry is Map)
            AzkarShelfCategoryModel.fromJson(entry.cast<String, dynamic>()),
    ];
    return AzkarShelfModel(
      id: json[AzkarCollectionKeys.idField] as String,
      title: json[AzkarCollectionKeys.titleField] as String,
      categories: [for (final entry in entries) entry.toCategory()],
      entries: entries,
    );
  }
}

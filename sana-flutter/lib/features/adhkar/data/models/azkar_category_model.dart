import 'package:sana/features/adhkar/data/constants/azkar_category_keys.dart';
import 'package:sana/features/adhkar/data/models/azkar_group_model.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';

/// Manual JSON mapping for one entry of `assets/json/azkar/categories.json`
/// plus its ordered item ids (used by the repository to resolve items).
class AzkarCategoryModel extends AzkarCategory {
  const AzkarCategoryModel({
    required super.key,
    required super.title,
    required super.cardTitle,
    super.kind,
    super.groupId,
    this.itemIds = const [],
  });

  final List<String> itemIds;

  factory AzkarCategoryModel.fromJson(Map<String, dynamic> json) {
    final title = json[AzkarCategoryKeys.titleField] as String;
    final rawIds = json[AzkarCategoryKeys.itemIdsField];
    return AzkarCategoryModel(
      key: json[AzkarCategoryKeys.idField] as String,
      title: title,
      cardTitle: title,
      groupId: json[AzkarCategoryKeys.groupField] as String?,
      itemIds: rawIds is List ? rawIds.whereType<String>().toList() : const [],
    );
  }
}

/// The whole `categories.json` asset: the 11 groups and the 133 built-in
/// categories of حصن المسلم.
class BundledCategoriesModel {
  const BundledCategoriesModel({
    required this.groups,
    required this.categories,
  });

  final List<AzkarGroupModel> groups;
  final List<AzkarCategoryModel> categories;

  factory BundledCategoriesModel.fromJson(Map<String, dynamic> json) {
    final rawGroups = json[AzkarCategoryKeys.groupsField];
    final rawCategories = json[AzkarCategoryKeys.categoriesField];
    return BundledCategoriesModel(
      groups: [
        if (rawGroups is List)
          for (final entry in rawGroups)
            if (entry is Map)
              AzkarGroupModel.fromJson(entry.cast<String, dynamic>()),
      ],
      categories: [
        if (rawCategories is List)
          for (final entry in rawCategories)
            if (entry is Map)
              AzkarCategoryModel.fromJson(entry.cast<String, dynamic>()),
      ],
    );
  }
}

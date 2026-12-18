import 'package:sana/features/adhkar/data/constants/azkar_category_keys.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';

/// Manual JSON mapping for `assets/json/azkar/categories.json`
/// (no codegen in this project — see project.md).
class AzkarCategoryModel extends AzkarCategory {
  const AzkarCategoryModel({
    required super.key,
    required super.title,
    required super.cardTitle,
  });

  factory AzkarCategoryModel.fromJson(Map<String, dynamic> json) {
    return AzkarCategoryModel(
      key: json[AzkarCategoryKeys.keyField] as String,
      title: json[AzkarCategoryKeys.titleField] as String,
      cardTitle: json[AzkarCategoryKeys.cardTitleField] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    AzkarCategoryKeys.keyField: key,
    AzkarCategoryKeys.titleField: title,
    AzkarCategoryKeys.cardTitleField: cardTitle,
  };
}

import 'package:sana/features/adhkar/data/constants/azkar_category_keys.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_group.dart';

/// Manual JSON mapping for one group of `assets/json/azkar/categories.json`.
class AzkarGroupModel extends AzkarGroup {
  const AzkarGroupModel({required super.id, required super.title});

  factory AzkarGroupModel.fromJson(Map<String, dynamic> json) =>
      AzkarGroupModel(
        id: json[AzkarCategoryKeys.idField] as String,
        title: json[AzkarCategoryKeys.titleField] as String,
      );
}

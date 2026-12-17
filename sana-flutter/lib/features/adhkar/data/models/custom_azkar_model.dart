import 'package:sana/features/adhkar/data/constants/custom_azkar_keys.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/entities/custom_azkar_data.dart';

/// Manual JSON mapping for the whole persisted custom azkar payload.
///
/// Decoding is tolerant by design: mistyped shapes fall back to empty
/// defaults, unusable categories and items are skipped, and out-of-range
/// targets are clamped, so a partly corrupted payload still yields usable
/// data. The bundled [AzkarItemModel] is intentionally not reused here: it
/// assumes well-formed bundled JSON (`count` field, throwing casts), while
/// custom items persist their target as `targetCount` and must not throw.
class CustomAzkarDataModel extends CustomAzkarData {
  const CustomAzkarDataModel({super.customCategories, super.builtInEdits});

  factory CustomAzkarDataModel.fromEntity(CustomAzkarData data) =>
      CustomAzkarDataModel(
        customCategories: data.customCategories,
        builtInEdits: data.builtInEdits,
      );

  factory CustomAzkarDataModel.fromJson(Map<String, dynamic> json) {
    return CustomAzkarDataModel(
      customCategories: _parseCustomCategories(
        json[CustomAzkarKeys.customCategoriesField],
      ),
      builtInEdits: _parseBuiltInEdits(json[CustomAzkarKeys.builtInEditsField]),
    );
  }

  Map<String, dynamic> toJson() => {
    CustomAzkarKeys.customCategoriesField: [
      for (final entry in customCategories)
        {
          CustomAzkarKeys.categoryKeyField: entry.category.key,
          CustomAzkarKeys.categoryTitleField: entry.category.title,
          CustomAzkarKeys.itemsField: [
            for (final item in entry.items) _itemToJson(item),
          ],
        },
    ],
    CustomAzkarKeys.builtInEditsField: {
      for (final entry in builtInEdits.entries)
        entry.key: {
          CustomAzkarKeys.targetOverridesField: {
            for (final override in entry.value.targetOverrides.entries)
              '${override.key}': override.value,
          },
          CustomAzkarKeys.addedItemsField: [
            for (final item in entry.value.addedItems) _itemToJson(item),
          ],
          if (entry.value.orderedIds != null)
            CustomAzkarKeys.orderedIdsField: entry.value.orderedIds,
        },
    },
  };

  static List<CustomCategory> _parseCustomCategories(Object? raw) {
    if (raw is! List) return const [];
    final categories = <CustomCategory>[];
    for (final entry in raw) {
      if (entry is! Map) continue;
      final category = _parseCustomCategory(entry.cast<String, dynamic>());
      if (category != null) categories.add(category);
    }
    return categories;
  }

  static CustomCategory? _parseCustomCategory(Map<String, dynamic> json) {
    final key = json[CustomAzkarKeys.categoryKeyField];
    final title = json[CustomAzkarKeys.categoryTitleField];
    if (key is! String || key.trim().isEmpty) return null;
    if (title is! String || title.trim().isEmpty) return null;
    return CustomCategory(
      // Custom cards show the category name itself (spec Part 3).
      category: AzkarCategory(key: key, title: title, cardTitle: title),
      items: _parseItems(json[CustomAzkarKeys.itemsField]),
    );
  }

  static Map<String, BuiltInEdit> _parseBuiltInEdits(Object? raw) {
    if (raw is! Map) return const {};
    return {
      for (final entry in raw.entries)
        if (entry.key is String &&
            (entry.key as String).isNotEmpty &&
            entry.value is Map)
          entry.key as String: _parseBuiltInEdit(
            (entry.value as Map).cast<String, dynamic>(),
          ),
    };
  }

  static BuiltInEdit _parseBuiltInEdit(Map<String, dynamic> json) {
    return BuiltInEdit(
      targetOverrides: _parseTargetOverrides(
        json[CustomAzkarKeys.targetOverridesField],
      ),
      addedItems: _parseItems(json[CustomAzkarKeys.addedItemsField]),
      orderedIds: _parseOrderedIds(json[CustomAzkarKeys.orderedIdsField]),
    );
  }

  static Map<int, int> _parseTargetOverrides(Object? raw) {
    if (raw is! Map) return const {};
    final overrides = <int, int>{};
    for (final entry in raw.entries) {
      final id = int.tryParse('${entry.key}');
      final value = entry.value;
      if (id == null || value is! num) continue;
      final target = value.toInt();
      if (target < 1) continue;
      overrides[id] = target > AdhkarLimits.countCap
          ? AdhkarLimits.countCap
          : target;
    }
    return overrides;
  }

  static List<int>? _parseOrderedIds(Object? raw) {
    if (raw is! List) return null;
    return [
      for (final entry in raw)
        if (entry is num) entry.toInt(),
    ];
  }

  // Entries without a positive id or any text are unusable, so they are
  // skipped on read (same rule as the saved tasbeeh items).
  static List<AzkarItem> _parseItems(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final entry in raw)
        if (entry is Map) _parseItem(entry.cast<String, dynamic>()),
    ].where((item) => item.id > 0 && item.text.trim().isNotEmpty).toList();
  }

  static AzkarItem _parseItem(Map<String, dynamic> json) {
    final id = json[CustomAzkarKeys.idField];
    final text = json[CustomAzkarKeys.textField];
    final description = json[CustomAzkarKeys.descriptionField];
    final target = json[CustomAzkarKeys.targetCountField];
    final parsedTarget = target is num ? target.toInt() : 1;
    return AzkarItem(
      id: id is num ? id.toInt() : 0,
      text: text is String ? text : '',
      description: description is String ? description : null,
      targetCount: parsedTarget < 1
          ? 1
          : (parsedTarget > AdhkarLimits.countCap
                ? AdhkarLimits.countCap
                : parsedTarget),
    );
  }

  static Map<String, dynamic> _itemToJson(AzkarItem item) => {
    CustomAzkarKeys.idField: item.id,
    CustomAzkarKeys.textField: item.text,
    if (item.description != null)
      CustomAzkarKeys.descriptionField: item.description,
    CustomAzkarKeys.targetCountField: item.targetCount,
  };
}

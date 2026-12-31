import 'package:sana/features/adhkar/data/constants/custom_azkar_keys.dart';
import 'package:sana/features/adhkar/data/models/json_parse_helpers.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/entities/custom_azkar_data.dart';

/// Manual JSON mapping for the whole persisted custom azkar payload.
///
/// Decoding is tolerant by design: mistyped shapes fall back to empty
/// defaults, unusable categories and items are skipped, and out-of-range
/// targets are clamped, so a partly corrupted payload still yields usable
/// data. Old payloads with integer item ids keep loading: the id is read as
/// its string form (`7` -> `'7'`). The bundled [AzkarItemModel] is
/// intentionally not reused here: it assumes well-formed bundled JSON
/// (`count` field, throwing casts), while custom items persist their target
/// as `targetCount` and must not throw.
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
              override.key: override.value,
          },
          CustomAzkarKeys.addedItemsField: [
            for (final item in entry.value.addedItems) _itemToJson(item),
          ],
          if (entry.value.orderedIds != null)
            CustomAzkarKeys.orderedIdsField: entry.value.orderedIds,
        },
    },
  };

  static List<CustomCategory> _parseCustomCategories(Object? raw) =>
      parseObjectList(raw, _parseCustomCategory);

  static CustomCategory? _parseCustomCategory(Map<String, dynamic> json) {
    final key = json[CustomAzkarKeys.categoryKeyField];
    final title = json[CustomAzkarKeys.categoryTitleField];
    if (key is! String || key.trim().isEmpty) return null;
    if (title is! String || title.trim().isEmpty) return null;
    return CustomCategory(
      // Custom cards show the category name itself (spec Part 3).
      category: AzkarCategory(
        key: key,
        title: title,
        cardTitle: title,
        kind: AzkarCategoryKind.custom,
      ),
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
      orderedIds: stringListOrNull(json[CustomAzkarKeys.orderedIdsField]),
    );
  }

  static Map<String, int> _parseTargetOverrides(Object? raw) {
    if (raw is! Map) return const {};
    final overrides = <String, int>{};
    for (final entry in raw.entries) {
      final id = idString('${entry.key}');
      final target = intOrNull(entry.value);
      if (id == null || target == null || target < 1) continue;
      overrides[id] = target.clamp(1, AdhkarLimits.countCap);
    }
    return overrides;
  }

  // Entries without an id or any text are unusable, so they are skipped on
  // read (same rule as the saved tasbeeh items).
  static List<AzkarItem> _parseItems(Object? raw) => parseObjectList(
    raw,
    _parseItem,
  ).where((item) => isUsableStringItem(item.id, item.text)).toList();

  static AzkarItem _parseItem(Map<String, dynamic> json) {
    return AzkarItem(
      id: idString(json[CustomAzkarKeys.idField]) ?? '',
      text: stringOrEmpty(json[CustomAzkarKeys.textField]),
      targetCount: intOrDefault(
        json[CustomAzkarKeys.targetCountField],
        1,
      ).clamp(1, AdhkarLimits.countCap),
    );
  }

  static Map<String, dynamic> _itemToJson(AzkarItem item) => {
    CustomAzkarKeys.idField: item.id,
    CustomAzkarKeys.textField: item.text,
    CustomAzkarKeys.targetCountField: item.targetCount,
  };
}

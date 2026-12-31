import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/utils/collection_equality.dart';

/// A user-created azkar category and its items (spec Part 3).
class CustomCategory {
  const CustomCategory({required this.category, required this.items});

  final AzkarCategory category;

  final List<AzkarItem> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustomCategory &&
          other.category == category &&
          listsEqual(other.items, items);

  @override
  int get hashCode => Object.hash(category, Object.hashAll(items));

  @override
  String toString() =>
      'CustomCategory(key: ${category.key}, items: ${items.length})';
}

/// User edits applied to a built-in category (spec Part 3): per-item target
/// overrides for original items, items the user added, and an optional
/// explicit order for the merged item list.
class BuiltInEdit {
  const BuiltInEdit({
    this.targetOverrides = const {},
    this.addedItems = const [],
    this.orderedIds,
  });

  /// Replacement targets keyed by bundled item id.
  final Map<String, int> targetOverrides;

  /// Items added by the user on top of the bundled items.
  final List<AzkarItem> addedItems;

  /// Item ids in display order, or null when no explicit order is set.
  final List<String>? orderedIds;

  bool get isModified =>
      targetOverrides.isNotEmpty || addedItems.isNotEmpty || orderedIds != null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BuiltInEdit &&
          _mapEquals(other.targetOverrides, targetOverrides) &&
          listsEqual(other.addedItems, addedItems) &&
          listsEqual(other.orderedIds, orderedIds);

  @override
  int get hashCode {
    final ids = orderedIds;
    return Object.hash(
      _mapHash(targetOverrides),
      Object.hashAll(addedItems),
      ids == null ? null : Object.hashAll(ids),
    );
  }

  @override
  String toString() =>
      'BuiltInEdit(overrides: ${targetOverrides.length}, '
      'added: ${addedItems.length}, ordered: ${orderedIds != null})';
}

/// Everything the custom azkar feature persists in one place (spec Part 3):
/// the user-created categories and edits to built-in categories.
class CustomAzkarData {
  const CustomAzkarData({
    this.customCategories = const [],
    this.builtInEdits = const {},
  });

  /// User-created categories in creation order.
  final List<CustomCategory> customCategories;

  /// Edits to built-in categories, keyed by category key.
  final Map<String, BuiltInEdit> builtInEdits;

  /// The edit stored for [categoryKey], or null when untouched.
  BuiltInEdit? builtInEditFor(String categoryKey) => builtInEdits[categoryKey];

  /// Whether [categoryKey] has a saved built-in edit that changes content.
  bool isBuiltInModified(String categoryKey) =>
      builtInEditFor(categoryKey)?.isModified ?? false;

  /// The user-created category with [categoryKey], or null when absent.
  CustomCategory? customCategoryFor(String categoryKey) {
    for (final entry in customCategories) {
      if (entry.category.key == categoryKey) return entry;
    }
    return null;
  }

  /// Whether a user-created category with [categoryKey] exists.
  bool hasCustomCategory(String categoryKey) =>
      customCategoryFor(categoryKey) != null;

  CustomAzkarData copyWith({
    List<CustomCategory>? customCategories,
    Map<String, BuiltInEdit>? builtInEdits,
  }) => CustomAzkarData(
    customCategories: customCategories ?? this.customCategories,
    builtInEdits: builtInEdits ?? this.builtInEdits,
  );

  /// This data without the user-created category [categoryKey].
  CustomAzkarData withoutCustomCategory(String categoryKey) => copyWith(
    customCategories: [
      for (final entry in customCategories)
        if (entry.category.key != categoryKey) entry,
    ],
  );

  /// This data without the built-in edit for [categoryKey].
  CustomAzkarData withoutBuiltInEdit(String categoryKey) =>
      copyWith(builtInEdits: {...builtInEdits}..remove(categoryKey));

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustomAzkarData &&
          listsEqual(other.customCategories, customCategories) &&
          _mapEquals(other.builtInEdits, builtInEdits);

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(customCategories), _mapHash(builtInEdits));

  @override
  String toString() =>
      'CustomAzkarData(custom: ${customCategories.length}, '
      'edits: ${builtInEdits.length})';
}

bool _mapEquals<K, V>(Map<K, V> a, Map<K, V> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (final entry in a.entries) {
    if (!b.containsKey(entry.key) || b[entry.key] != entry.value) {
      return false;
    }
  }
  return true;
}

/// Order-independent map hash so equal maps hash equally regardless of
/// insertion order.
int _mapHash<K, V>(Map<K, V> map) {
  var hash = 0;
  for (final entry in map.entries) {
    hash += Object.hash(entry.key, entry.value);
  }
  return hash;
}

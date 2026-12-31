/// Where an [AzkarCategory] comes from, so the home can group it.
enum AzkarCategoryKind {
  builtIn,
  collection,
  quran,
  custom,
}

/// One adhkar category (spec Part 1 and `spec-azkary.md`).
class AzkarCategory {
  const AzkarCategory({
    required this.key,
    required this.title,
    required this.cardTitle,
    this.kind = AzkarCategoryKind.builtIn,
    this.groupId,
  });

  /// Stable bundled id, e.g. `cat-001` or `quran-1`, or the custom key.
  final String key;

  /// Full category name, e.g. inside the reader and copied text.
  final String title;

  /// Short name shown on cards and shortcuts.
  final String cardTitle;

  /// Which library section the category belongs to.
  final AzkarCategoryKind kind;

  /// Group id inside حصن المسلم (`daily`, `sleep`, ...), null otherwise.
  final String? groupId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AzkarCategory &&
          other.key == key &&
          other.title == title &&
          other.cardTitle == cardTitle &&
          other.kind == kind &&
          other.groupId == groupId;

  @override
  int get hashCode => Object.hash(key, title, cardTitle, kind, groupId);

  @override
  String toString() => 'AzkarCategory(key: $key, title: $title)';
}

/// Lookup by stable key.
extension AzkarCategoriesByKey on List<AzkarCategory> {
  /// The full title of the category with [key], or null when absent.
  String? titleForKey(String key) {
    for (final category in this) {
      if (category.key == key) return category.title;
    }
    return null;
  }
}

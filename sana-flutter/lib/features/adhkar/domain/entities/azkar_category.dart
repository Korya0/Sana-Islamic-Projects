/// One adhkar category as shown in the home grid (spec Part 1).
class AzkarCategory {
  const AzkarCategory({
    required this.key,
    required this.title,
    required this.cardTitle,
  });

  /// Stable bundled slug, e.g. `morning_evening`; also the JSON file name.
  final String key;

  /// Full category name, e.g. inside the reader and copied text.
  final String title;

  /// Short name shown on the home card.
  final String cardTitle;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AzkarCategory &&
          other.key == key &&
          other.title == title &&
          other.cardTitle == cardTitle;

  @override
  int get hashCode => Object.hash(key, title, cardTitle);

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

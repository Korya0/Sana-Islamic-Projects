/// Pinned home categories (spec Part 1 line 27), persisted locally.
///
/// The grid's stable order is never stored here: pinning is membership
/// only, so unpinning always returns a category to its own place.
class FavoriteCategoriesData {
  const FavoriteCategoriesData({this.keys = const []});

  /// Keys of the pinned categories, in the order they were pinned.
  final List<String> keys;

  bool contains(String key) => keys.contains(key);

  /// Adds [key] at the end, or removes it when it is already pinned.
  FavoriteCategoriesData toggled(String key) => contains(key)
      ? FavoriteCategoriesData(
          keys: [
            for (final each in keys)
              if (each != key) each,
          ],
        )
      : FavoriteCategoriesData(keys: [...keys, key]);

  /// Drops keys that no longer exist (deleted custom categories).
  FavoriteCategoriesData retaining(Set<String> available) =>
      FavoriteCategoriesData(
        keys: [
          for (final each in keys)
            if (available.contains(each)) each,
        ],
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FavoriteCategoriesData && _sameKeys(other.keys, keys);

  static bool _sameKeys(List<String> first, List<String> second) {
    if (first.length != second.length) return false;
    for (var index = 0; index < first.length; index++) {
      if (first[index] != second[index]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(keys);

  @override
  String toString() => 'FavoriteCategoriesData(keys: $keys)';
}

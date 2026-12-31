import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/utils/collection_equality.dart';

/// One collection shelf (ruqyah, duas, family) from the bundled content.
class AzkarShelf {
  const AzkarShelf({
    required this.id,
    required this.title,
    required this.categories,
  });

  /// Stable shelf id, e.g. `ruqyah`.
  final String id;

  /// Shelf name shown on the home card.
  final String title;

  /// Collection categories inside the shelf, in bundled order.
  final List<AzkarCategory> categories;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AzkarShelf &&
          other.id == id &&
          other.title == title &&
          listsEqual(other.categories, categories);

  @override
  int get hashCode => Object.hash(id, title, Object.hashAll(categories));

  @override
  String toString() => 'AzkarShelf(id: $id, categories: ${categories.length})';
}

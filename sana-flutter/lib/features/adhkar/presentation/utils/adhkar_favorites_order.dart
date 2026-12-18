import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';

/// Pinned categories first, each group keeping the grid's stable order
/// (spec Part 1 line 27): pinning moves a card to the front region and
/// unpinning returns it to its place.
List<AzkarCategory> orderCategoriesByFavorites(
  List<AzkarCategory> categories,
  Set<String> favoriteKeys,
) {
  final pinned = <AzkarCategory>[];
  final rest = <AzkarCategory>[];
  for (final category in categories) {
    (favoriteKeys.contains(category.key) ? pinned : rest).add(category);
  }
  return [...pinned, ...rest];
}

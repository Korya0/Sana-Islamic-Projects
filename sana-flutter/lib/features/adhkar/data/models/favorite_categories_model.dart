import 'package:sana/features/adhkar/data/constants/favorites_keys.dart';
import 'package:sana/features/adhkar/domain/entities/favorite_categories_data.dart';

/// JSON mapping for the pinned home categories payload.
///
/// Decoding is tolerant like the other adhkar stores: a mistyped shape
/// falls back to empty favorites, and unusable or duplicate keys are
/// skipped so a partly corrupted payload still yields a usable list.
class FavoriteCategoriesModel extends FavoriteCategoriesData {
  const FavoriteCategoriesModel({super.keys});

  factory FavoriteCategoriesModel.fromEntity(FavoriteCategoriesData data) =>
      FavoriteCategoriesModel(keys: data.keys);

  factory FavoriteCategoriesModel.fromJson(Map<String, dynamic> json) {
    final raw = json[FavoritesKeys.keysField];
    if (raw is! List) return const FavoriteCategoriesModel();
    final keys = <String>[];
    for (final entry in raw) {
      if (entry is! String) continue;
      final key = entry.trim();
      if (key.isEmpty || keys.contains(key)) continue;
      keys.add(key);
    }
    return FavoriteCategoriesModel(keys: keys);
  }

  Map<String, dynamic> toJson() => {FavoritesKeys.keysField: keys};
}

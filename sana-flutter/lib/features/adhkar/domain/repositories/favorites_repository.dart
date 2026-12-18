import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/entities/favorite_categories_data.dart';

/// Pinned home categories (spec Part 1 line 27), persisted locally.
///
/// The read never fails from the caller's point of view (empty defaults on
/// unreadable data, payload preserved); writes return a [Result].
abstract interface class FavoritesRepository {
  Future<FavoriteCategoriesData> read();

  Future<Result<void>> write(FavoriteCategoriesData data);
}

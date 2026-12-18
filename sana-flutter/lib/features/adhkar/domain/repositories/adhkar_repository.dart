import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';

/// Bundled adhkar content (spec Parts 1, 6, 7). Implementations read the
/// bundled JSON assets only — no network, no backend.
abstract interface class AdhkarRepository {
  Future<Result<List<AzkarCategory>>> getCategories();

  /// Items of one category, in bundled order. [categoryKey] is a bundled
  /// slug such as `morning_evening`.
  Future<Result<List<AzkarItem>>> getItems(String categoryKey);
}

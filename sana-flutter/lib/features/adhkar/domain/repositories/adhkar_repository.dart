import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_group.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_shelf.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_surah.dart';

/// Bundled adhkar content (spec Parts 1 and 7, `spec-azkary.md`).
/// Implementations read the bundled JSON assets only — no network, no
/// backend.
abstract interface class AdhkarRepository {
  /// Every reader category: custom categories, حصن المسلم categories,
  /// collection categories, and Quranic-duas surah categories.
  Future<Result<List<AzkarCategory>>> getCategories();

  /// Items of one category, in bundled order. [categoryKey] is a bundled
  /// id such as `cat-001`, `ruqyah-cat-1`, or `quran-1`, or a custom key.
  Future<Result<List<AzkarItem>>> getItems(String categoryKey);

  /// The 11 حصن المسلم groups in bundled order.
  Future<Result<List<AzkarGroup>>> getGroups();

  /// The 3 collection shelves with their categories in bundled order.
  Future<Result<List<AzkarShelf>>> getShelves();

  /// The 29 Quranic-duas surahs in bundled order.
  Future<Result<List<AzkarSurah>>> getQuranSurahs();
}

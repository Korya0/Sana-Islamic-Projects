import 'package:sana/core/error/failure.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_group.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_shelf.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_surah.dart';

sealed class CategoriesState {
  const CategoriesState();
}

final class CategoriesInitial extends CategoriesState {
  const CategoriesInitial();
}

final class CategoriesLoading extends CategoriesState {
  const CategoriesLoading();
}

final class CategoriesLoaded extends CategoriesState {
  const CategoriesLoaded(
    this.categories, {
    this.favoriteKeys = const [],
    this.groups = const [],
    this.shelves = const [],
    this.surahs = const [],
    this.groupsFailure,
    this.shelvesFailure,
    this.surahsFailure,
  });

  /// All reader categories (custom, hisn, collection, quran) in display order.
  final List<AzkarCategory> categories;

  /// Keys pinned to the favorites section, in pin order.
  final List<String> favoriteKeys;

  /// Hisn groups in bundled order (for the حصن المسلم sheet).
  final List<AzkarGroup> groups;

  /// Collection shelves (ruqyah/duas/family).
  final List<AzkarShelf> shelves;

  /// Quran-dua surahs in bundled order.
  final List<AzkarSurah> surahs;

  final Failure? groupsFailure;
  final Failure? shelvesFailure;
  final Failure? surahsFailure;

  bool isFavorite(String key) => favoriteKeys.contains(key);

  AzkarShelf? shelfById(String id) {
    for (final shelf in shelves) {
      if (shelf.id == id) return shelf;
    }
    return null;
  }
}

final class CategoriesFailed extends CategoriesState {
  const CategoriesFailed(this.failure);

  final Failure failure;
}

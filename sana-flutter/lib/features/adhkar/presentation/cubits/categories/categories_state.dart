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
    this.groupsLoaded = false,
    this.shelvesLoaded = false,
    this.surahsLoaded = false,
    this.groupsFailure,
    this.shelvesFailure,
    this.surahsFailure,
  });

  /// All reader categories (custom, hisn, collection, quran) in display order.
  final List<AzkarCategory> categories;

  /// Keys pinned to the favorites section, in pin order.
  final List<String> favoriteKeys;

  /// Hisn groups in bundled order (loaded lazily for the حصن المسلم sheet).
  final List<AzkarGroup> groups;

  /// Collection shelves (ruqyah/duas/family), loaded lazily.
  final List<AzkarShelf> shelves;

  /// Quran-dua surahs in bundled order, loaded lazily.
  final List<AzkarSurah> surahs;

  final bool groupsLoaded;
  final bool shelvesLoaded;
  final bool surahsLoaded;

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

  CategoriesLoaded copyWith({
    List<AzkarCategory>? categories,
    List<String>? favoriteKeys,
    List<AzkarGroup>? groups,
    List<AzkarShelf>? shelves,
    List<AzkarSurah>? surahs,
    bool? groupsLoaded,
    bool? shelvesLoaded,
    bool? surahsLoaded,
    Failure? Function()? groupsFailure,
    Failure? Function()? shelvesFailure,
    Failure? Function()? surahsFailure,
  }) => CategoriesLoaded(
    categories ?? this.categories,
    favoriteKeys: favoriteKeys ?? this.favoriteKeys,
    groups: groups ?? this.groups,
    shelves: shelves ?? this.shelves,
    surahs: surahs ?? this.surahs,
    groupsLoaded: groupsLoaded ?? this.groupsLoaded,
    shelvesLoaded: shelvesLoaded ?? this.shelvesLoaded,
    surahsLoaded: surahsLoaded ?? this.surahsLoaded,
    groupsFailure: groupsFailure != null ? groupsFailure() : this.groupsFailure,
    shelvesFailure: shelvesFailure != null
        ? shelvesFailure()
        : this.shelvesFailure,
    surahsFailure: surahsFailure != null ? surahsFailure() : this.surahsFailure,
  );
}

final class CategoriesFailed extends CategoriesState {
  const CategoriesFailed(this.failure);

  final Failure failure;
}

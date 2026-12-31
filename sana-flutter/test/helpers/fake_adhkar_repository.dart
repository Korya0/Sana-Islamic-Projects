import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_group.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_shelf.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_surah.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_repository.dart';

/// In-memory fake for tests (cubits, widgets, integration flows).
final class FakeAdhkarRepository implements AdhkarRepository {
  FakeAdhkarRepository({
    this.categories = const [],
    this.itemsByKey = const {},
    this.groups = const [],
    this.shelves = const [],
    this.quranSurahs = const [],
    this.categoriesFailure,
    this.itemsFailure,
    this.groupsFailure,
    this.shelvesFailure,
    this.quranSurahsFailure,
  });

  final List<AzkarCategory> categories;
  Map<String, List<AzkarItem>> itemsByKey;
  final List<AzkarGroup> groups;
  final List<AzkarShelf> shelves;
  final List<AzkarSurah> quranSurahs;
  final Failure? categoriesFailure;
  final Failure? itemsFailure;
  final Failure? groupsFailure;
  final Failure? shelvesFailure;
  final Failure? quranSurahsFailure;

  @override
  Future<Result<List<AzkarCategory>>> getCategories() async {
    final failure = categoriesFailure;
    if (failure != null) return FailureResult(failure);
    return Success(categories);
  }

  @override
  Future<Result<List<AzkarItem>>> getItems(String categoryKey) async {
    final failure = itemsFailure;
    if (failure != null) return FailureResult(failure);
    return Success(itemsByKey[categoryKey] ?? const []);
  }

  @override
  Future<Result<List<AzkarGroup>>> getGroups() async {
    final failure = groupsFailure;
    if (failure != null) return FailureResult(failure);
    return Success(groups);
  }

  @override
  Future<Result<List<AzkarShelf>>> getShelves() async {
    final failure = shelvesFailure;
    if (failure != null) return FailureResult(failure);
    return Success(shelves);
  }

  @override
  Future<Result<List<AzkarSurah>>> getQuranSurahs() async {
    final failure = quranSurahsFailure;
    if (failure != null) return FailureResult(failure);
    return Success(quranSurahs);
  }
}

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_repository.dart';

/// In-memory fake for tests (cubits, widgets, integration flows).
final class FakeAdhkarRepository implements AdhkarRepository {
  FakeAdhkarRepository({
    this.categories = const [],
    this.itemsByKey = const {},
    this.categoriesFailure,
    this.itemsFailure,
  });

  final List<AzkarCategory> categories;
  final Map<String, List<AzkarItem>> itemsByKey;
  final Failure? categoriesFailure;
  final Failure? itemsFailure;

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
}

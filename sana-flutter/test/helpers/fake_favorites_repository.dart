import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/entities/favorite_categories_data.dart';
import 'package:sana/features/adhkar/domain/repositories/favorites_repository.dart';

/// In-memory fake for tests (home grid, categories cubit).
final class FakeFavoritesRepository implements FavoritesRepository {
  FakeFavoritesRepository({
    this.stored = const FavoriteCategoriesData(),
    this.writeFailure,
  });

  FavoriteCategoriesData stored;
  Failure? writeFailure;
  int writes = 0;

  @override
  Future<FavoriteCategoriesData> read() async => stored;

  @override
  Future<Result<void>> write(FavoriteCategoriesData data) async {
    writes++;
    final failure = writeFailure;
    if (failure != null) return FailureResult(failure);
    stored = data;
    return const Success<void>(null);
  }
}

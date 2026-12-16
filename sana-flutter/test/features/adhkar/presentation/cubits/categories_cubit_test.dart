import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/data/repositories/fake_adhkar_repository.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_repository.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_state.dart';

const _categories = [
  AzkarCategory(key: 'sleep', title: 'أذكار النوم', cardTitle: 'النوم'),
  AzkarCategory(key: 'mosque', title: 'أذكار المسجد', cardTitle: 'المسجد'),
];

void main() {
  test('load success emits the bundled categories', () async {
    final cubit = CategoriesCubit(
      FakeAdhkarRepository(categories: _categories),
    );
    addTearDown(cubit.close);

    await cubit.load();

    expect(cubit.state, isA<CategoriesLoaded>());
    expect((cubit.state as CategoriesLoaded).categories.map((c) => c.key), [
      'sleep',
      'mosque',
    ]);
  });

  test('load failure emits CategoriesFailed with the failure', () async {
    final cubit = CategoriesCubit(
      FakeAdhkarRepository(categoriesFailure: const UnknownFailure()),
    );
    addTearDown(cubit.close);

    await cubit.load();

    expect(cubit.state, isA<CategoriesFailed>());
    expect((cubit.state as CategoriesFailed).failure, isA<UnknownFailure>());
  });

  test('a second load after failure can succeed', () async {
    final repository = _FlippableRepository();
    final cubit = CategoriesCubit(repository);
    addTearDown(cubit.close);

    await cubit.load();
    expect(cubit.state, isA<CategoriesFailed>());

    repository.failure = null;
    await cubit.load();

    expect(cubit.state, isA<CategoriesLoaded>());
  });
}

final class _FlippableRepository implements AdhkarRepository {
  Failure? failure = const UnknownFailure();

  @override
  Future<Result<List<AzkarCategory>>> getCategories() async {
    final currentFailure = failure;
    if (currentFailure != null) return FailureResult(currentFailure);
    return const Success(_categories);
  }

  @override
  Future<Result<List<AzkarItem>>> getItems(String categoryKey) async {
    return const Success([]);
  }
}

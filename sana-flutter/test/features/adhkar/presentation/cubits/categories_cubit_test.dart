import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';

import '../../../../helpers/fake_adhkar_repository.dart';
import '../../../../helpers/fake_custom_azkar_repository.dart';
import '../../../../helpers/fake_favorites_repository.dart';

import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_group.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_shelf.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_surah.dart';
import 'package:sana/features/adhkar/domain/entities/custom_azkar_data.dart';
import 'package:sana/features/adhkar/domain/entities/favorite_categories_data.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_repository.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_state.dart';

const _categories = [
  AzkarCategory(key: 'sleep', title: 'أذكار النوم', cardTitle: 'النوم'),
  AzkarCategory(key: 'mosque', title: 'أذكار المسجد', cardTitle: 'المسجد'),
];

CategoriesCubit _buildCubit(
  AdhkarRepository repository,
  FakeFavoritesRepository favorites, {
  FakeCustomAzkarRepository? custom,
}) => CategoriesCubit(
  repository,
  favorites,
  custom ?? FakeCustomAzkarRepository(),
);

void main() {
  test('load success emits the bundled categories', () async {
    final cubit = _buildCubit(
      FakeAdhkarRepository(categories: _categories),
      FakeFavoritesRepository(),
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
    final cubit = _buildCubit(
      FakeAdhkarRepository(categoriesFailure: const UnknownFailure()),
      FakeFavoritesRepository(),
    );
    addTearDown(cubit.close);

    await cubit.load();

    expect(cubit.state, isA<CategoriesFailed>());
    expect((cubit.state as CategoriesFailed).failure, isA<UnknownFailure>());
  });

  test('a second load after failure can succeed', () async {
    final repository = _FlippableRepository();
    final cubit = _buildCubit(repository, FakeFavoritesRepository());
    addTearDown(cubit.close);

    await cubit.load();
    expect(cubit.state, isA<CategoriesFailed>());

    repository.failure = null;
    await cubit.load();

    expect(cubit.state, isA<CategoriesLoaded>());
  });

  test('load merges stored favorites into the loaded state', () async {
    final cubit = _buildCubit(
      FakeAdhkarRepository(categories: _categories),
      FakeFavoritesRepository(
        stored: const FavoriteCategoriesData(keys: ['mosque']),
      ),
    );
    addTearDown(cubit.close);

    await cubit.load();

    final state = cubit.state as CategoriesLoaded;
    expect(state.favoriteKeys, ['mosque']);
    expect(state.isFavorite('mosque'), isTrue);
    expect(state.isFavorite('sleep'), isFalse);
  });

  test(
    'load drops pins of deleted categories and persists the cleanup',
    () async {
      final favorites = FakeFavoritesRepository(
        stored: const FavoriteCategoriesData(keys: ['sleep', 'ghost']),
      );
      final cubit = _buildCubit(
        FakeAdhkarRepository(categories: _categories),
        favorites,
      );
      addTearDown(cubit.close);

      await cubit.load();

      expect((cubit.state as CategoriesLoaded).favoriteKeys, ['sleep']);
      expect(favorites.stored.keys, ['sleep']);
      expect(favorites.writes, 1);
    },
  );

  test(
    'load still shows the pruned pins when the cleanup write fails',
    () async {
      final favorites = FakeFavoritesRepository(
        stored: const FavoriteCategoriesData(keys: ['sleep', 'ghost']),
        writeFailure: const UnknownFailure(),
      );
      final cubit = _buildCubit(
        FakeAdhkarRepository(categories: _categories),
        favorites,
      );
      addTearDown(cubit.close);

      await cubit.load();

      expect(cubit.state, isA<CategoriesLoaded>());
      expect((cubit.state as CategoriesLoaded).favoriteKeys, ['sleep']);
      expect(favorites.stored.keys, ['sleep', 'ghost']);
    },
  );

  test('toggleFavorite pins, persists, and emits', () async {
    final favorites = FakeFavoritesRepository();
    final cubit = _buildCubit(
      FakeAdhkarRepository(categories: _categories),
      favorites,
    );
    addTearDown(cubit.close);
    await cubit.load();

    final result = await cubit.toggleFavorite('mosque');

    expect(result, isA<Success<void>>());
    expect((cubit.state as CategoriesLoaded).favoriteKeys, ['mosque']);
    expect(favorites.stored.keys, ['mosque']);
  });

  test('toggleFavorite unpins an already pinned category', () async {
    final favorites = FakeFavoritesRepository(
      stored: const FavoriteCategoriesData(keys: ['mosque']),
    );
    final cubit = _buildCubit(
      FakeAdhkarRepository(categories: _categories),
      favorites,
    );
    addTearDown(cubit.close);
    await cubit.load();

    await cubit.toggleFavorite('mosque');

    expect((cubit.state as CategoriesLoaded).favoriteKeys, isEmpty);
    expect(favorites.stored.keys, isEmpty);
  });

  test(
    'toggleFavorite failure keeps the state and reports the failure',
    () async {
      final favorites = FakeFavoritesRepository(
        stored: const FavoriteCategoriesData(keys: ['sleep']),
      );
      final cubit = _buildCubit(
        FakeAdhkarRepository(categories: _categories),
        favorites,
      );
      addTearDown(cubit.close);
      await cubit.load();
      favorites.writeFailure = const UnknownFailure();

      final result = await cubit.toggleFavorite('mosque');

      expect(result, isA<FailureResult<void>>());
      expect((cubit.state as CategoriesLoaded).favoriteKeys, ['sleep']);
    },
  );

  test('toggleFavorite before load fails and writes nothing', () async {
    final favorites = FakeFavoritesRepository();
    final cubit = _buildCubit(
      FakeAdhkarRepository(categories: _categories),
      favorites,
    );
    addTearDown(cubit.close);

    final result = await cubit.toggleFavorite('sleep');

    expect(result, isA<FailureResult<void>>());
    expect(favorites.writes, 0);
  });

  test('deleteCustomCategory removes it and reloads', () async {
    const category = AzkarCategory(
      key: 'sleep',
      title: 'أذكار النوم',
      cardTitle: 'النوم',
    );
    final custom = FakeCustomAzkarRepository(
      saved: const CustomAzkarData(
        customCategories: [CustomCategory(category: category, items: [])],
      ),
    );
    final cubit = _buildCubit(
      FakeAdhkarRepository(categories: _categories),
      FakeFavoritesRepository(),
      custom: custom,
    );
    addTearDown(cubit.close);
    await cubit.load();

    final result = await cubit.deleteCustomCategory('sleep');

    expect(result, isA<Success<void>>());
    expect(custom.saved.customCategories, isEmpty);
    expect(cubit.state, isA<CategoriesLoaded>());
  });

  test('deleteCustomCategory failure keeps it and reports', () async {
    const category = AzkarCategory(
      key: 'sleep',
      title: 'أذكار النوم',
      cardTitle: 'النوم',
    );
    final custom = FakeCustomAzkarRepository(
      saved: const CustomAzkarData(
        customCategories: [CustomCategory(category: category, items: [])],
      ),
    );
    final cubit = _buildCubit(
      FakeAdhkarRepository(categories: _categories),
      FakeFavoritesRepository(),
      custom: custom,
    );
    addTearDown(cubit.close);
    await cubit.load();
    custom.writeFailure = const UnknownFailure();

    final result = await cubit.deleteCustomCategory('sleep');

    expect(result, isA<FailureResult<void>>());
    expect(custom.saved.customCategories, hasLength(1));
  });

  test('restoreBuiltInCategory drops the saved edit and reloads', () async {
    final custom = FakeCustomAzkarRepository(
      saved: const CustomAzkarData(
        builtInEdits: {
          'sleep': BuiltInEdit(targetOverrides: {'1': 3}),
        },
      ),
    );
    final cubit = _buildCubit(
      FakeAdhkarRepository(categories: _categories),
      FakeFavoritesRepository(),
      custom: custom,
    );
    addTearDown(cubit.close);
    await cubit.load();

    final result = await cubit.restoreBuiltInCategory('sleep');

    expect(result, isA<Success<void>>());
    expect(custom.saved.builtInEdits, isEmpty);
    expect(cubit.state, isA<CategoriesLoaded>());
  });

  test('restoreBuiltInCategory failure keeps the edit', () async {
    final custom = FakeCustomAzkarRepository(
      saved: const CustomAzkarData(
        builtInEdits: {
          'sleep': BuiltInEdit(targetOverrides: {'1': 3}),
        },
      ),
    );
    final cubit = _buildCubit(
      FakeAdhkarRepository(categories: _categories),
      FakeFavoritesRepository(),
      custom: custom,
    );
    addTearDown(cubit.close);
    await cubit.load();
    custom.writeFailure = const UnknownFailure();

    final result = await cubit.restoreBuiltInCategory('sleep');

    expect(result, isA<FailureResult<void>>());
    expect(custom.saved.builtInEdits, hasLength(1));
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

  @override
  Future<Result<List<AzkarGroup>>> getGroups() async => const Success([]);

  @override
  Future<Result<List<AzkarShelf>>> getShelves() async => const Success([]);

  @override
  Future<Result<List<AzkarSurah>>> getQuranSurahs() async => const Success([]);
}

import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';
import 'package:sana/features/adhkar/data/repositories/favorites_repository_impl.dart';
import 'package:sana/features/adhkar/domain/entities/favorite_categories_data.dart';

final class _ThrowingStorage implements LocalStorage {
  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) async {
    throw StateError('disk full');
  }

  @override
  Future<void> delete(String key) async {}
}

void main() {
  test('first read returns empty favorites and writes nothing', () async {
    final storage = InMemoryLocalStorage();
    final repo = FavoritesRepositoryImpl(storage);

    final favorites = await repo.read();

    expect(favorites.keys, isEmpty);
    expect(await storage.read(StorageKeys.adhkarFavoriteCategories), isNull);
  });

  test('written favorites survive a new repository instance', () async {
    final storage = InMemoryLocalStorage();
    const written = FavoriteCategoriesData(keys: ['sleep', 'morning_evening']);

    final result = await FavoritesRepositoryImpl(storage).write(written);
    final restored = await FavoritesRepositoryImpl(storage).read();

    expect(result, isA<Success<void>>());
    expect(restored, written);
  });

  test('corrupt payload falls back to empty and is preserved', () async {
    final storage = InMemoryLocalStorage();
    await storage.write(StorageKeys.adhkarFavoriteCategories, 'not json');
    final repo = FavoritesRepositoryImpl(storage);

    final favorites = await repo.read();

    expect(favorites.keys, isEmpty);
    expect(
      await storage.read(StorageKeys.adhkarFavoriteCategories),
      'not json',
    );
  });

  test('non-object JSON falls back to empty', () async {
    final storage = InMemoryLocalStorage();
    await storage.write(StorageKeys.adhkarFavoriteCategories, '[1, 2, 3]');

    final favorites = await FavoritesRepositoryImpl(storage).read();

    expect(favorites.keys, isEmpty);
  });

  test('a storage write failure becomes a FailureResult', () async {
    final repo = FavoritesRepositoryImpl(_ThrowingStorage());

    final result = await repo.write(const FavoriteCategoriesData());

    expect(result, isA<FailureResult<void>>());
  });
}

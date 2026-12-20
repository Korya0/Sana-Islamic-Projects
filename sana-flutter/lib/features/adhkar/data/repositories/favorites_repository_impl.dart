import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/adhkar/data/models/favorite_categories_model.dart';
import 'package:sana/features/adhkar/data/repositories/json_single_value_store.dart';
import 'package:sana/features/adhkar/domain/entities/favorite_categories_data.dart';
import 'package:sana/features/adhkar/domain/repositories/favorites_repository.dart';

final class FavoritesRepositoryImpl implements FavoritesRepository {
  FavoritesRepositoryImpl(LocalStorage storage, {AppLogger? logger})
    : _store = JsonSingleValueStore<FavoriteCategoriesData>(
        storage: storage,
        key: StorageKeys.adhkarFavoriteCategories,
        decode: FavoriteCategoriesModel.fromJson,
        encode: (data) => FavoriteCategoriesModel.fromEntity(data).toJson(),
        fallback: const FavoriteCategoriesData(),
        readLogLabel: 'FavoritesRepository: reading favorites failed',
        writeLogLabel: 'FavoritesRepository: writing favorites failed',
        logger: logger,
      );

  final JsonSingleValueStore<FavoriteCategoriesData> _store;

  @override
  Future<FavoriteCategoriesData> read() => _store.read();

  @override
  Future<Result<void>> write(FavoriteCategoriesData data) => _store.write(data);
}

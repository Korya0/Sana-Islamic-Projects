import 'dart:convert';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/adhkar/data/models/favorite_categories_model.dart';
import 'package:sana/features/adhkar/domain/entities/favorite_categories_data.dart';
import 'package:sana/features/adhkar/domain/repositories/favorites_repository.dart';

final class FavoritesRepositoryImpl implements FavoritesRepository {
  FavoritesRepositoryImpl(this._storage, {this._logger});

  final LocalStorage _storage;
  final AppLogger? _logger;

  @override
  Future<FavoriteCategoriesData> read() async {
    try {
      final raw = await _storage.read(StorageKeys.adhkarFavoriteCategories);
      if (raw == null) return const FavoriteCategoriesData();
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const FavoriteCategoriesData();
      return FavoriteCategoriesModel.fromJson(decoded.cast<String, dynamic>());
    } on Object catch (error, stackTrace) {
      // Fall back without touching the stored payload (spec Part 5).
      _logger?.error(
        'FavoritesRepository: reading favorites failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FavoriteCategoriesData();
    }
  }

  @override
  Future<Result<void>> write(FavoriteCategoriesData data) async {
    try {
      await _storage.write(
        StorageKeys.adhkarFavoriteCategories,
        jsonEncode(FavoriteCategoriesModel.fromEntity(data).toJson()),
      );
      return const Success<void>(null);
    } on Object catch (error, stackTrace) {
      _logger?.error(
        'FavoritesRepository: writing favorites failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult<void>(UnknownFailure());
    }
  }
}

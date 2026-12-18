import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/custom_azkar_data.dart';
import 'package:sana/features/adhkar/domain/entities/favorite_categories_data.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/custom_azkar_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/favorites_repository.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_state.dart';

/// Loads the bundled adhkar categories for the home grid (spec Part 1), the
/// pinned favorites that float them to the front, and the category actions
/// the home card offers on long-press.
class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit(
    this._repository,
    this._favoritesRepository,
    this._customRepository,
  ) : super(const CategoriesInitial());

  final AdhkarRepository _repository;
  final FavoritesRepository _favoritesRepository;
  final CustomAzkarRepository _customRepository;

  Future<void> load() async {
    emit(const CategoriesLoading());
    final result = await _repository.getCategories();
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        final favoriteKeys = await _loadFavorites(value);
        if (isClosed) return;
        emit(CategoriesLoaded(value, favoriteKeys: favoriteKeys));
      case FailureResult(:final failure):
        emit(CategoriesFailed(failure));
    }
  }

  /// Reads the stored pins and drops ones whose category no longer exists
  /// (a deleted custom category). The cleanup write is best-effort: the
  /// pruned view is shown even when persisting it fails.
  Future<List<String>> _loadFavorites(List<AzkarCategory> categories) async {
    final stored = await _favoritesRepository.read();
    final kept = stored.retaining({
      for (final category in categories) category.key,
    });
    if (kept != stored) {
      await _favoritesRepository.write(kept);
    }
    return kept.keys;
  }

  /// Pins or unpins [key]; the state changes only after the write succeeds.
  Future<Result<void>> toggleFavorite(String key) async {
    final current = state;
    if (current is! CategoriesLoaded) {
      return const FailureResult<void>(UnknownFailure());
    }
    final next = FavoriteCategoriesData(keys: current.favoriteKeys)
        .toggled(key);
    final result = await _favoritesRepository.write(next);
    if (isClosed) return result;
    if (result is Success<void>) {
      emit(CategoriesLoaded(current.categories, favoriteKeys: next.keys));
    }
    return result;
  }

  /// Deletes a custom category (spec Part 3) and reloads the grid, which also
  /// prunes its pin. The caller cleans its reminders.
  Future<Result<void>> deleteCustomCategory(String key) async {
    final custom = await _customRepository.read();
    final result = await _customRepository.write(
      CustomAzkarData(
        customCategories: [
          for (final entry in custom.customCategories)
            if (entry.category.key != key) entry,
        ],
        builtInEdits: custom.builtInEdits,
      ),
    );
    if (isClosed) return result;
    if (result is Success<void>) await load();
    return result;
  }

  /// Drops a built-in category's saved edits (spec Part 3) and reloads.
  Future<Result<void>> restoreBuiltInCategory(String key) async {
    final custom = await _customRepository.read();
    final result = await _customRepository.write(
      CustomAzkarData(
        customCategories: custom.customCategories,
        builtInEdits: {
          for (final entry in custom.builtInEdits.entries)
            if (entry.key != key) entry.key: entry.value,
        },
      ),
    );
    if (isClosed) return result;
    if (result is Success<void>) await load();
    return result;
  }
}

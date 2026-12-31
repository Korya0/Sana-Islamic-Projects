import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_shelf.dart';
import 'package:sana/features/adhkar/domain/entities/custom_azkar_data.dart';
import 'package:sana/features/adhkar/domain/entities/favorite_categories_data.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/custom_azkar_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/favorites_repository.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_state.dart';

/// Loads the adhkar home data (categories, shortcuts source data, and
/// section-sheet content) and manages pinned favorites / category actions.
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
        final groupsResult = await _repository.getGroups();
        final shelvesResult = await _repository.getShelves();
        final surahsResult = await _repository.getQuranSurahs();
        final favoriteKeys = await _loadFavorites(
          value,
          shelvesResult: shelvesResult,
        );
        if (isClosed) return;
        emit(
          CategoriesLoaded(
            value,
            favoriteKeys: favoriteKeys,
            groups: _valueOrEmpty(groupsResult),
            shelves: _valueOrEmpty(shelvesResult),
            surahs: _valueOrEmpty(surahsResult),
            groupsFailure: _failureOrNull(groupsResult),
            shelvesFailure: _failureOrNull(shelvesResult),
            surahsFailure: _failureOrNull(surahsResult),
          ),
        );
      case FailureResult(:final failure):
        emit(CategoriesFailed(failure));
    }
  }

  static List<T> _valueOrEmpty<T>(Result<List<T>> result) => switch (result) {
    Success(:final value) => value,
    FailureResult() => const [],
  };

  static Failure? _failureOrNull<T>(Result<List<T>> result) => switch (result) {
    Success() => null,
    FailureResult(:final failure) => failure,
  };

  /// Reads the stored pins and drops ones whose target no longer exists
  /// (a deleted custom category). Section/shelf pins are kept when the
  /// section exists. Shelf pins are pruned only when shelves were loaded
  /// successfully (to avoid dropping them on a transient load failure).
  Future<List<String>> _loadFavorites(
    List<AzkarCategory> categories, {
    required Result<List<AzkarShelf>> shelvesResult,
  }) async {
    final stored = await _favoritesRepository.read();
    const sectionKeys = {'hisn_muslim', 'quran_duas'};
    final knownCategoryKeys = {for (final category in categories) category.key};

    final FavoriteCategoriesData kept;
    if (shelvesResult case Success<List<AzkarShelf>>(:final value)) {
      final shelfIds = {for (final shelf in value) shelf.id};
      kept = stored.retaining({
        ...knownCategoryKeys,
        ...shelfIds,
        ...sectionKeys,
      });
    } else {
      // Shelves unknown (load failed): skip pruning to avoid dropping valid shelf pins.
      kept = stored;
    }
    if (kept != stored) {
      await _favoritesRepository.write(kept);
    }
    return kept.keys;
  }

  /// Pins or unpins [key]; the state changes only after the write succeeds.
  /// Reads custom-azkar data for category actions (edit/delete/restore flags).
  Future<CustomAzkarData> readCustomAzkar() => _customRepository.read();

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
      emit(
        CategoriesLoaded(
          current.categories,
          favoriteKeys: next.keys,
          groups: current.groups,
          shelves: current.shelves,
          surahs: current.surahs,
          groupsFailure: current.groupsFailure,
          shelvesFailure: current.shelvesFailure,
          surahsFailure: current.surahsFailure,
        ),
      );
    }
    return result;
  }

  /// Deletes a custom category (spec Part 3) and reloads the grid, which also
  /// prunes its pin. The caller cleans its reminders.
  Future<Result<void>> deleteCustomCategory(String key) async {
    final custom = await _customRepository.read();
    final result = await _customRepository.write(
      custom.withoutCustomCategory(key),
    );
    if (isClosed) return result;
    if (result is Success<void>) await load();
    return result;
  }

  /// Drops a built-in category's saved edits (spec Part 3) and reloads.
  Future<Result<void>> restoreBuiltInCategory(String key) async {
    final custom = await _customRepository.read();
    final result = await _customRepository.write(
      custom.withoutBuiltInEdit(key),
    );
    if (isClosed) return result;
    if (result is Success<void>) await load();
    return result;
  }
}

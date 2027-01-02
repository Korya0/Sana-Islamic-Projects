import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/favorite_categories_data.dart';
import 'package:sana/features/adhkar/domain/entities/custom_azkar_data.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/custom_azkar_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/favorites_repository.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_state.dart';

/// Loads the adhkar home data lazily (categories + favorites on start;
/// groups, shelves, and Quran surahs only when the user opens a section)
/// and manages pinned favorites / category actions.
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

  /// Lazily loads Hisn groups when the user opens the حصن المسلم sheet.
  Future<void> ensureGroupsLoaded() async {
    final current = state;
    if (current is! CategoriesLoaded) return;
    if (current.groupsLoaded && current.groupsFailure == null) return;
    final result = await _repository.getGroups();
    if (isClosed) return;
    final latest = state;
    if (latest is! CategoriesLoaded) return;
    switch (result) {
      case Success(:final value):
        emit(
          latest.copyWith(
            groups: value,
            groupsLoaded: true,
            groupsFailure: () => null,
          ),
        );
      case FailureResult(:final failure):
        emit(latest.copyWith(groupsLoaded: true, groupsFailure: () => failure));
    }
  }

  /// Lazily loads collection shelves (ruqyah/duas/family) on demand.
  Future<void> ensureShelvesLoaded() async {
    final current = state;
    if (current is! CategoriesLoaded) return;
    if (current.shelvesLoaded && current.shelvesFailure == null) return;
    final result = await _repository.getShelves();
    if (isClosed) return;
    final latest = state;
    if (latest is! CategoriesLoaded) return;
    switch (result) {
      case Success(:final value):
        emit(
          latest.copyWith(
            shelves: value,
            shelvesLoaded: true,
            shelvesFailure: () => null,
          ),
        );
      case FailureResult(:final failure):
        emit(
          latest.copyWith(shelvesLoaded: true, shelvesFailure: () => failure),
        );
    }
  }

  /// Lazily loads Quran-dua surahs when the user opens the Quran sheet.
  Future<void> ensureSurahsLoaded() async {
    final current = state;
    if (current is! CategoriesLoaded) return;
    if (current.surahsLoaded && current.surahsFailure == null) return;
    final result = await _repository.getQuranSurahs();
    if (isClosed) return;
    final latest = state;
    if (latest is! CategoriesLoaded) return;
    switch (result) {
      case Success(:final value):
        emit(
          latest.copyWith(
            surahs: value,
            surahsLoaded: true,
            surahsFailure: () => null,
          ),
        );
      case FailureResult(:final failure):
        emit(latest.copyWith(surahsLoaded: true, surahsFailure: () => failure));
    }
  }

  /// Reads stored pins, dropping any whose target category no longer exists
  /// (e.g. a deleted custom category). Known section/shelf ids are kept.
  Future<List<String>> _loadFavorites(List<AzkarCategory> categories) async {
    final stored = await _favoritesRepository.read();
    const knownSectionKeys = {
      'hisn_muslim',
      'quran_duas',
      'ruqyah',
      'duas',
      'family',
    };
    final knownCategoryKeys = {for (final category in categories) category.key};
    final kept = stored.retaining({...knownCategoryKeys, ...knownSectionKeys});
    if (kept != stored) {
      await _favoritesRepository.write(kept);
    }
    return kept.keys;
  }

  /// Reads custom-azkar data for category actions (edit/delete/restore flags).
  Future<CustomAzkarData> readCustomAzkar() => _customRepository.read();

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
    final latest = state;
    if (result is Success<void> && latest is CategoriesLoaded) {
      emit(latest.copyWith(favoriteKeys: next.keys));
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

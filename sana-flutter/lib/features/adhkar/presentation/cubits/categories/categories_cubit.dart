import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_repository.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_state.dart';

/// Loads the bundled adhkar categories for the home grid (spec Part 1).
class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit(this._repository) : super(const CategoriesInitial());

  final AdhkarRepository _repository;

  Future<void> load() async {
    emit(const CategoriesLoading());
    final result = await _repository.getCategories();
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        emit(CategoriesLoaded(value));
      case FailureResult(:final failure):
        emit(CategoriesFailed(failure));
    }
  }
}

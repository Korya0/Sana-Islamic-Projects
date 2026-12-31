import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/helpers/arabic_text.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';
import 'package:sana/features/names_of_allah/data/repositories/names_of_allah_repository.dart';
import 'package:sana/features/names_of_allah/presentation/cubit/names_of_allah_state.dart';

final class NamesOfAllahCubit extends Cubit<NamesOfAllahState> {
  NamesOfAllahCubit(this._repository) : super(const NamesOfAllahInitial());

  final NamesOfAllahRepository _repository;

  /// Query typed before the names finished loading; applied on load success.
  String _pendingQuery = '';

  Future<void> load() async {
    emit(const NamesOfAllahLoading());
    final result = await _repository.getAll();
    if (isClosed) return;
    switch (result) {
      case Success<List<NameOfAllahModel>>(:final value):
        emit(
          NamesOfAllahLoaded(
            allNames: value,
            filteredNames: _filter(value, _pendingQuery),
            searchQuery: _pendingQuery,
          ),
        );
      case FailureResult<List<NameOfAllahModel>>(:final failure):
        emit(NamesOfAllahError(failure));
    }
  }

  void search(String query) {
    final normalized = ArabicText.normalizeForSearch(query);
    _pendingQuery = normalized;
    final current = state;
    if (current is! NamesOfAllahLoaded) return;

    emit(
      NamesOfAllahLoaded(
        allNames: current.allNames,
        filteredNames: _filter(current.allNames, normalized),
        searchQuery: normalized,
      ),
    );
  }

  void clearSearch() => search('');

  List<NameOfAllahModel> _filter(List<NameOfAllahModel> names, String query) {
    if (query.isEmpty) return names;
    return names
        .where(
          (item) =>
              ArabicText.normalizeForSearch(item.name).contains(query) ||
              ArabicText.normalizeForSearch(item.nameArabic).contains(query) ||
              ArabicText.normalizeForSearch(item.meaning).contains(query),
        )
        .toList(growable: false);
  }
}

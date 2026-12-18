import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/text/arabic_text.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';
import 'package:sana/features/names_of_allah/data/repositories/names_of_allah_repository.dart';
import 'package:sana/features/names_of_allah/presentation/cubit/names_of_allah_state.dart';

final class NamesOfAllahCubit extends Cubit<NamesOfAllahState> {
  NamesOfAllahCubit(this._repository) : super(const NamesOfAllahInitial());

  final NamesOfAllahRepository _repository;

  Future<void> load() async {
    emit(const NamesOfAllahLoading());
    final result = await _repository.getAll();
    if (isClosed) return;
    switch (result) {
      case Success<List<NameOfAllahModel>>(:final value):
        emit(NamesOfAllahLoaded(allNames: value, filteredNames: value));
      case FailureResult<List<NameOfAllahModel>>():
        emit(const NamesOfAllahError());
    }
  }

  void search(String query) {
    final current = state;
    if (current is! NamesOfAllahLoaded) return;

    final normalized = ArabicText.normalize(query);
    if (normalized.isEmpty) {
      emit(
        NamesOfAllahLoaded(
          allNames: current.allNames,
          filteredNames: current.allNames,
        ),
      );
      return;
    }

    final filtered = current.allNames
        .where(
          (item) =>
              item.name.contains(normalized) ||
              item.nameArabic.contains(normalized) ||
              item.meaning.contains(normalized),
        )
        .toList(growable: false);

    emit(
      NamesOfAllahLoaded(
        allNames: current.allNames,
        filteredNames: filtered,
        searchQuery: normalized,
      ),
    );
  }

  void clearSearch() => search('');
}

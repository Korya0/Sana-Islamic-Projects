import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';
import 'package:sana/features/names_of_allah/data/repositories/names_of_allah_repository.dart';
import 'package:sana/features/names_of_allah/presentation/cubit/names_of_allah_cubit.dart';
import 'package:sana/features/names_of_allah/presentation/cubit/names_of_allah_state.dart';

final class _FakeNamesOfAllahRepository implements NamesOfAllahRepository {
  _FakeNamesOfAllahRepository(this._result);

  final Result<List<NameOfAllahModel>> _result;

  @override
  Future<Result<List<NameOfAllahModel>>> getAll() async => _result;
}

const _sampleNames = [
  NameOfAllahModel(
    id: 1,
    name: 'الأول',
    nameArabic: 'الأوَّلُ',
    meaning: 'الذي ليس قبله شيء',
    explanation: 'شرح الأول',
    quranEvidence: [],
    hadithEvidence: [],
    scholarlyStatements: [],
    relatedNames: [],
  ),
  NameOfAllahModel(
    id: 2,
    name: 'الرحمن',
    nameArabic: 'الرَّحْمَٰنُ',
    meaning: 'ذو الرحمة الواسعة',
    explanation: 'شرح الرحمن',
    quranEvidence: [],
    hadithEvidence: [],
    scholarlyStatements: [],
    relatedNames: [],
  ),
];

void main() {
  group('NamesOfAllahCubit', () {
    test('load emits Loading then Loaded on success', () async {
      final cubit = NamesOfAllahCubit(
        _FakeNamesOfAllahRepository(const Success(_sampleNames)),
      );
      addTearDown(cubit.close);

      await cubit.load();

      expect(
        cubit.state,
        const NamesOfAllahLoaded(
          allNames: _sampleNames,
          filteredNames: _sampleNames,
        ),
      );
    });

    test('load emits Error on failure', () async {
      final cubit = NamesOfAllahCubit(
        _FakeNamesOfAllahRepository(const FailureResult(UnknownFailure())),
      );
      addTearDown(cubit.close);

      await cubit.load();

      expect(cubit.state, const NamesOfAllahError());
    });

    test('search filters by un-diacritized name and meaning', () async {
      final cubit = NamesOfAllahCubit(
        _FakeNamesOfAllahRepository(const Success(_sampleNames)),
      );
      addTearDown(cubit.close);
      await cubit.load();

      cubit.search('الرحمن');
      var loaded = cubit.state as NamesOfAllahLoaded;
      expect(loaded.filteredNames, [_sampleNames[1]]);
      expect(loaded.searchQuery, 'الرحمن');

      cubit.search('قبله');
      loaded = cubit.state as NamesOfAllahLoaded;
      expect(loaded.filteredNames, [_sampleNames[0]]);

      cubit.clearSearch();
      loaded = cubit.state as NamesOfAllahLoaded;
      expect(loaded.filteredNames, _sampleNames);
      expect(loaded.searchQuery, isEmpty);
    });
  });
}

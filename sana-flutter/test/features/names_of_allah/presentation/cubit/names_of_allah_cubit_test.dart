import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';
import 'package:sana/features/names_of_allah/data/repositories/names_of_allah_repository.dart';
import 'package:sana/features/names_of_allah/presentation/cubit/names_of_allah_cubit.dart';
import 'package:sana/features/names_of_allah/presentation/cubit/names_of_allah_state.dart';

final class _FakeNamesOfAllahRepository implements NamesOfAllahRepository {
  _FakeNamesOfAllahRepository(this._result) : _completer = null;

  _FakeNamesOfAllahRepository.pending(
    Completer<Result<List<NameOfAllahModel>>> completer,
  ) : _result = null,
      _completer = completer;

  final Result<List<NameOfAllahModel>>? _result;
  final Completer<Result<List<NameOfAllahModel>>>? _completer;

  @override
  Future<Result<List<NameOfAllahModel>>> getAll() =>
      _completer?.future ?? Future.value(_result!);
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

      final emissions = expectLater(
        cubit.stream,
        emitsInOrder([
          const NamesOfAllahLoading(),
          const NamesOfAllahLoaded(
            allNames: _sampleNames,
            filteredNames: _sampleNames,
          ),
        ]),
      );
      await cubit.load();
      await emissions;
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

    test('search ignores diacritics in the query', () async {
      final cubit = NamesOfAllahCubit(
        _FakeNamesOfAllahRepository(const Success(_sampleNames)),
      );
      addTearDown(cubit.close);
      await cubit.load();

      cubit.search('الرَّحْمن');

      final loaded = cubit.state as NamesOfAllahLoaded;
      expect(loaded.filteredNames, [_sampleNames[1]]);
    });

    test('search typed while loading applies once the names load', () async {
      final completer = Completer<Result<List<NameOfAllahModel>>>();
      final cubit = NamesOfAllahCubit(
        _FakeNamesOfAllahRepository.pending(completer),
      );
      addTearDown(cubit.close);

      final loading = cubit.load();
      cubit.search('الرحمن');
      completer.complete(const Success(_sampleNames));
      await loading;

      final loaded = cubit.state as NamesOfAllahLoaded;
      expect(loaded.filteredNames, [_sampleNames[1]]);
      expect(loaded.searchQuery, 'الرحمن');
    });
  });
}

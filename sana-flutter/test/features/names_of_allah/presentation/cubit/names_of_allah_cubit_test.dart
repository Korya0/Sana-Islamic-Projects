import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';
import 'package:sana/features/names_of_allah/presentation/cubit/names_of_allah_cubit.dart';
import 'package:sana/features/names_of_allah/presentation/cubit/names_of_allah_state.dart';

import '../../helpers/fake_names_repository.dart';
import '../../helpers/sample_names.dart';

void main() {
  group('NamesOfAllahCubit', () {
    test('load emits Loading then Loaded on success', () async {
      final cubit = NamesOfAllahCubit(FakeNamesOfAllahRepository());
      addTearDown(cubit.close);

      final emissions = expectLater(
        cubit.stream,
        emitsInOrder([
          const NamesOfAllahLoading(),
          const NamesOfAllahLoaded(
            allNames: sampleNames,
            filteredNames: sampleNames,
          ),
        ]),
      );
      await cubit.load();
      await emissions;
    });

    test('load emits Error on failure', () async {
      final cubit = NamesOfAllahCubit(
        FakeNamesOfAllahRepository(shouldFail: true),
      );
      addTearDown(cubit.close);

      await cubit.load();

      expect(cubit.state, const NamesOfAllahError(UnknownFailure()));
    });

    test('search filters by un-diacritized name and meaning', () async {
      final cubit = NamesOfAllahCubit(FakeNamesOfAllahRepository());
      addTearDown(cubit.close);
      await cubit.load();

      cubit.search('الرحمن');
      var loaded = cubit.state as NamesOfAllahLoaded;
      expect(loaded.filteredNames, [sampleNames[1]]);
      expect(loaded.searchQuery, 'الرحمن');

      cubit.search('قبله');
      loaded = cubit.state as NamesOfAllahLoaded;
      expect(loaded.filteredNames, [sampleNames[0]]);

      cubit.clearSearch();
      loaded = cubit.state as NamesOfAllahLoaded;
      expect(loaded.filteredNames, sampleNames);
      expect(loaded.searchQuery, isEmpty);
    });

    test('search ignores diacritics in the query', () async {
      final cubit = NamesOfAllahCubit(FakeNamesOfAllahRepository());
      addTearDown(cubit.close);
      await cubit.load();

      cubit.search('الرَّحْمن');

      final loaded = cubit.state as NamesOfAllahLoaded;
      expect(loaded.filteredNames, [sampleNames[1]]);
    });

    test('search typed while loading applies once the names load', () async {
      final completer = Completer<Result<List<NameOfAllahModel>>>();
      final cubit = NamesOfAllahCubit(
        FakeNamesOfAllahRepository(completer: completer),
      );
      addTearDown(cubit.close);

      final loading = cubit.load();
      cubit.search('الرحمن');
      completer.complete(const Success(sampleNames));
      await loading;

      final loaded = cubit.state as NamesOfAllahLoaded;
      expect(loaded.filteredNames, [sampleNames[1]]);
      expect(loaded.searchQuery, 'الرحمن');
    });
  });
}

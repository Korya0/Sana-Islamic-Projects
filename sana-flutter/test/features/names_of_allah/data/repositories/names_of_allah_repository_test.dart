import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/names_of_allah/data/data_sources/names_of_allah_local_data_source.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';
import 'package:sana/features/names_of_allah/data/repositories/names_of_allah_repository.dart';

final class _BrokenAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) => Future.error(StateError('missing'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('NamesOfAllahRepositoryImpl', () {
    test('loads all 99 names from bundled JSON asset', () async {
      final repository = NamesOfAllahRepositoryImpl(
        NamesOfAllahLocalDataSource(rootBundle),
      );

      final result = await repository.getAll();

      expect(result, isA<Success<List<NameOfAllahModel>>>());
      final names = (result as Success<List<NameOfAllahModel>>).value;
      expect(names, hasLength(99));
      expect(names.first.id, 1);
      expect(names.first.name, isNotEmpty);
      expect(names.first.nameArabic, isNotEmpty);
      expect(names.first.meaning, isNotEmpty);
      expect(names.last.id, 99);
    });

    test('returns FailureResult when asset loading fails', () async {
      final repository = NamesOfAllahRepositoryImpl(
        NamesOfAllahLocalDataSource(_BrokenAssetBundle()),
      );

      final result = await repository.getAll();

      expect(result, isA<FailureResult<List<NameOfAllahModel>>>());
      expect(
        (result as FailureResult<List<NameOfAllahModel>>).failure,
        isA<UnknownFailure>(),
      );
    });
  });
}

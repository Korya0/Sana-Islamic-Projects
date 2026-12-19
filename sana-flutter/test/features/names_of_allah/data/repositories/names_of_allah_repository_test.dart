import 'dart:convert';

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

final class _FakeAssetBundle extends CachingAssetBundle {
  _FakeAssetBundle(this._json);

  final String _json;

  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(Uint8List.fromList(utf8.encode(_json)));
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

    test('parses names from the asset JSON', () async {
      final repository = NamesOfAllahRepositoryImpl(
        NamesOfAllahLocalDataSource(
          _FakeAssetBundle(
            jsonEncode([
              {
                'id': 1,
                'name': 'الأول',
                'name_arabic': 'الأوَّلُ',
                'meaning': 'الذي ليس قبله شيء',
                'related_names': ['الآخر'],
              },
            ]),
          ),
        ),
      );

      final result = await repository.getAll();

      final names = (result as Success<List<NameOfAllahModel>>).value;
      expect(names, hasLength(1));
      expect(names.single.name, 'الأول');
      expect(names.single.nameArabic, 'الأوَّلُ');
      expect(names.single.relatedNames, ['الآخر']);
    });

    test('returns an empty success for an empty JSON array', () async {
      final repository = NamesOfAllahRepositoryImpl(
        NamesOfAllahLocalDataSource(_FakeAssetBundle('[]')),
      );

      final result = await repository.getAll();

      expect(result, isA<Success<List<NameOfAllahModel>>>());
      expect((result as Success<List<NameOfAllahModel>>).value, isEmpty);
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

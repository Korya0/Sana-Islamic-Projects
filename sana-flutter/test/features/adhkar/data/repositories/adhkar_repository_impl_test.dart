import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter/services.dart' show AssetBundle;
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/constants/app_assets.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/data/data_sources/bundled_adhkar_data_source.dart';
import 'package:sana/features/adhkar/data/repositories/adhkar_repository_impl.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';

final class _FakeAssetBundle extends AssetBundle {
  _FakeAssetBundle(this.files);

  final Map<String, String> files;

  @override
  Future<ByteData> load(String key) async {
    final value = files[key];
    if (value == null) throw FlutterError('missing asset: $key');
    final bytes = Uint8List.fromList(utf8.encode(value));
    return ByteData.view(bytes.buffer);
  }
}

void main() {
  AdhkarRepositoryImpl repoWith(Map<String, String> files) {
    return AdhkarRepositoryImpl(
      BundledAzkarDataSource(bundle: _FakeAssetBundle(files)),
    );
  }

  test('getCategories returns Success with parsed categories', () async {
    final repo = repoWith({
      AppAssets.azkarCategories:
          '[{"key": "sleep", "title": "أذكار النوم", "card_title": "النوم"}]',
    });

    final result = await repo.getCategories();

    expect(result, isA<Success<List<AzkarCategory>>>());
    final value = (result as Success<List<AzkarCategory>>).value;
    expect(value.single.key, 'sleep');
  });

  test('getItems returns Success with parsed items', () async {
    final repo = repoWith({
      '${AppAssets.azkarDir}sleep.json':
          '[{"id": 33, "text": "ذكر", "count": 3}]',
    });

    final result = await repo.getItems('sleep');

    expect(result, isA<Success<List<AzkarItem>>>());
    final value = (result as Success<List<AzkarItem>>).value;
    expect(value.single.targetCount, 3);
  });

  test('missing bundled asset becomes a FailureResult', () async {
    final repo = repoWith({});

    final result = await repo.getCategories();

    expect(result, isA<FailureResult<List<AzkarCategory>>>());
    final failure = (result as FailureResult<List<AzkarCategory>>).failure;
    expect(failure, isA<UnknownFailure>());
  });

  test('corrupt bundled JSON becomes a FailureResult', () async {
    final repo = repoWith({AppAssets.azkarCategories: 'not json at all'});

    final result = await repo.getItems('sleep');

    expect(result, isA<FailureResult<List<AzkarItem>>>());
  });
}

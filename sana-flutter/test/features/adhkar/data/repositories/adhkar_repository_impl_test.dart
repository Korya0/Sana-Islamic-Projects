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
import 'package:sana/features/adhkar/domain/entities/custom_azkar_data.dart';

import '../../../../helpers/fake_custom_azkar_repository.dart';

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
  AdhkarRepositoryImpl repoWith(
    Map<String, String> files, {
    CustomAzkarData custom = const CustomAzkarData(),
  }) {
    return AdhkarRepositoryImpl(
      BundledAzkarDataSource(bundle: _FakeAssetBundle(files)),
      customRepository: FakeCustomAzkarRepository(saved: custom),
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

  group('custom merge', () {
    const bundledFiles = {
      AppAssets.azkarCategories:
          '[{"key": "sleep", "title": "أذكار النوم", "card_title": "النوم"}]',
    };

    const bundledItems =
        '[{"id": 1, "text": "ذكر أول", "count": 3}, '
        '{"id": 2, "text": "ذكر ثانٍ", "count": 5}, '
        '{"id": 3, "text": "ذكر ثالث", "count": 7}]';

    Map<String, String> filesWithItems() => {
      ...bundledFiles,
      '${AppAssets.azkarDir}sleep.json': bundledItems,
    };

    test('empty custom data reproduces the bundled output', () async {
      final bundled = repoWith(filesWithItems());

      final categories =
          (await bundled.getCategories() as Success<List<AzkarCategory>>).value;
      final items =
          (await bundled.getItems('sleep') as Success<List<AzkarItem>>).value;

      expect(categories.map((c) => c.key), ['sleep']);
      expect(items.map((i) => i.id), [1, 2, 3]);
      expect(items.map((i) => i.targetCount), [3, 5, 7]);
    });

    test('custom categories precede the bundled ones', () async {
      final repo = repoWith(
        bundledFiles,
        custom: const CustomAzkarData(
          customCategories: [
            CustomCategory(
              category: AzkarCategory(
                key: 'custom_1',
                title: 'أذكاري',
                cardTitle: 'أذكاري',
              ),
              items: [AzkarItem(id: 1, text: 'ذكر خاص', targetCount: 4)],
            ),
          ],
        ),
      );

      final categories =
          (await repo.getCategories() as Success<List<AzkarCategory>>).value;

      expect(categories.map((c) => c.key), ['custom_1', 'sleep']);
      expect(categories.first.cardTitle, 'أذكاري');
    });

    test('a custom category serves its own items without a bundled '
        'asset', () async {
      final repo = repoWith(
        const {},
        custom: const CustomAzkarData(
          customCategories: [
            CustomCategory(
              category: AzkarCategory(
                key: 'custom_1',
                title: 'أذكاري',
                cardTitle: 'أذكاري',
              ),
              items: [AzkarItem(id: 1, text: 'ذكر خاص', targetCount: 4)],
            ),
          ],
        ),
      );

      final result = await repo.getItems('custom_1');

      expect(result, isA<Success<List<AzkarItem>>>());
      expect((result as Success<List<AzkarItem>>).value.single.text, 'ذكر خاص');
    });

    test('a target override replaces the bundled target', () async {
      final repo = repoWith(
        filesWithItems(),
        custom: const CustomAzkarData(
          builtInEdits: {
            'sleep': BuiltInEdit(targetOverrides: {2: 100}),
          },
        ),
      );

      final items =
          (await repo.getItems('sleep') as Success<List<AzkarItem>>).value;

      expect(items.map((i) => i.targetCount), [3, 100, 7]);
    });

    test('added items are appended after the bundled ones', () async {
      final repo = repoWith(
        filesWithItems(),
        custom: const CustomAzkarData(
          builtInEdits: {
            'sleep': BuiltInEdit(
              addedItems: [AzkarItem(id: 4, text: 'ذكر مضاف', targetCount: 2)],
            ),
          },
        ),
      );

      final items =
          (await repo.getItems('sleep') as Success<List<AzkarItem>>).value;

      expect(items.map((i) => i.id), [1, 2, 3, 4]);
    });

    test('an explicit order reorders and unlisted items follow', () async {
      final repo = repoWith(
        filesWithItems(),
        custom: const CustomAzkarData(
          builtInEdits: {
            'sleep': BuiltInEdit(orderedIds: [3, 1]),
          },
        ),
      );

      final items =
          (await repo.getItems('sleep') as Success<List<AzkarItem>>).value;

      expect(items.map((i) => i.id), [3, 1, 2]);
    });

    test('an order naming a missing id is ignored for it', () async {
      final repo = repoWith(
        filesWithItems(),
        custom: const CustomAzkarData(
          builtInEdits: {
            'sleep': BuiltInEdit(orderedIds: [99, 2]),
          },
        ),
      );

      final items =
          (await repo.getItems('sleep') as Success<List<AzkarItem>>).value;

      expect(items.map((i) => i.id), [2, 1, 3]);
    });
  });
}

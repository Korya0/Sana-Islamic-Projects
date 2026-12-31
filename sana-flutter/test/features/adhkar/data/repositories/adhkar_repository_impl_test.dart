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
import 'package:sana/features/adhkar/domain/entities/azkar_group.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_shelf.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_surah.dart';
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
  const categoriesJson =
      '{"groups":[{"id":"daily","title":"اليوم والليلة"},'
      '{"id":"sleep","title":"النوم"}],'
      '"categories":['
      '{"id":"cat-001","title":"أذكار الصباح","group":"daily","itemIds":["hisn-001","hisn-002"]},'
      '{"id":"cat-029","title":"أذكار النوم","group":"sleep","itemIds":["hisn-003"]}]}';
  const itemsJson =
      '[{"id":"hisn-001","text":"ذكر أول","count":3},'
      '{"id":"hisn-002","text":"ذكر ثانٍ","count":5},'
      '{"id":"hisn-003","text":"ذكر ثالث","count":7},'
      '{"id":"ruqyah-01","text":"رقية","count":1}]';
  const collectionsJson =
      '{"shelves":[{"id":"ruqyah","title":"الرقية الشرعية","categories":['
      '{"id":"ruqyah-cat-1","title":"رقية من القرآن","itemIds":["ruqyah-01"]}]}]}';
  const quranJson =
      '{"surahs":[{"number":1,"name":"الفاتحة","duas":[{"id":"quran-1-6-7","ayahs":"6-7","text":"ٱهۡدِنَا ٦"}]},'
      '{"number":3,"name":"آل عمران","duas":[{"id":"quran-3-8","ayahs":"8","text":"رَبَّنَا ٨"}]}]}';

  Map<String, String> bundledFiles() => {
    AppAssets.azkarCategories: categoriesJson,
    AppAssets.azkarItems: itemsJson,
    AppAssets.azkarCollections: collectionsJson,
    AppAssets.azkarQuranDuas: quranJson,
  };

  AdhkarRepositoryImpl repoWith(
    Map<String, String> files, {
    CustomAzkarData custom = const CustomAzkarData(),
  }) {
    return AdhkarRepositoryImpl(
      BundledAzkarDataSource(bundle: _FakeAssetBundle(files)),
      customRepository: FakeCustomAzkarRepository(saved: custom),
    );
  }

  test(
    'getCategories returns built-in, collection, and surah categories',
    () async {
      final repo = repoWith(bundledFiles());

      final result = await repo.getCategories();

      expect(result, isA<Success<List<AzkarCategory>>>());
      final value = (result as Success<List<AzkarCategory>>).value;
      expect(value.map((c) => c.key), [
        'cat-001',
        'cat-029',
        'ruqyah-cat-1',
        'quran-1',
        'quran-3',
      ]);
      expect(value.first.kind, AzkarCategoryKind.builtIn);
      expect(value.first.groupId, 'daily');
      expect(value[2].kind, AzkarCategoryKind.collection);
      expect(value[3].kind, AzkarCategoryKind.quran);
      expect(value[3].title, 'سورة الفاتحة');
      expect(value[3].cardTitle, 'الفاتحة');
    },
  );

  test('getGroups returns the bundled groups in order', () async {
    final repo = repoWith(bundledFiles());

    final result = await repo.getGroups();

    final groups = (result as Success<List<AzkarGroup>>).value;
    expect(groups.map((g) => g.id), ['daily', 'sleep']);
    expect(groups.first.title, 'اليوم والليلة');
  });

  test('getShelves returns shelves with collection categories', () async {
    final repo = repoWith(bundledFiles());

    final result = await repo.getShelves();

    final shelves = (result as Success<List<AzkarShelf>>).value;
    expect(shelves.single.id, 'ruqyah');
    expect(shelves.single.title, 'الرقية الشرعية');
    expect(shelves.single.categories.single.key, 'ruqyah-cat-1');
    expect(shelves.single.categories.single.kind, AzkarCategoryKind.collection);
  });

  test('getQuranSurahs returns surah entities', () async {
    final repo = repoWith(bundledFiles());

    final result = await repo.getQuranSurahs();

    final surahs = (result as Success<List<AzkarSurah>>).value;
    expect(surahs.map((s) => s.key), ['quran-1', 'quran-3']);
    expect(surahs.last.name, 'آل عمران');
  });

  test('getItems returns bundled items in the category order', () async {
    final repo = repoWith(bundledFiles());

    final result = await repo.getItems('cat-001');

    final value = (result as Success<List<AzkarItem>>).value;
    expect(value.map((i) => i.id), ['hisn-001', 'hisn-002']);
    expect(value.map((i) => i.targetCount), [3, 5]);
  });

  test('getItems resolves a collection category', () async {
    final repo = repoWith(bundledFiles());

    final result = await repo.getItems('ruqyah-cat-1');

    final value = (result as Success<List<AzkarItem>>).value;
    expect(value.single.id, 'ruqyah-01');
    expect(value.single.text, 'رقية');
  });

  test('getItems resolves a Quran surah category as Quran items', () async {
    final repo = repoWith(bundledFiles());

    final result = await repo.getItems('quran-3');

    final value = (result as Success<List<AzkarItem>>).value;
    expect(value.single.id, 'quran-3-8');
    expect(value.single.targetCount, 1);
    expect(value.single.type, AzkarItemType.quran);
    expect(value.single.surahNumber, 3);
    expect(value.single.surahName, 'آل عمران');
  });

  test('an unknown category becomes a FailureResult', () async {
    final repo = repoWith(bundledFiles());

    final result = await repo.getItems('cat-999');

    expect(result, isA<FailureResult<List<AzkarItem>>>());
  });

  test('missing bundled asset becomes a FailureResult', () async {
    final repo = repoWith({});

    final result = await repo.getCategories();

    expect(result, isA<FailureResult<List<AzkarCategory>>>());
    final failure = (result as FailureResult<List<AzkarCategory>>).failure;
    expect(failure, isA<UnknownFailure>());
  });

  test('corrupt bundled JSON becomes a FailureResult', () async {
    final repo = repoWith({
      ...bundledFiles(),
      AppAssets.azkarItems: 'not json at all',
    });

    final result = await repo.getItems('cat-001');

    expect(result, isA<FailureResult<List<AzkarItem>>>());
  });

  group('custom merge', () {
    test('empty custom data reproduces the bundled output', () async {
      final bundled = repoWith(bundledFiles());

      final categories =
          (await bundled.getCategories() as Success<List<AzkarCategory>>).value;
      final items =
          (await bundled.getItems('cat-001') as Success<List<AzkarItem>>).value;

      expect(categories.map((c) => c.key), [
        'cat-001',
        'cat-029',
        'ruqyah-cat-1',
        'quran-1',
        'quran-3',
      ]);
      expect(items.map((i) => i.id), ['hisn-001', 'hisn-002']);
      expect(items.map((i) => i.targetCount), [3, 5]);
    });

    test('custom categories precede the bundled ones', () async {
      final repo = repoWith(
        bundledFiles(),
        custom: const CustomAzkarData(
          customCategories: [
            CustomCategory(
              category: AzkarCategory(
                key: 'custom_1',
                title: 'أذكاري',
                cardTitle: 'أذكاري',
              ),
              items: [AzkarItem(id: '1', text: 'ذكر خاص', targetCount: 4)],
            ),
          ],
        ),
      );

      final categories =
          (await repo.getCategories() as Success<List<AzkarCategory>>).value;

      expect(categories.first.key, 'custom_1');
      expect(categories.first.cardTitle, 'أذكاري');
      expect(categories.first.kind, AzkarCategoryKind.custom);
      expect(categories[1].key, 'cat-001');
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
                kind: AzkarCategoryKind.custom,
              ),
              items: [AzkarItem(id: '1', text: 'ذكر خاص', targetCount: 4)],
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
        bundledFiles(),
        custom: const CustomAzkarData(
          builtInEdits: {
            'cat-001': BuiltInEdit(targetOverrides: {'hisn-002': 100}),
          },
        ),
      );

      final items =
          (await repo.getItems('cat-001') as Success<List<AzkarItem>>).value;

      expect(items.map((i) => i.targetCount), [3, 100]);
    });

    test('added items are appended after the bundled ones', () async {
      final repo = repoWith(
        bundledFiles(),
        custom: const CustomAzkarData(
          builtInEdits: {
            'cat-001': BuiltInEdit(
              addedItems: [
                AzkarItem(id: '4', text: 'ذكر مضاف', targetCount: 2),
              ],
            ),
          },
        ),
      );

      final items =
          (await repo.getItems('cat-001') as Success<List<AzkarItem>>).value;

      expect(items.map((i) => i.id), ['hisn-001', 'hisn-002', '4']);
    });

    test('an explicit order reorders and unlisted items follow', () async {
      final repo = repoWith(
        bundledFiles(),
        custom: const CustomAzkarData(
          builtInEdits: {
            'cat-001': BuiltInEdit(orderedIds: ['hisn-002', 'hisn-001']),
          },
        ),
      );

      final items =
          (await repo.getItems('cat-001') as Success<List<AzkarItem>>).value;

      expect(items.map((i) => i.id), ['hisn-002', 'hisn-001']);
    });

    test('an order naming a missing id is ignored for it', () async {
      final repo = repoWith(
        bundledFiles(),
        custom: const CustomAzkarData(
          builtInEdits: {
            'cat-001': BuiltInEdit(orderedIds: ['99', 'hisn-002']),
          },
        ),
      );

      final items =
          (await repo.getItems('cat-001') as Success<List<AzkarItem>>).value;

      expect(items.map((i) => i.id), ['hisn-002', 'hisn-001']);
    });

    test('built-in edits apply to Quran surah categories too', () async {
      final repo = repoWith(
        bundledFiles(),
        custom: const CustomAzkarData(
          builtInEdits: {
            'quran-3': BuiltInEdit(targetOverrides: {'quran-3-8': 3}),
          },
        ),
      );

      final items =
          (await repo.getItems('quran-3') as Success<List<AzkarItem>>).value;

      expect(items.single.targetCount, 3);
    });
  });
}

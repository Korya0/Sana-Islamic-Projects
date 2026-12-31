import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter/services.dart' show AssetBundle;
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/constants/app_assets.dart';
import 'package:sana/features/adhkar/data/data_sources/bundled_adhkar_data_source.dart';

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
  const categoriesJson = '''
{
  "groups": [{"id": "daily", "title": "اليوم والليلة"}],
  "categories": [
    {"id": "cat-001", "title": "أذكار الصباح", "group": "daily", "itemIds": ["hisn-001"]}
  ]
}
''';
  const itemsJson = '''
[
  {"id": "hisn-001", "text": "ذكر", "count": 3},
  {"id": "ruqyah-01", "text": "رقية", "count": 1}
]
''';
  const collectionsJson = '''
{
  "shelves": [
    {
      "id": "ruqyah",
      "title": "الرقية الشرعية",
      "categories": [
        {"id": "ruqyah-cat-1", "title": "الرقية من القرآن", "itemIds": ["ruqyah-01"]}
      ]
    }
  ]
}
''';
  const quranJson = '''
{
  "surahs": [
    {
      "number": 1,
      "name": "الفاتحة",
      "duas": [{"id": "quran-1-6-7", "ayahs": "6-7", "text": "ٱهۡدِنَا"}]
    }
  ]
}
''';

  BundledAzkarDataSource sourceWith(Map<String, String> files) {
    return BundledAzkarDataSource(bundle: _FakeAssetBundle(files));
  }

  test('loads groups and categories from the bundled index', () async {
    final source = sourceWith({AppAssets.azkarCategories: categoriesJson});

    final categories = await source.loadCategories();

    expect(categories.groups.single.id, 'daily');
    expect(categories.categories.single.key, 'cat-001');
    expect(categories.categories.single.groupId, 'daily');
    expect(categories.categories.single.itemIds, ['hisn-001']);
  });

  test('loads items from items.json', () async {
    final source = sourceWith({AppAssets.azkarItems: itemsJson});

    final items = await source.loadItems();
    final byId = await source.loadItemsById();

    expect(items, hasLength(2));
    expect(items.first.id, 'hisn-001');
    expect(items.first.targetCount, 3);
    expect(byId['ruqyah-01']!.targetCount, 1);
  });

  test('loads shelves and Quran surahs', () async {
    final source = sourceWith({
      AppAssets.azkarCollections: collectionsJson,
      AppAssets.azkarQuranDuas: quranJson,
    });

    final shelves = await source.loadShelves();
    final surahs = await source.loadQuranSurahs();

    expect(shelves.single.title, 'الرقية الشرعية');
    expect(shelves.single.entries.single.id, 'ruqyah-cat-1');
    expect(surahs.single.number, 1);
    expect(surahs.single.duas.single.id, 'quran-1-6-7');
  });

  test('missing asset throws', () async {
    final source = sourceWith({});

    expect(source.loadCategories(), throwsA(isA<FlutterError>()));
  });

  test('non-object JSON throws a FormatException', () async {
    final source = sourceWith({AppAssets.azkarCategories: '[1, 2]'});

    expect(source.loadCategories(), throwsFormatException);
  });

  test('non-array items JSON throws a FormatException', () async {
    final source = sourceWith({AppAssets.azkarItems: '{"id": "x"}'});

    expect(source.loadItems(), throwsFormatException);
  });
}

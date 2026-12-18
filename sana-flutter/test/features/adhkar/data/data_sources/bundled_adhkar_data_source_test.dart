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
[
  {"key": "morning_evening", "title": "أذكار الصباح والمساء", "card_title": "الصباح والمساء"},
  {"key": "sleep", "title": "أذكار النوم", "card_title": "النوم"}
]
''';
  const itemsJson = '''
[
  {"id": 1, "text": "ذكر", "count": 3, "audio": "audio/azkar/morning-evening_01.mp3"},
  {"id": 2, "text": "ذكر آخر", "count": 1, "description": "فضل"}
]
''';

  BundledAzkarDataSource sourceWith(Map<String, String> files) {
    return BundledAzkarDataSource(bundle: _FakeAssetBundle(files));
  }

  test('loads categories from the bundled index', () async {
    final source = sourceWith({AppAssets.azkarCategories: categoriesJson});

    final categories = await source.loadCategories();

    expect(categories, hasLength(2));
    expect(categories.first.key, 'morning_evening');
    expect(categories.last.cardTitle, 'النوم');
  });

  test('loads items from the per-category file', () async {
    final source = sourceWith({
      '${AppAssets.azkarDir}morning_evening.json': itemsJson,
    });

    final items = await source.loadItems('morning_evening');

    expect(items, hasLength(2));
    expect(items.first.audioAsset, 'assets/audio/azkar/morning-evening_01.mp3');
    expect(items.last.description, 'فضل');
  });

  test('missing asset throws', () async {
    final source = sourceWith({});

    expect(source.loadCategories(), throwsA(isA<FlutterError>()));
  });

  test('non-array JSON throws a FormatException', () async {
    final source = sourceWith({
      AppAssets.azkarCategories: '{"key": "not-a-list"}',
    });

    expect(source.loadCategories(), throwsFormatException);
  });
}

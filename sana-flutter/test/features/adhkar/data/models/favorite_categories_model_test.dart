import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/data/models/favorite_categories_model.dart';
import 'package:sana/features/adhkar/domain/entities/favorite_categories_data.dart';

void main() {
  group('FavoriteCategoriesModel', () {
    test('round-trips through JSON', () {
      const data = FavoriteCategoriesData(keys: ['a', 'b']);

      final json = FavoriteCategoriesModel.fromEntity(data).toJson();

      expect(json, {
        'keys': ['a', 'b'],
      });
      expect(FavoriteCategoriesModel.fromJson(json), data);
    });

    test('missing or mistyped keys field falls back to empty', () {
      expect(FavoriteCategoriesModel.fromJson(const {}).keys, isEmpty);
      expect(
        FavoriteCategoriesModel.fromJson(const {'keys': 'a'}).keys,
        isEmpty,
      );
    });

    test('skips unusable entries and de-duplicates', () {
      final model = FavoriteCategoriesModel.fromJson(const {
        'keys': ['a', 5, '', 'a', 'b', null],
      });

      expect(model.keys, ['a', 'b']);
    });
  });
}

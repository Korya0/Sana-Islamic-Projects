import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/domain/entities/favorite_categories_data.dart';

void main() {
  group('FavoriteCategoriesData', () {
    test('starts empty', () {
      const data = FavoriteCategoriesData();
      expect(data.keys, isEmpty);
      expect(data.contains('morning_evening'), isFalse);
    });

    test('toggling a key adds it and toggling again removes it', () {
      const data = FavoriteCategoriesData();
      final pinned = data.toggled('sleep');
      expect(pinned.contains('sleep'), isTrue);
      expect(pinned.keys, ['sleep']);
      final unpinned = pinned.toggled('sleep');
      expect(unpinned.contains('sleep'), isFalse);
      expect(unpinned.keys, isEmpty);
    });

    test('toggling keeps the existing order', () {
      const data = FavoriteCategoriesData(keys: ['a', 'b']);
      expect(data.toggled('c').keys, ['a', 'b', 'c']);
      expect(data.toggled('a').keys, ['b']);
    });

    test('retaining drops keys that no longer exist', () {
      const data = FavoriteCategoriesData(keys: ['a', 'b', 'c']);
      expect(data.retaining({'c', 'a'}).keys, ['a', 'c']);
    });

    test('equality is by keys', () {
      expect(
        const FavoriteCategoriesData(keys: ['a', 'b']),
        const FavoriteCategoriesData(keys: ['a', 'b']),
      );
      expect(
        const FavoriteCategoriesData(keys: ['a']),
        isNot(const FavoriteCategoriesData(keys: ['a', 'b'])),
      );
    });
  });
}

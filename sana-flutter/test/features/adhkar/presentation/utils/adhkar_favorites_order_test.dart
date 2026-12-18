import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/presentation/utils/adhkar_favorites_order.dart';

const _a = AzkarCategory(key: 'a', title: 'أ', cardTitle: 'أ');
const _b = AzkarCategory(key: 'b', title: 'ب', cardTitle: 'ب');
const _c = AzkarCategory(key: 'c', title: 'ج', cardTitle: 'ج');
const _d = AzkarCategory(key: 'd', title: 'د', cardTitle: 'د');

void main() {
  group('orderCategoriesByFavorites', () {
    test('no favorites keeps the stable order', () {
      expect(orderCategoriesByFavorites(const [_a, _b, _c], {}), [_a, _b, _c]);
    });

    test('favorites move to the front keeping their relative order', () {
      expect(orderCategoriesByFavorites(const [_a, _b, _c, _d], {'d', 'b'}), [
        _b,
        _d,
        _a,
        _c,
      ]);
    });

    test('unknown favorite keys are ignored', () {
      expect(orderCategoriesByFavorites(const [_a, _b], {'ghost', 'b'}), [
        _b,
        _a,
      ]);
    });

    test('unpinning returns a category to its stable position', () {
      expect(orderCategoriesByFavorites(const [_a, _b, _c], {'c'}), [
        _c,
        _a,
        _b,
      ]);
      expect(orderCategoriesByFavorites(const [_a, _b, _c], {}), [_a, _b, _c]);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';

void main() {
  test('category equality covers key, title, and card title', () {
    const a = AzkarCategory(
      key: 'sleep',
      title: 'أذكار النوم',
      cardTitle: 'النوم',
    );
    const b = AzkarCategory(
      key: 'sleep',
      title: 'أذكار النوم',
      cardTitle: 'النوم',
    );
    const c = AzkarCategory(
      key: 'mosque',
      title: 'أذكار النوم',
      cardTitle: 'النوم',
    );

    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(c));
  });

  test('item equality covers the optional description', () {
    const withVirtue = AzkarItem(
      id: 1,
      text: 'ذكر',
      targetCount: 3,
      description: 'فضل',
    );
    const plain = AzkarItem(id: 1, text: 'ذكر', targetCount: 3);

    expect(withVirtue, isNot(plain));
    expect(
      withVirtue,
      const AzkarItem(id: 1, text: 'ذكر', targetCount: 3, description: 'فضل'),
    );
  });
}

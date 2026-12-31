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
      key: 'waking_up',
      title: 'أذكار النوم',
      cardTitle: 'النوم',
    );

    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(c));
  });

  test('item equality covers quran fields', () {
    const quran = AzkarItem(
      id: '14',
      text: 'اللَّهُ لاَ إِلَهَ إِلاَّ هُوَ',
      targetCount: 1,
      type: AzkarItemType.quran,
      prefix: AzkarItemPrefix.istiadha,
      surahNumber: 2,
      ayahEnd: 255,
    );
    const plain = AzkarItem(
      id: '14',
      text: 'اللَّهُ لاَ إِلَهَ إِلاَّ هُوَ',
      targetCount: 1,
    );

    expect(quran, isNot(plain));
    expect(
      quran,
      const AzkarItem(
        id: '14',
        text: 'اللَّهُ لاَ إِلَهَ إِلاَّ هُوَ',
        targetCount: 1,
        type: AzkarItemType.quran,
        prefix: AzkarItemPrefix.istiadha,
        surahNumber: 2,
        ayahEnd: 255,
      ),
    );
  });
}

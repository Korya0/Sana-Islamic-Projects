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

  test('item equality covers optional description and audio', () {
    const withAudio = AzkarItem(
      id: 1,
      text: 'ذكر',
      targetCount: 3,
      description: 'فضل',
      audioAsset: 'assets/audio/azkar/morning-evening_01.mp3',
    );
    const silent = AzkarItem(id: 1, text: 'ذكر', targetCount: 3);

    expect(withAudio, isNot(silent));
    expect(
      withAudio,
      const AzkarItem(
        id: 1,
        text: 'ذكر',
        targetCount: 3,
        description: 'فضل',
        audioAsset: 'assets/audio/azkar/morning-evening_01.mp3',
      ),
    );
  });
}

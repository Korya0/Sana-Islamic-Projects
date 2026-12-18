import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/presentation/utils/adhkar_copy_text.dart';

void main() {
  group('buildAdhkarCopyText', () {
    test('joins title, zikr, and labeled virtue as quoted blocks', () {
      final text = buildAdhkarCopyText(
        categoryTitle: 'أذكار الصباح',
        zikrText: 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ',
        virtueLabel: 'الفضل',
        virtue: 'من قالها حين يصبح كُفي',
      );

      expect(
        text,
        '«أذكار الصباح»\n\n'
        '«أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ»\n\n'
        '«الفضل: من قالها حين يصبح كُفي»',
      );
    });

    test('omits the title block when the title is empty', () {
      final text = buildAdhkarCopyText(
        categoryTitle: '',
        zikrText: 'سبحان الله',
        virtueLabel: 'الفضل',
      );

      expect(text, '«سبحان الله»');
    });

    test('omits the virtue block when the virtue is missing or blank', () {
      expect(
        buildAdhkarCopyText(
          categoryTitle: 'النوم',
          zikrText: 'باسمك اللهم أموت وأحيا',
          virtueLabel: 'الفضل',
          virtue: '   ',
        ),
        '«النوم»\n\n«باسمك اللهم أموت وأحيا»',
      );
    });
  });
}

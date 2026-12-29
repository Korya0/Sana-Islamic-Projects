import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/presentation/utils/adhkar_copy_text.dart';

void main() {
  group('buildAdhkarCopyText', () {
    test('joins title and zikr as quoted blocks', () {
      final text = buildAdhkarCopyText(
        categoryTitle: 'أذكار الصباح',
        zikrText: 'سبحان الله وبحمده',
      );

      expect(text, '«أذكار الصباح»\n\n«سبحان الله وبحمده»');
    });

    test('omits the title block when the title is empty', () {
      final text = buildAdhkarCopyText(
        categoryTitle: '',
        zikrText: 'سبحان الله',
      );

      expect(text, '«سبحان الله»');
    });
  });
}

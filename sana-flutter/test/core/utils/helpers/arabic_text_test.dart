import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/utils/helpers/arabic_text.dart';

void main() {
  group('ArabicText', () {
    test('allowedPattern keeps Arabic letters, diacritics, and spaces', () {
      String filtered(String input) => input
          .split('')
          .where((char) => ArabicText.allowedPattern.hasMatch(char))
          .join();

      expect(filtered('abc سبحان ١٢ الله'), ' سبحان  الله');
      expect(filtered('مُحَمَّد'), 'مُحَمَّد');
    });

    test('normalize collapses whitespace and trims', () {
      expect(ArabicText.normalize('  سبحان   الله \n'), 'سبحان الله');
    });

    test('normalizeForSearch strips diacritics and collapses whitespace', () {
      expect(ArabicText.normalizeForSearch('  الرَّحْمَٰنُ '), 'الرحمن');
      expect(ArabicText.normalizeForSearch('الحيّ  القيوم'), 'الحي القيوم');
      // Maddah and tatweel are not letters either.
      expect(ArabicText.normalizeForSearch('آلـلّٰه'), 'الله');
    });

    test('normalizeForNameMatching matches equivalent hamza spellings', () {
      expect(
        ArabicText.normalizeForNameMatching('الرَّؤُوفُ'),
        ArabicText.normalizeForNameMatching('الرءوف'),
      );
      expect(
        ArabicText.normalizeForNameMatching('إِنَّ اللهَ'),
        ArabicText.normalizeForNameMatching('ان الله'),
      );
    });

    test('letterCount ignores diacritics and punctuation', () {
      expect(ArabicText.letterCount('سُبْحَانَ اللَّهِ!'), 9);
      expect(ArabicText.letterCount('...'), 0);
    });

    test('hasLetters uses the three-letter minimum by default', () {
      expect(ArabicText.hasLetters('سب'), isFalse);
      expect(ArabicText.hasLetters('سبح'), isTrue);
      expect(ArabicText.hasLetters('سب', atLeast: 2), isTrue);
    });

    test('isDuplicate compares normalized text', () {
      expect(ArabicText.isDuplicate(' سبحان  الله ', ['سبحان الله']), isTrue);
      expect(ArabicText.isDuplicate('الحمد لله', ['سبحان الله']), isFalse);
    });
  });
}

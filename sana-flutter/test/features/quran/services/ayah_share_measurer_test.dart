import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/services/share/image_share_constants.dart';
import 'package:sana/features/quran/data/constants/quran_share_keys.dart';
import 'package:sana/features/quran/domain/entities/ayah_share_item.dart';
import 'package:sana/features/quran/services/ayah_share_measurer.dart';

void main() {
  const measurer = AyahShareMeasurer();

  group('AyahShareMeasurer', () {
    test(
      'uses canonical share constants (hafs line height and pixel ratio)',
      () {
        expect(QuranShareKeys.textLineHeight, AppConstants.lh18);
        expect(
          QuranShareKeys.defaultPixelRatio,
          ImageShareConstants.defaultPixelRatio,
        );
        expect(QuranShareKeys.ayahEndOpen, '\uFD3F');
        expect(QuranShareKeys.ayahEndClose, '\uFD3E');
        expect(ImageShareConstants.ayahEndOpen, '\uFD3F');
        expect(ImageShareConstants.ayahEndClose, '\uFD3E');
      },
    );
    test('short ayah fits at maximum readable font size', () {
      const items = [
        AyahShareItem(
          surahNumber: 112,
          surahName: 'الإخلاص',
          ayahNumber: 1,
          ayahUQNumber: 6222,
          text: 'قُلْ هُوَ اللَّهُ أَحَدٌ',
          showBasmalah: true,
        ),
      ];

      final result = measurer.measure(items);
      expect(result.fitsFrame, isTrue);
      expect(result.fontSize, QuranShareKeys.maxFontSize);
    });

    test('very long selection fails frame check without crashing', () {
      final veryLongText = List.filled(
        180,
        'يَا أَيُّهَا الَّذِينَ آمَنُوا',
      ).join(' ');
      final items = [
        AyahShareItem(
          surahNumber: 2,
          surahName: 'البقرة',
          ayahNumber: 282,
          ayahUQNumber: 289,
          text: veryLongText,
        ),
      ];

      final result = measurer.measure(items);
      expect(result.fitsFrame, isFalse);
      expect(result.fontSize, QuranShareKeys.minFontSize);
    });

    test('empty list does not fit frame', () {
      final result = measurer.measure(const []);
      expect(result.fitsFrame, isFalse);
    });
  });
}

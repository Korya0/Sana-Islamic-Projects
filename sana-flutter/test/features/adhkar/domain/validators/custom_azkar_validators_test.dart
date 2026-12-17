import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/validators/custom_azkar_validators.dart';

void main() {
  group('CustomAzkarValidators.validName', () {
    test('accepts a valid Arabic name', () {
      expect(CustomAzkarValidators.validName('أذكار النوم'), isTrue);
      expect(CustomAzkarValidators.validName('سبح'), isTrue);
    });

    test('rejects names with fewer than three Arabic letters', () {
      expect(CustomAzkarValidators.validName('لا'), isFalse);
      expect(CustomAzkarValidators.validName('ا ب'), isFalse);
      expect(CustomAzkarValidators.validName(''), isFalse);
    });

    test('rejects punctuation-only names', () {
      expect(CustomAzkarValidators.validName('...'), isFalse);
      expect(CustomAzkarValidators.validName('***'), isFalse);
    });

    test('accepts a name at the length cap and rejects beyond it', () {
      expect(AdhkarLimits.customCategoryNameMax, 50);
      expect(
        CustomAzkarValidators.validName(
          'ا' * AdhkarLimits.customCategoryNameMax,
        ),
        isTrue,
      );
      expect(
        CustomAzkarValidators.validName(
          'ا' * (AdhkarLimits.customCategoryNameMax + 1),
        ),
        isFalse,
      );
    });

    test('rejects duplicate names differing only by whitespace', () {
      expect(
        CustomAzkarValidators.validName(
          '  أذكار   النوم  ',
          existingNames: ['أذكار النوم'],
        ),
        isFalse,
      );
      expect(
        CustomAzkarValidators.validName(
          'أذكار النوم',
          existingNames: ['  أذكار   النوم  '],
        ),
        isFalse,
      );
    });

    test('accepts a name that differs from existing names', () {
      expect(
        CustomAzkarValidators.validName(
          'أذكار المساء',
          existingNames: ['أذكار النوم'],
        ),
        isTrue,
      );
    });
  });

  group('CustomAzkarValidators.validZikrText', () {
    test('accepts valid zikr text', () {
      expect(CustomAzkarValidators.validZikrText('سبحان الله وبحمده'), isTrue);
      expect(
        CustomAzkarValidators.validZikrText(
          'الحمد لله',
          siblingTexts: ['سبحان الله'],
        ),
        isTrue,
      );
    });

    test('rejects zikr text with fewer than three Arabic letters', () {
      expect(CustomAzkarValidators.validZikrText('لا'), isFalse);
      expect(CustomAzkarValidators.validZikrText('...'), isFalse);
    });

    test('rejects duplicate sibling zikr text modulo whitespace', () {
      expect(
        CustomAzkarValidators.validZikrText(
          'سبحان الله',
          siblingTexts: [' سبحان  الله '],
        ),
        isFalse,
      );
    });

    test('rejects zikr text beyond the 500 character cap', () {
      expect(
        CustomAzkarValidators.validZikrText('ا' * AdhkarLimits.tasbeehTextMax),
        isTrue,
      );
      expect(
        CustomAzkarValidators.validZikrText(
          'ا' * (AdhkarLimits.tasbeehTextMax + 1),
        ),
        isFalse,
      );
    });
  });
}

import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/validators/tasbeeh_validators.dart';

void main() {
  test('normalize collapses whitespace and trims', () {
    expect(TasbeehValidators.normalizeText('  سبحان   الله  '), 'سبحان الله');
  });

  test('at least three Arabic letters are required', () {
    expect(TasbeehValidators.hasEnoughLetters('سبح'), isTrue);
    expect(TasbeehValidators.hasEnoughLetters('لا'), isFalse);
    expect(TasbeehValidators.hasEnoughLetters('...'), isFalse);
    expect(TasbeehValidators.hasEnoughLetters('س ب ح'), isTrue);
  });

  test('text is capped at 500 characters', () {
    expect(TasbeehValidators.fitsMaxLength('ا' * 500), isTrue);
    expect(TasbeehValidators.fitsMaxLength('ا' * 501), isFalse);
  });

  test('duplicates ignore extra whitespace', () {
    expect(
      TasbeehValidators.isDuplicate(' سبحان  الله ', ['سبحان الله']),
      isTrue,
    );
    expect(TasbeehValidators.isDuplicate('الحمد لله', ['سبحان الله']), isFalse);
  });

  test('the target stays within the counted range', () {
    expect(TasbeehValidators.isValidTarget(null), isTrue);
    expect(TasbeehValidators.isValidTarget(1), isTrue);
    expect(TasbeehValidators.isValidTarget(9999), isTrue);
    expect(TasbeehValidators.isValidTarget(10000), isTrue);
    expect(TasbeehValidators.isValidTarget(AdhkarLimits.countCap), isTrue);
    expect(TasbeehValidators.isValidTarget(0), isFalse);
    expect(TasbeehValidators.isValidTarget(-1), isFalse);
    expect(TasbeehValidators.isValidTarget(AdhkarLimits.countCap + 1), isFalse);
    expect(TasbeehValidators.isValidTarget(1000000000), isFalse);
  });

  test('the target input accepts nine digits', () {
    expect(AdhkarLimits.countCap, 999999999);
    expect(TasbeehValidators.targetMaxDigits, 9);
  });
}

import 'package:sana/core/utils/helpers/arabic_text.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';

/// Form rules for tasbeeh items (spec Parts 2 and 5): at least three Arabic
/// letters, at most 500 characters with collapsed whitespace, unique texts,
/// and a target within the counted range. The Arabic text primitives are the
/// shared ones in [ArabicText]; this class only adds the tasbeeh rules.
abstract final class TasbeehValidators {
  static const int minArabicLetters = ArabicText.minLetters;

  /// Characters accepted in tasbeeh texts (see [ArabicText.allowedPattern]).
  static final RegExp allowedTextPattern = ArabicText.allowedPattern;

  /// Longest accepted target input: the shared cap has nine digits.
  static final int targetMaxDigits = '${AdhkarLimits.countCap}'.length;

  /// Collapses runs of whitespace into single spaces and trims the ends.
  static String normalizeText(String text) => ArabicText.normalize(text);

  /// Counts Arabic letters (diacritics and punctuation do not count).
  static int arabicLetters(String text) => ArabicText.letterCount(text);

  static bool hasEnoughLetters(String text) =>
      ArabicText.hasLetters(text, atLeast: minArabicLetters);

  static bool fitsMaxLength(String text) =>
      ArabicText.normalize(text).length <= AdhkarLimits.tasbeehTextMax;

  static bool isDuplicate(String text, Iterable<String> existing) =>
      ArabicText.isDuplicate(text, existing);

  static bool isValidTarget(int? target) =>
      target == null || (target >= 1 && target <= AdhkarLimits.countCap);

  /// True when the text passes every rule.
  static bool isValidText(
    String text, {
    Iterable<String> existing = const [],
  }) => ArabicText.isValidField(
    text,
    maxLength: AdhkarLimits.tasbeehTextMax,
    existing: existing,
  );
}

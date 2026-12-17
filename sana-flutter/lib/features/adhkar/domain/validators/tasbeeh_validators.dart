import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';

/// Form rules for tasbeeh items (spec Parts 2 and 5): at least three Arabic
/// letters, at most 500 characters with collapsed whitespace, unique texts,
/// and a target within the counted range.
abstract final class TasbeehValidators {
  static const int minArabicLetters = 3;

  /// Characters accepted in tasbeeh texts: Arabic letters, diacritics, and
  /// spaces (no Latin letters, no digits).
  static final RegExp allowedTextPattern = RegExp(r'[\u0621-\u0652\s]');

  /// Longest accepted target input: the count cap has four digits.
  static final int targetMaxDigits = '${AdhkarLimits.countCap}'.length;

  /// Collapses runs of whitespace into single spaces and trims the ends.
  static String normalizeText(String text) =>
      text.trim().replaceAll(RegExp(r'\s+'), ' ');

  /// Counts Arabic letters (diacritics and punctuation do not count).
  static int arabicLetters(String text) =>
      RegExp(r'[\u0621-\u063A\u0641-\u064A]')
          .allMatches(normalizeText(text))
          .length;

  static bool hasEnoughLetters(String text) =>
      arabicLetters(text) >= minArabicLetters;

  static bool fitsMaxLength(String text) =>
      normalizeText(text).length <= AdhkarLimits.tasbeehTextMax;

  static bool isDuplicate(String text, Iterable<String> existing) {
    final normalized = normalizeText(text);
    return existing.any((other) => normalizeText(other) == normalized);
  }

  static bool isValidTarget(int? target) =>
      target == null || (target >= 1 && target <= AdhkarLimits.countCap);

  /// True when the text passes every rule.
  static bool isValidText(
    String text, {
    Iterable<String> existing = const [],
  }) =>
      hasEnoughLetters(text) &&
      fitsMaxLength(text) &&
      !isDuplicate(text, existing);
}

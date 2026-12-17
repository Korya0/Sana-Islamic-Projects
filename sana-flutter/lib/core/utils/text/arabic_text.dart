/// Arabic text primitives shared by every feature that accepts Arabic
/// input or stores Arabic content (spec Part 5: text fields need at least
/// three Arabic letters).
abstract final class ArabicText {
  /// Fewest Arabic letters any validated text field accepts.
  static const int minLetters = 3;

  /// Characters accepted in Arabic text input: Arabic letters, diacritics,
  /// and spaces (no Latin letters, no digits).
  static final RegExp allowedPattern = RegExp(r'[\u0621-\u0652\s]');

  /// Collapses runs of whitespace into single spaces and trims the ends.
  static String normalize(String text) =>
      text.trim().replaceAll(RegExp(r'\s+'), ' ');

  /// Counts Arabic letters (diacritics and punctuation do not count).
  static int letterCount(String text) =>
      RegExp(r'[\u0621-\u063A\u0641-\u064A]')
          .allMatches(normalize(text))
          .length;

  static bool hasLetters(String text, {int atLeast = minLetters}) =>
      letterCount(text) >= atLeast;

  /// Whether [text] matches an existing entry after normalization.
  static bool isDuplicate(String text, Iterable<String> existing) {
    final normalized = normalize(text);
    return existing.any((other) => normalize(other) == normalized);
  }
}

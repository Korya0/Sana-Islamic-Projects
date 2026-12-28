/// Arabic text primitives shared by every feature that accepts Arabic
/// input or stores Arabic content (spec Part 5: text fields need at least
/// three Arabic letters).
abstract final class ArabicText {
  /// Fewest Arabic letters any validated text field accepts.
  static const int minLetters = 3;

  /// Characters accepted in Arabic text input: Arabic letters, diacritics,
  /// and spaces (no Latin letters, no digits).
  static final RegExp allowedPattern = RegExp(r'[\u0621-\u0652\s]');

  /// Arabic diacritics (harakat, Quranic marks) and tatweel.
  static final RegExp _diacritics = RegExp(
    r'[\u0640\u064B-\u065F\u0670\u06D6-\u06ED]',
  );
  static final RegExp _hamzaOnAlif = RegExp(r'[أإآٱ]');
  static final RegExp _hamzaOnLetters = RegExp(r'[ؤئ]');

  /// Collapses runs of whitespace into single spaces and trims the ends.
  static String normalize(String text) =>
      text.trim().replaceAll(RegExp(r'\s+'), ' ');

  /// Removes Arabic diacritics, e.g. `الرَّحْمَٰنُ` becomes `الرحمن`.
  static String stripDiacritics(String text) =>
      text.replaceAll(_diacritics, '');

  /// [normalize] plus diacritic removal, for comparing Arabic text that may
  /// be written with or without harakat.
  static String normalizeForSearch(String text) =>
      normalize(stripDiacritics(text));

  /// Normalizes Arabic name spellings for matching equivalent hamza forms.
  static String normalizeForNameMatching(String text) =>
      normalizeForSearch(text)
          .replaceAll(_hamzaOnAlif, 'ا')
          .replaceAll(_hamzaOnLetters, 'ء');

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

  /// The shared form-field rule: at least [minLetters] Arabic letters, at
  /// most [maxLength] normalized characters, and no duplicate in [existing].
  static bool isValidField(
    String text, {
    required int maxLength,
    Iterable<String> existing = const [],
  }) =>
      hasLetters(text) &&
      normalize(text).length <= maxLength &&
      !isDuplicate(text, existing);
}

/// One Quranic-duas surah category (spec-azkary.md Part 3).
class AzkarSurah {
  const AzkarSurah({required this.number, required this.name});

  /// Quran surah number, e.g. 1 for Al-Fatiha.
  final int number;

  /// Surah name as stored in the content, e.g. `الفاتحة`.
  final String name;

  /// Reader category key for this surah, e.g. `quran-1`.
  String get key => keyFor(number);

  /// Full title shown in the reader header and copied text.
  String get title => 'سورة $name';

  /// Reader category key for [number].
  static String keyFor(int number) => '$_keyPrefix$number';

  /// Surah number of [key], or null when [key] is not a surah category key.
  static int? numberFromKey(String key) {
    if (!key.startsWith(_keyPrefix)) return null;
    return int.tryParse(key.substring(_keyPrefix.length));
  }

  static const String _keyPrefix = 'quran-';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AzkarSurah && other.number == number && other.name == name;

  @override
  int get hashCode => Object.hash(number, name);

  @override
  String toString() => 'AzkarSurah(number: $number, name: $name)';
}

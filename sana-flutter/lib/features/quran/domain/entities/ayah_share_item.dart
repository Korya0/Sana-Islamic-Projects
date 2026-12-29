/// Pure domain representation of a single Quran ayah prepared for image sharing.
final class AyahShareItem {
  const AyahShareItem({
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
    required this.ayahUQNumber,
    required this.text,
    this.showBasmalah = false,
  });

  final int surahNumber;
  final String surahName;
  final int ayahNumber;
  final int ayahUQNumber;
  final String text;
  final bool showBasmalah;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AyahShareItem && other.ayahUQNumber == ayahUQNumber;

  @override
  int get hashCode => ayahUQNumber.hashCode;
}

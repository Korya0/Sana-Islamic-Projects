/// Canonical Quranic opening phrases separated from an item's body text.
abstract final class AdhkarQuranText {
  static const String bismillah = 'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ';
  static const String istiadha =
      'أَعُوذُ بِاللَّهِ مِنَ الشَّيطَانِ الرَّجِيمِ';

  /// Fallback surah number used when rendering a basmala without a known surah.
  static const int defaultBasmalaSurahNumber = 1;

  /// Arabic names for surahs referenced by bundled adhkar Quran items.
  /// Quran ayah-end ornament markers.
  static const String ayahEndOpen = '﴿';
  static const String ayahEndClose = '﴾';

  /// Surah banner SVG bundled by quran_library.
  static const String surahBannerAsset =
      'packages/quran_library/assets/svg/surahSvgBanner.svg';

  /// Arabic names for surahs referenced by bundled adhkar Quran items.
  static const Map<int, String> surahNames = {
    2: 'سُورَةُ البَقَرَةِ',
    112: 'سُورَةُ الإِخْلَاصِ',
    113: 'سُورَةُ الفَلَقِ',
    114: 'سُورَةُ النَّاسِ',
  };
}

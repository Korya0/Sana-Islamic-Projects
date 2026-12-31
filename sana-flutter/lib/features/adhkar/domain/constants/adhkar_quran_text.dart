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
    1: 'سُورَةُ الفَاتِحَةِ',
    2: 'سُورَةُ البَقَرَةِ',
    3: 'سُورَةُ آلِ عِمْرَانَ',
    7: 'سُورَةُ الأَعْرَافِ',
    9: 'سُورَةُ التَّوْبَةِ',
    10: 'سُورَةُ يُونُسَ',
    11: 'سُورَةُ هُودٍ',
    12: 'سُورَةُ يُوسُفَ',
    14: 'سُورَةُ إِبْرَاهِيمَ',
    17: 'سُورَةُ الإِسْرَاءِ',
    19: 'سُورَةُ مَرْيَمَ',
    20: 'سُورَةُ طه',
    21: 'سُورَةُ الأَنْبِيَاءِ',
    23: 'سُورَةُ المُؤْمِنُونَ',
    26: 'سُورَةُ الشُّعَرَاءِ',
    27: 'سُورَةُ النَّمْلِ',
    28: 'سُورَةُ القَصَصِ',
    29: 'سُورَةُ العَنْكَبُوتِ',
    40: 'سُورَةُ غَافِرٍ',
    46: 'سُورَةُ الأَحْقَافِ',
    59: 'سُورَةُ الحَشْرِ',
    71: 'سُورَةُ نُوحٍ',
    109: 'سُورَةُ الكَافِرُونَ',
    112: 'سُورَةُ الإِخْلَاصِ',
    113: 'سُورَةُ الفَلَقِ',
    114: 'سُورَةُ النَّاسِ',
  };
}

abstract final class AppAssets {
  AppAssets._();

  static const String assetsRoot = 'assets/';

  // SVGs
  static const String logoLight = '${assetsRoot}svgs/logo_light.svg';
  static const String logoDark = '${assetsRoot}svgs/logo_dark.svg';
  static const String quranBackArrow = '${assetsRoot}svgs/quran_back_arrow.svg';
  static const String kaaba = '${assetsRoot}svgs/kaaba.svg';
  static const String mosque = '${assetsRoot}svgs/mosque.svg';
  static const String teachingPrayer = '${assetsRoot}svgs/teaching_prayer.svg';
  static const String tasbih = '${assetsRoot}svgs/tasbih.svg';
  static const String asmaaAllah = '${assetsRoot}svgs/asmaa-allah.svg';
  static const String prayerRug = '${assetsRoot}svgs/prayer_rug.svg';
  static const String rolledRug = '${assetsRoot}svgs/rolled-rug.svg';
  static const String salahAllahMuhammad =
      '${assetsRoot}svgs/salah_allah_muhammad.svg';

  // Lottie
  static const String qiblaCheckLottie = '${assetsRoot}json/lottie/check.json';

  // Azkar JSON (bundled Azkary content, see docs/modules/features/adhkar/spec-azkary.md)
  static const String azkarDir = '${assetsRoot}json/azkar/';
  static const String azkarCategories = '${azkarDir}categories.json';
  static const String azkarItems = '${azkarDir}items.json';
  static const String azkarCollections = '${azkarDir}collections.json';
  static const String azkarQuranDuas = '${azkarDir}quran_duas.json';

  // Names of Allah JSON
  static const String namesOfAllah =
      '${assetsRoot}json/names_of_allah/asma_allah_alhusna.json';

  // Quran package assets
  static const String quranSurahSvgBanner =
      'packages/quran_library/assets/svg/surahSvgBanner.svg';
}

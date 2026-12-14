abstract final class AppAssets {
  AppAssets._();

  // SVGs
  static const String logoLight = 'assets/svgs/logo_light.svg';
  static const String logoDark = 'assets/svgs/logo_dark.svg';

  // Azkar data
  static const String azkarCategories = 'assets/json/azkar/categories.json';

  static String azkarCategory(String key) => 'assets/json/azkar/$key.json';
}

/// App-level route locations and names, shared by the router and the
/// navigation helpers. Kept out of `app_router.dart` so `core/` helpers can
/// reference them without pulling in the whole router and its features.
abstract final class AppRoutes {
  static const home = '/';
  static const homeName = 'home';

  static const adhkarHome = '/adhkar';
  static const adhkarHomeName = 'adhkarHome';

  static const quran = '/quran';
  static const quranName = 'quran';

  static const settings = '/settings';
  static const settingsName = 'settings';
}

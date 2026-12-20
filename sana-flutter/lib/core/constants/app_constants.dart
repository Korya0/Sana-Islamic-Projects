abstract final class AppConstants {
  AppConstants._();

  // Locale
  static const String defaultLocaleCode = 'ar';

  // Clock math for minutes-since-midnight values
  static const int minutesPerHour = 60;
  static const int hoursPerDay = 24;
  static const int minutesPerDay = hoursPerDay * minutesPerHour;

  // Text scale clamp (applied once at the app root)
  static const double scale80 = 0.8;
  static const double scale200 = 2.0;

  // Line heights
  static const double lh10 = 1;
  static const double lh13 = 1.3;
  static const double lh15 = 1.5;
  static const double lh16 = 1.6;
  static const double lh18 = 1.8;

  // Touch
  static const double tap48 = 48;

  static const double sheet90 = 0.9;
  static const int max1 = 1;
  static const int max2 = 2;
  static const int max3 = 3;
  static const int max5 = 5;
  static const double speed28 = 28;
  static const double blank10 = 0.1;
  static const double p0 = 0;
  static const double p1 = 1;
  static const double half50 = 0.5;

  static const double iconScale85 = 0.85;
  static const double slide06 = 0.06;
  static const double boxRadius50 = 0.5;
  static const double sweep80 = 0.8;
  static const double band50 = 0.5;
  static const double peak100 = 1;
  static const double aspect85 = 0.85;
  static const double aspect55 = 0.55;
  static const double aspect68 = 0.68;
  static const double aspect80 = 0.8;
  static const double pressOpacity06 = 0.6;
  static const double opacity40 = 0.4;
  static const double opacity12 = 0.12;
  static const double skeletonBar72 = 0.72;
  static const double rows25 = 2.5;

  // Adhkar reader dotted progress strip
  static const int adhkarProgressDots = 33;

  // Adhkar home grid
  static const int adhkarGridColumns = 4;
  static const int adhkarSkeletonCells = 6;

  // Saved-tasbeeh sheet: about five and a half items visible
  static const double rows55 = 5.5;

  // Names of Allah search field max length
  static const int namesSearchMaxLength = 40;

  // Names of Allah home grid
  static const int namesGridColumns = 2;
  static const int namesSkeletonCells = 8;

  // Shown only if localization is unavailable (e.g. very first frame)
  static const String errorGenericFallback = 'حدث خطأ ما';
}

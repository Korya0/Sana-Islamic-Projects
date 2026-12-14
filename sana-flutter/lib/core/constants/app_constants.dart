abstract final class AppConstants {
  AppConstants._();

  // Locale
  static const String defaultLocaleCode = 'ar';

  // Text scale clamp (applied once at the app root)
  static const double textScaleMin = 0.8;
  static const double textScaleMax = 2.0;

  // Line heights
  static const double lineHeightCompact = 1;
  static const double lineHeightLabel = 1.3;
  static const double lineHeightDialog = 1.5;
  static const double lineHeightQuran = 1.6;
  static const double lineHeightZikr = 1.8;

  // Touch
  static const double minTapTarget = 48;

  // Shown only if localization is unavailable (e.g. very first frame)
  static const String errorGenericFallback = 'حدث خطأ ما';
}

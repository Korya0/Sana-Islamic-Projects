abstract final class AppSpacing {
  static const double s2 = 2;
  static const double s4 = 4;
  static const double s6 = 6;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s48 = 48;

  // Font sizes
  static const double f10 = 10;
  static const double f11 = 11;
  static const double f12 = 12;
  static const double f13 = 13;
  static const double f14 = 14;
  static const double f16 = 16;
  static const double f20 = 20;
  static const double f24 = 24;
  static const double f28 = 28;
  static const double f32 = 32;
  static const double f48 = 48;

  // Icon sizes
  static const double icon16 = 16;
  static const double icon20 = 20;
  static const double icon24 = 24;
  static const double icon32 = 32;
  static const double icon56 = 56;

  static const double h10 = 10;
  static const double h18 = 18;
  static const double h30 = 30;
  static const double h52 = 52;
  static const double w72 = 72;
  static const double icon40 = 40;
  static const double bw1 = 1;
  static const double bw2 = 2;
  static const double bw4 = 4;

  // Adhkar reading font-size steps (settings range, not sizes)
  static const int adhkarFontSizeStepMin = 0;
  static const int adhkarFontSizeStepMax = 4;
  static const int adhkarFontSizeStepDefault = 2;

  // Adhkar reading font size per settings step (index = step)
  static const List<double> adhkarReadingFontSizes = [f16, f20, f24, f28, f32];

  // Adhkar counter cap (spec Part 5: counts are capped at 9999)
  static const int adhkarCountCap = 9999;
}

abstract final class AppRadius {
  static const double r4 = 4;
  static const double r8 = 8;
  static const double r12 = 12;
  static const double r16 = 16;
  static const double r24 = 24;
}

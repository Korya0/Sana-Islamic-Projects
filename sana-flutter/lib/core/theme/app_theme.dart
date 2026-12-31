import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/widgets/animations/app_shimmer_theme.dart';

import 'app_assets_theme.dart';
import 'app_colors.dart';
import 'colors/app_colors_common.dart';
import 'fonts/app_fonts_family.dart';

abstract final class AppTheme {
  static ThemeData light({
    AppShimmerTheme shimmer = AppShimmerTheme.defaults,
  }) => _build(Brightness.light, AppColors.light, shimmer);

  static ThemeData dark({AppShimmerTheme shimmer = AppShimmerTheme.defaults}) =>
      _build(Brightness.dark, AppColors.dark, shimmer);

  static ThemeData _build(
    Brightness brightness,
    AppColors colors,
    AppShimmerTheme shimmer,
  ) {
    final scheme = ColorScheme.fromSeed(
      seedColor: colors.primary,
      brightness: brightness,
      primary: colors.primary,
      secondary: colors.secondary,
      error: colors.errorText,
      surface: colors.secondaryScaffoldBackgroundColor,
    );
    // The shimmer glow is mode-dependent; resolve it here so widgets never
    // branch on brightness for a color.
    final resolvedShimmer = brightness == Brightness.dark
        ? shimmer.copyWith(color: colors.surfaceSelected)
        : shimmer;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      splashFactory: NoSplash.splashFactory,
      scaffoldBackgroundColor: colors.scaffoldBackgroundColor,
      fontFamily: AppFontsFamily.ui,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.secondaryScaffoldBackgroundColor,
        surfaceTintColor: AppColorsCommon.transparent,
        elevation: AppConstants.zero,
        scrolledUnderElevation: AppConstants.zero,
        centerTitle: true,
        toolbarHeight: kToolbarHeight,
        titleSpacing: AppConstants.zero,
      ),
      extensions: [
        colors,
        resolvedShimmer,
        brightness == Brightness.dark
            ? AppAssetTheme.dark
            : AppAssetTheme.light,
      ],
      // The time picker's selected pieces follow the brand color (gold in
      // dark), matching the app's selected chips.
      timePickerTheme: TimePickerThemeData(
        dialHandColor: colors.borderBrand,
        hourMinuteColor: colors.surfaceSelected,
        hourMinuteTextColor: colors.textBrand,
        dayPeriodColor: colors.primary,
        dayPeriodTextColor: brightness == Brightness.dark
            ? AppColorsCommon.white
            : AppColorsCommon.black,
        entryModeIconColor: colors.textBrand,
      ),
    );
  }
}

extension AppThemeContextX on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;

  AppAssetTheme get assets => Theme.of(this).extension<AppAssetTheme>()!;

  AppShimmerTheme get shimmer => Theme.of(this).extension<AppShimmerTheme>()!;
}

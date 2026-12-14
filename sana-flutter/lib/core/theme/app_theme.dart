import 'package:flutter/material.dart';

import 'app_assets_theme.dart';
import 'app_colors.dart';
import 'fonts/app_fonts_family.dart';

abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light, AppColors.light);

  static ThemeData dark() => _build(Brightness.dark, AppColors.dark);

  static ThemeData _build(Brightness brightness, AppColors colors) {
    final scheme = ColorScheme.fromSeed(
      seedColor: colors.primary,
      brightness: brightness,
      primary: colors.primary,
      secondary: colors.secondary,
      error: colors.errorText,
      surface: colors.secondaryScaffoldBackgroundColor,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.scaffoldBackgroundColor,
      fontFamily: AppFontsFamily.ui,
      extensions: [
        colors,
        brightness == Brightness.dark
            ? AppAssetTheme.dark
            : AppAssetTheme.light,
      ],
    );
  }
}

extension AppThemeContextX on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;

  AppAssetTheme get assets => Theme.of(this).extension<AppAssetTheme>()!;
}

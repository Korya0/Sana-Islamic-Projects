import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_assets.dart';

class AppAssetTheme extends ThemeExtension<AppAssetTheme> {
  const AppAssetTheme({required this.logo});

  final String logo;

  static const light = AppAssetTheme(logo: AppAssets.logoLight);
  static const dark = AppAssetTheme(logo: AppAssets.logoDark);

  @override
  AppAssetTheme copyWith({String? logo}) {
    return AppAssetTheme(logo: logo ?? this.logo);
  }

  @override
  AppAssetTheme lerp(ThemeExtension<AppAssetTheme>? other, double t) {
    if (other is! AppAssetTheme) return this;
    return AppAssetTheme(logo: t < 0.5 ? logo : other.logo);
  }
}

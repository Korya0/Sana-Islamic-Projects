import 'package:flutter/material.dart';

import 'app_colors_common.dart';

abstract final class AppColorsLight {
  static const Color scaffoldBackgroundColor = Color(0xFFF5F6F8);
  static const Color secondaryScaffoldBackgroundColor = Color(0xFFFFFFFF);
  static const Color primary = Color(0xFF2E7D32);
  static const Color secondary = Color(0xFF246B3B);
  static const Color textPrimary = Color(0xFF000000);
  static const Color textSecondary = Color(0xFF667085);
  static const Color textDisabled = Color(0xFFBBBEC3);
  static const Color errorText = AppColorsCommon.errorColor;
  static const Color iconNeutral = Color(0xFF000000);
  static const Color iconPrimary = primary;
  static const Color iconSecondary = Color(0xFF667085);
  static const Color iconDisabled = Color(0xFFBBBEC3);
  static const Color textBrand = primary;
  static const Color iconBrand = primary;
  static const Color surfaceBrand = primary;
  static const Color surfaceBrandSecondary = secondary;
  static const Color surfaceSelected = Color(0xFFEAF6EC);
  static const Color surfaceDisabled = Color(0xFFF0F1F3);
  static const Color borderBrand = primary;
  static const Color dividerColor = Color(0xFFE5E7EB);
  static const Color trackColor = dividerColor;
  static const Color actionPrimary = primary;
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color iconOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnSecondary = Color(0xFFFFFFFF);
}

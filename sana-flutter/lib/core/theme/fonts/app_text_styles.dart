import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';

import 'app_fonts_family.dart';

abstract final class AppTextStyles {
  static const TextStyle _app = TextStyle(fontFamily: AppFontsFamily.ui);

  static TextStyle font16W700Brand(BuildContext context) => _app.copyWith(
    fontSize: AppSpacing.f16,
    fontWeight: UiFontWeight.w700.weight,
    color: context.colors.textBrand,
  );
}

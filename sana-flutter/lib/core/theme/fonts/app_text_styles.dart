import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';

import 'app_fonts_family.dart';

abstract final class AppTextStyles {
  static const TextStyle _app = TextStyle(fontFamily: AppFontsFamily.ui);

  static final TextStyle _quran = TextStyle(
    fontFamily: AppFontsFamily.quran,
    fontWeight: QuranFontWeight.w400.weight,
  );

  static TextStyle font16W700Brand(BuildContext context) => _app.copyWith(
    fontSize: AppSpacing.f16,
    fontWeight: UiFontWeight.w700.weight,
    color: context.colors.textBrand,
  );

  static TextStyle font12W700Error(BuildContext context) => _app.copyWith(
    fontSize: AppSpacing.f12,
    fontWeight: UiFontWeight.w700.weight,
    color: context.colors.errorText,
  );

  static TextStyle font12W500Secondary(BuildContext context) => _app.copyWith(
    fontSize: AppSpacing.f12,
    fontWeight: UiFontWeight.w500.weight,
    color: context.colors.textSecondary,
  );

  static TextStyle font12W700Primary(BuildContext context) => _app.copyWith(
    fontSize: AppSpacing.f12,
    fontWeight: UiFontWeight.w700.weight,
    color: context.colors.textPrimary,
  );

  static TextStyle font12W700PrimaryLabel(BuildContext context) =>
      _app.copyWith(
        fontSize: AppSpacing.f12,
        fontWeight: UiFontWeight.w700.weight,
        height: AppConstants.lh13,
        color: context.colors.textPrimary,
      );

  static TextStyle font12W700Brand(BuildContext context) => _app.copyWith(
    fontSize: AppSpacing.f12,
    fontWeight: UiFontWeight.w700.weight,
    color: context.colors.textBrand,
  );

  static TextStyle font14W500Primary(BuildContext context) => _app.copyWith(
    fontSize: AppSpacing.f14,
    fontWeight: UiFontWeight.w500.weight,
    color: context.colors.textPrimary,
  );

  static TextStyle font16W700Error(BuildContext context) => _app.copyWith(
    fontSize: AppSpacing.f16,
    fontWeight: UiFontWeight.w700.weight,
    color: context.colors.errorText,
  );

  static TextStyle font14W500Secondary(BuildContext context) => _app.copyWith(
    fontSize: AppSpacing.f14,
    fontWeight: UiFontWeight.w500.weight,
    color: context.colors.textSecondary,
  );

  static TextStyle font14W500Error(BuildContext context) => _app.copyWith(
    fontSize: AppSpacing.f14,
    fontWeight: UiFontWeight.w500.weight,
    color: context.colors.errorText,
  );

  static TextStyle font14W700Primary(BuildContext context) => _app.copyWith(
    fontSize: AppSpacing.f14,
    fontWeight: UiFontWeight.w700.weight,
    color: context.colors.textPrimary,
  );

  static TextStyle font14W700Brand(BuildContext context) => _app.copyWith(
    fontSize: AppSpacing.f14,
    fontWeight: UiFontWeight.w700.weight,
    color: context.colors.textBrand,
  );

  /// Zikr reading text; [size] follows the reading font-size settings step.
  static TextStyle fontReadingW700Primary(BuildContext context, double size) =>
      _app.copyWith(
        fontSize: size,
        height: AppConstants.lh18,
        fontWeight: UiFontWeight.w700.weight,
        color: context.colors.textPrimary,
      );

  static TextStyle font14W700Error(BuildContext context) => _app.copyWith(
    fontSize: AppSpacing.f14,
    fontWeight: UiFontWeight.w700.weight,
    color: context.colors.errorText,
  );

  static TextStyle font16W700Primary(BuildContext context) => _app.copyWith(
    fontSize: AppSpacing.f16,
    fontWeight: UiFontWeight.w700.weight,
    color: context.colors.textPrimary,
  );

  static TextStyle font20W700Primary(BuildContext context) => _app.copyWith(
    fontSize: AppSpacing.f20,
    fontWeight: UiFontWeight.w700.weight,
    color: context.colors.textPrimary,
  );

  static TextStyle font24W700Brand(BuildContext context) => _app.copyWith(
    fontSize: AppSpacing.f24,
    fontWeight: UiFontWeight.w700.weight,
    color: context.colors.textBrand,
  );

  static TextStyle font48W800Primary(BuildContext context) => _app.copyWith(
    fontSize: AppSpacing.f48,
    fontWeight: UiFontWeight.w800.weight,
    color: context.colors.textPrimary,
  );

  static TextStyle withOverrides(
    TextStyle style, {
    Color? color,
    double? fontSize,
  }) => style.copyWith(color: color, fontSize: fontSize);

  static TextStyle fontQuran24W400Primary(BuildContext context) =>
      _quran.copyWith(
        fontSize: AppSpacing.f24,
        height: AppConstants.lh16,
        color: context.colors.textPrimary,
      );
}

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

  /// Style for compass cardinal direction labels (N, E, S, W). [color] is
  /// resolved by the painter (brand or neutral); [isNorth] bolds the north
  /// label. No [BuildContext] needed because the color is injected externally.
  static TextStyle font12CardinalLabel({
    required Color color,
    required bool isNorth,
  }) => _app.copyWith(
    fontSize: AppSpacing.f12,
    fontWeight: isNorth ? UiFontWeight.w700.weight : UiFontWeight.w500.weight,
        letterSpacing: AppConstants.cardinalLetterSpacing,
    color: color,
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

  /// Dhikr reading text; [size] follows the reading font-size settings step.
  static TextStyle fontReadingW400Primary(BuildContext context, double size) =>
      _quran.copyWith(
        fontSize: size,
        height: AppConstants.lh18,
        fontWeight: QuranFontWeight.w400.weight,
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

  /// Quran ayah text in the Uthmanic Hafs mushaf font; [size] follows the
  /// reader font-size setting so it scales with the user's preference.
  static TextStyle fontQuranReadingW400Primary(
    BuildContext context,
    double size,
  ) => TextStyle(
    fontFamily: AppFontsFamily.hafs,
    package: AppFontsFamily.quranLibraryPackage,
    fontSize: size,
    height: AppConstants.lh18,
    fontWeight: QuranFontWeight.w400.weight,
    color: context.colors.textPrimary,
  );

  /// Isti'adha line shown above a Quran ayah in the reader.
  static TextStyle fontQuran16W400Secondary(BuildContext context) => TextStyle(
    fontFamily: AppFontsFamily.hafs,
    package: AppFontsFamily.quranLibraryPackage,
    fontSize: AppSpacing.f16,
    height: AppConstants.lh16,
    fontWeight: QuranFontWeight.w400.weight,
    color: context.colors.textSecondary,
  );

  /// Quranic share-card text measured and rendered at [fontSize] on a fixed
  /// logical canvas. Uses the Uthmanic Hafs font to match the reader.
  static TextStyle quranShareText({
    required double fontSize,
    required double height,
    Color? color,
  }) => TextStyle(
    fontFamily: AppFontsFamily.hafs,
    package: AppFontsFamily.quranLibraryPackage,
    fontSize: fontSize,
    height: height,
    fontWeight: QuranFontWeight.w400.weight,
    color: color,
  );

  /// Surah banner title inside the fixed-canvas Quran share card.
  static TextStyle quranShareSurahTitle(
    BuildContext context, {
    required double fontSize,
    required Color color,
  }) => font20W700Primary(context).copyWith(fontSize: fontSize, color: color);

  /// Ornamental surah-name glyph (renders a surah number as calligraphy) for
  /// share cards / banners. Uses `quran_library`'s `surahName` font matching
  /// `SurahHeaderWidget` inside the package.
  static TextStyle quranShareSurahName({
    required double fontSize,
    required Color color,
  }) => TextStyle(
    inherit: false,
    fontFamily: AppFontsFamily.surahName,
    package: AppFontsFamily.quranLibraryPackage,
    fontFamilyFallback: const [AppFontsFamily.surahName],
    fontSize: fontSize,
    height: AppConstants.lh13,
    color: color,
  );
}

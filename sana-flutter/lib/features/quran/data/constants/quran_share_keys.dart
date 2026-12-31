import 'package:flutter/painting.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/services/share/image_share_constants.dart';
import 'package:sana/core/theme/colors/colors_dark.dart';
import 'package:sana/core/theme/colors/colors_light.dart';
import 'package:sana/core/utils/helpers/arabic_text.dart';

/// Constants, asset paths, MIME types, Mushaf colors, and layout bounds for
/// single-image Quran ayah sharing.
abstract final class QuranShareKeys {
  QuranShareKeys._();

  // Authentic package SVG banner (tinted with app brand color in both themes).
  static const String surahBanner =
      'packages/quran_library/assets/svg/surahSvgBanner.svg';

  // Export format metadata.
  static const String pngMimeType = 'image/png';
  static const String pngExtension = '.png';
  static const double defaultPixelRatio = ImageShareConstants.defaultPixelRatio;

  // Canonical Mushaf rules for Basmalah display.
  static const int firstAyahNumber = 1;
  static const int surahNumberFatihah = 1;
  static const int surahNumberTawbah = 9;

  /// Shows Basmalah directly after the surah banner before the selected ayah(s)
  /// (excluding At-Tawbah, and avoiding duplication when Al-Fatihah ayah 1 is
  /// itself the first selected ayah).
  static bool hasBasmalah({
    required int surahNumber,
    required int ayahNumber,
  }) =>
      surahNumber != surahNumberTawbah &&
      !(surahNumber == surahNumberFatihah && ayahNumber == firstAyahNumber);

  // Canonical Mushaf background/text palette matching `packages/quran_library`,
  // paired with Sana's theme brand colors for the surah banner and Basmalah.
  static const Color lightBackground = AppColorsLight.scaffoldBackgroundColor;
  static const Color darkBackground = AppColorsDark.scaffoldBackgroundColor;
  static const Color lightText = AppColorsLight.textPrimary;
  static const Color darkText = AppColorsDark.textPrimary;
  static const Color lightBannerColor = AppColorsLight.iconBrand;
  static const Color darkBannerColor = AppColorsDark.iconBrand;

  // Social-media friendly logical canvas width (1080px); height fits content
  // tightly with no wasted space, capped at standard 9:16 story height (1920px).
  static const double cardWidth = 1080;
  static const double maxCardHeight = 1920;
  static const double horizontalPadding = 72;
  static const double verticalPadding = 64;
  static const double textBottomClearance = 36;
  static const double surahHeaderHeight = 108;
  static const double bannerPaddingOffset = 12;
  static const double basmalahTopGap = 24;
  static const double basmalahBottomGap = 32;
  static const double basmalahHeight = 76;
  static const double basmalahFontSize = 44;
  static const double basmalahVerticalPadding = 0;
  static const double surahTitleFontSize = 80;
  static const double groupGap = 40;
  static const double textLineHeight = AppConstants.lh18;

  // Readable Quranic font bounds (logical card pixels).
  static const double maxFontSize = 60;
  static const double minFontSize = 30;
  static const double fontStep = 2;

  // Bottom sheet preview cap.
  static const double previewMaxHeight = 400;

  // Ayah delimiter ornaments.
  static const String ayahEndOpen = ImageShareConstants.ayahEndOpen;
  static const String ayahEndClose = ImageShareConstants.ayahEndClose;

  /// Formats a list of ayah texts with bare Arabic-Indic ayah numbers so the
  /// Uthmanic Hafs font renders its native Mushaf ayah-end rosette without
  /// redundant wrapping brackets.
  static String formatAyahRun(Iterable<(String text, int number)> entries) =>
      entries
          .map((e) => '${e.$1} ${ArabicText.toArabicIndicDigits(e.$2)}')
          .join(' ');
}

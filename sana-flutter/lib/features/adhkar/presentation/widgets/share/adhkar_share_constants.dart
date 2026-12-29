import 'package:flutter/painting.dart';

import 'package:sana/core/services/share/image_share_constants.dart';
import 'package:sana/core/theme/colors/colors_dark.dart';
import 'package:sana/core/theme/colors/colors_light.dart';
import 'package:sana/core/utils/text/arabic_text.dart';

/// Constants and palette for Adhkar/Tasbih share-image cards.
abstract final class AdhkarShareConstants {
  AdhkarShareConstants._();

  // Card canvas (matches the shared image-share bounds).
  static const double cardWidth = 1080;
  static const double maxCardHeight = 1920;
  static const double horizontalPadding = 72;
  static const double verticalPadding = 64;

  // Regular / Tasbih card frame.
  static const double frameRadius = 28;
  static const double frameBorderWidth = 2;
  static const double framePaddingHorizontal = 40;
  static const double framePaddingVertical = 40;
  static const double ornamentHeight = 2;
  static const double ornamentWidth = 160;
  static const double ornamentGap = 24;
  static const double textLineHeight = 1.8;
  static const double textBottomClearance = 24;

  // Quranic card layout.
  static const double surahHeaderHeight = 108;
  static const double basmalahTopGap = 24;
  static const double basmalahBottomGap = 32;
  static const double basmalahHeight = 76;
  static const double basmalahFontSize = 44;
  static const double basmalahVerticalPadding = 0;
  static const double surahTitleFontSize = 80;
  static const double quranTextBottomClearance = 36;

  // Mushaf palette (Quranic card).
  static const Color lightBackground = Color(0xFFFAF7F3);
  static const Color darkBackground = Color(0xFF1E1E1E);
  static const Color lightText = Color(0xFF000000);
  static const Color darkText = Color(0xFFFFFFFF);
  static const Color lightBannerColor = AppColorsLight.iconBrand;
  static const Color darkBannerColor = AppColorsDark.iconBrand;

  // Regular / Tasbih card palette.
  static const Color lightCardBackground = Color(0xFFF8FAF8);
  static const Color darkCardBackground = Color(0xFF1A1C1A);
  static const Color lightFrameColor = AppColorsLight.iconBrand;
  static const Color darkFrameColor = AppColorsDark.iconBrand;
  static const Color lightTextColor = AppColorsLight.textPrimary;
  static const Color darkTextColor = AppColorsDark.textPrimary;

  static const String ayahEndOpen = ImageShareConstants.ayahEndOpen;
  static const String ayahEndClose = ImageShareConstants.ayahEndClose;

  /// Formats Quranic ayah text with a bare Arabic-Indic end number so the
  /// Uthmanic Hafs font renders its native Mushaf rosette without brackets.
  static String formatAyahText(String text, int? ayahEnd) {
    final cleaned = ArabicText.stripAyahBrackets(text);
    if (ayahEnd == null) return cleaned;
    return '$cleaned ${ArabicText.toArabicIndicDigits(ayahEnd)}';
  }
}

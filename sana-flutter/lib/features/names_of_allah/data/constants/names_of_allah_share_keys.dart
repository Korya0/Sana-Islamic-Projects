import 'package:flutter/painting.dart';

import 'package:sana/core/services/share/image_share_constants.dart';
import 'package:sana/core/theme/colors/colors_dark.dart';
import 'package:sana/core/theme/colors/colors_light.dart';

/// Layout bounds and theme colors for the Names of Allah share-image card.
abstract final class NamesOfAllahShareKeys {
  NamesOfAllahShareKeys._();

  static const double cardWidth = ImageShareConstants.cardWidth;
  static const double maxCardHeight = ImageShareConstants.maxCardHeight;
  static const double horizontalPadding = ImageShareConstants.horizontalPadding;
  static const double verticalPadding = ImageShareConstants.verticalPadding;
  static const double maxFontSize = ImageShareConstants.maxFontSize;
  static const double minFontSize = ImageShareConstants.minFontSize;
  static const double fontStep = ImageShareConstants.fontStep;

  static const String filePrefix = 'name_of_allah';

  // Decorative accent.
  static const double accentWidth = 120;
  static const double accentHeight = 4;
  static const double accentRadius = 2;

  // Vertical rhythm.
  static const double afterAccentGap = 32;
  static const double afterNameGap = 16;
  static const double afterMeaningGap = 24;
  static const double evidenceGap = 16;
  static const double bannerToTextGap = 8;
  static const double textBottomClearance = 6;

  // Banner.
  static const double bannerHeight = 108;
  static const double bannerTitleFontSize = 80;

  // Typography.
  static const double nameFontSize = 72;
  static const double meaningFontSize = 32;
  static const double nameLineHeight = 1.4;
  static const double meaningLineHeight = 1.5;

  static const Color lightBackground = AppColorsLight.scaffoldBackgroundColor;
  static const Color darkBackground = AppColorsDark.scaffoldBackgroundColor;
  static const Color lightText = AppColorsLight.textPrimary;
  static const Color darkText = AppColorsDark.textPrimary;
  static const Color lightSecondaryText = AppColorsLight.textSecondary;
  static const Color darkSecondaryText = AppColorsDark.textSecondary;
  static const Color lightAccent = AppColorsLight.iconBrand;
  static const Color darkAccent = AppColorsDark.iconBrand;
  static const Color lightBanner = AppColorsLight.iconBrand;
  static const Color darkBanner = AppColorsDark.iconBrand;
}

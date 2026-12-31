import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_assets.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_svg_icon.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_category_slugs.dart';

/// Category IDs (from bundled JSON) for categories that need distinct icons.
const String kMorningCategoryId = 'cat-001';
const String kEveningCategoryId = 'cat-002';
const String kWakingUpCategoryId = 'cat-003';
const String kAfterPrayerCategoryId = 'cat-027';
const String kSleepCategoryId = 'cat-029';
const String kIstiftahCategoryId = 'cat-018';

/// Builds the icon for a bundled or custom adhkar category/section.
Widget adhkarCategoryIconWidget(
  String key, {
  required double size,
  Color? color,
  String? title,
}) {
  // Bundled category slugs / IDs.
  if (key == AdhkarCategorySlugs.morning || key == kMorningCategoryId) {
    return Icon(AppIcons.morning, size: size, color: color);
  }
  if (key == AdhkarCategorySlugs.evening || key == kEveningCategoryId) {
    return Icon(AppIcons.evening, size: size, color: color);
  }
  if (key == AdhkarCategorySlugs.afterPrayer || key == kAfterPrayerCategoryId) {
    return AppSvgIcon(AppAssets.teachingPrayer, size: size, color: color);
  }
  if (key == AdhkarCategorySlugs.sleep || key == kSleepCategoryId) {
    return Icon(AppIcons.sleep, size: size, color: color);
  }
  if (key == AdhkarCategorySlugs.wakingUp || key == kWakingUpCategoryId) {
    return Icon(AppIcons.wakingUp, size: size, color: color);
  }

  // Known built-in category ids with special icons.
  if (key == kIstiftahCategoryId) {
    // دعاء الاستفتاح
    return AppSvgIcon(AppAssets.rolledRug, size: size, color: color);
  }

  // Section / shelf / special keys.
  if (key == 'duas' || key == 'jami_dua') {
    return Icon(AppIcons.listCheck, size: size, color: color);
  }
  if (key == 'hisn_muslim') {
    return AppSvgIcon(AppAssets.mosque, size: size, color: color);
  }
  if (key == 'ruqyah') {
    return AppSvgIcon(AppAssets.kaaba, size: size, color: color);
  }
  if (key == 'family') {
    return AppSvgIcon(AppAssets.rolledRug, size: size, color: color);
  }
  if (key == 'quran_duas' || key.startsWith('quran-')) {
    return AppSvgIcon(AppAssets.quranBackArrow, size: size, color: color);
  }

  return AppSvgIcon(AppAssets.tasbih, size: size, color: color);
}

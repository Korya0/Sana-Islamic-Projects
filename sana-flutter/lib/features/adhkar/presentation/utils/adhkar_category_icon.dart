import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_assets.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_svg_icon.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_category_ids.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_category_slugs.dart';

/// Builds the icon for a bundled or custom adhkar category/section.
Widget adhkarCategoryIconWidget(
  String key, {
  required double size,
  Color? color,
  String? title,
}) {
  // Bundled category slugs / IDs.
  if (key == AdhkarCategorySlugs.morning || key == AdhkarCategoryIds.morning) {
    return Icon(AppIcons.morning, size: size, color: color);
  }
  if (key == AdhkarCategorySlugs.evening || key == AdhkarCategoryIds.evening) {
    return Icon(AppIcons.evening, size: size, color: color);
  }
  if (key == AdhkarCategorySlugs.afterPrayer ||
      key == AdhkarCategoryIds.afterPrayer) {
    return AppSvgIcon(AppAssets.teachingPrayer, size: size, color: color);
  }
  if (key == AdhkarCategorySlugs.sleep || key == AdhkarCategoryIds.sleep) {
    return Icon(AppIcons.sleep, size: size, color: color);
  }
  if (key == AdhkarCategorySlugs.wakingUp ||
      key == AdhkarCategoryIds.wakingUp) {
    return Icon(AppIcons.wakingUp, size: size, color: color);
  }

  // Known built-in category ids with special icons.
  if (key == AdhkarCategoryIds.istiftah) {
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

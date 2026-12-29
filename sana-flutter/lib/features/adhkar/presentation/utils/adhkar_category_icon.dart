import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_assets.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_svg_icon.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_category_slugs.dart';

/// Builds the icon for a bundled or custom adhkar category card.
Widget adhkarCategoryIconWidget(
  String key, {
  required double size,
  Color? color,
}) => switch (key) {
  AdhkarCategorySlugs.morning => Icon(
    AppIcons.morning,
    size: size,
    color: color,
  ),
  AdhkarCategorySlugs.evening => Icon(
    AppIcons.evening,
    size: size,
    color: color,
  ),
  AdhkarCategorySlugs.afterPrayer => AppSvgIcon(
    AppAssets.teachingPrayer,
    size: size,
    color: color,
  ),
  AdhkarCategorySlugs.sleep => Icon(AppIcons.sleep, size: size, color: color),
  AdhkarCategorySlugs.wakingUp => Icon(
    AppIcons.wakingUp,
    size: size,
    color: color,
  ),
  _ => AppSvgIcon(AppAssets.tasbih, size: size, color: color),
};

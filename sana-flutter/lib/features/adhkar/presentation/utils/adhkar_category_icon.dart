import 'package:flutter/material.dart';

import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_category_slugs.dart';

/// Plain icon for a bundled category slug (home grid cards).
IconData adhkarCategoryIcon(String key) => switch (key) {
  AdhkarCategorySlugs.morningEvening => AppIcons.morning,
  AdhkarCategorySlugs.afterPrayer => AppIcons.afterPrayer,
  AdhkarCategorySlugs.sleep => AppIcons.sleep,
  AdhkarCategorySlugs.wakingUp => AppIcons.wakingUp,
  AdhkarCategorySlugs.mosque => AppIcons.mosque,
  AdhkarCategorySlugs.clothes => AppIcons.clothes,
  AdhkarCategorySlugs.prayerSupplications => AppIcons.openingSupplication,
  _ => AppIcons.customCategory,
};

import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_assets.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_svg_icon.dart';

class BottomNavTabConfig {
  const BottomNavTabConfig({
    required this.labelBuilder,
    required this.iconBuilder,
  });

  final String Function(BuildContext context) labelBuilder;
  final Widget Function(Color color) iconBuilder;
}

List<BottomNavTabConfig> mainBottomNavTabs(BuildContext context) => [
  BottomNavTabConfig(
    labelBuilder: (context) => context.l10n.homeTab,
    iconBuilder: (color) =>
        Icon(AppIcons.home, size: AppSpacing.icon24, color: color),
  ),
  BottomNavTabConfig(
    labelBuilder: (context) => context.l10n.adhkarSectionTitle,
    iconBuilder: (color) =>
        AppSvgIcon(AppAssets.tasbih, size: AppSpacing.icon24, color: color),
  ),
  BottomNavTabConfig(
    labelBuilder: (context) => context.l10n.settingsTitle,
    iconBuilder: (color) =>
        Icon(AppIcons.settings, size: AppSpacing.icon24, color: color),
  ),
];

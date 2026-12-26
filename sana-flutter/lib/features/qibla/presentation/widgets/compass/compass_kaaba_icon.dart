import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_assets.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/app_svg_icon.dart';
import 'package:sana/features/qibla/presentation/constants/qibla_ui_constants.dart';

class CompassKaabaIcon extends StatelessWidget {
  const CompassKaabaIcon({super.key});

  @override
  Widget build(BuildContext context) {
    final color = context.colors.iconBrand;

    return Container(
      width: QiblaUiConstants.kaabaBadgeSize,
      height: QiblaUiConstants.kaabaBadgeSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.colors.secondaryScaffoldBackgroundColor,
        border: Border.all(color: color, width: AppSpacing.bw2),
      ),
      child: Center(
        child: AppSvgIcon(
          AppAssets.kaaba,
          size: AppSpacing.icon24,
          color: color,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_assets.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/app_svg_icon.dart';
import 'package:sana/features/qibla/presentation/constants/qibla_ui_constants.dart';

class CompassKaabaIcon extends StatelessWidget {
  const CompassKaabaIcon({this.isHighlighted = false, super.key});

  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.iconBrand;

    return Container(
      width: QiblaUiConstants.kaabaBadgeSize,
      height: QiblaUiConstants.kaabaBadgeSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.colors.secondaryScaffoldBackgroundColor,
        border: Border.all(
          color: color,
          width: isHighlighted ? AppSpacing.bw2 : AppSpacing.bw1_5,
        ),
        boxShadow: isHighlighted
            ? [
                BoxShadow(
                  color: color.withValues(
                    alpha: QiblaUiConstants.haloInnerOpacity,
                  ),
                  blurRadius: QiblaUiConstants.badgeShadowBlurRadius,
                  spreadRadius: QiblaUiConstants.badgeShadowSpreadRadius,
                ),
              ]
            : null,
      ),
      child: Center(
        child: AppSvgIcon(
          AppAssets.kaaba,
          size: AppSpacing.icon20,
          color: color,
        ),
      ),
    );
  }
}

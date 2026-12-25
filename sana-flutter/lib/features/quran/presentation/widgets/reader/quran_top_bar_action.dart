import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/controls/app_icon_label_button.dart';

/// Action item rendered inside the Quran reader's custom top bar.
class QuranTopBarAction extends StatelessWidget {
  const QuranTopBarAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconWidget,
    this.width,
    this.iconSize,
    this.iconColor,
    this.labelColor,
    this.labelFontSize,
  }) : assert((icon == null) != (iconWidget == null));

  final IconData? icon;
  final Widget? iconWidget;
  final String label;
  final VoidCallback onPressed;
  final double? width;
  final double? iconSize;
  final Color? iconColor;
  final Color? labelColor;
  final double? labelFontSize;

  @override
  Widget build(BuildContext context) {
    final desiredWidth = width ?? AppSpacing.w52;
    final resolvedWidth = math.max(desiredWidth, AppSpacing.tap48);
    return ConstrainedBox(
      constraints: BoxConstraints.tightFor(width: resolvedWidth),
      child: AppIconLabelButton(
        icon: icon,
        iconWidget: iconWidget,
        label: label,
        iconColor: iconColor ?? context.colors.iconPrimary,
        labelColor: labelColor,
        labelFontSize: labelFontSize,
        iconSize: iconSize,
        minWidth: resolvedWidth,
        isFilled: false,
        onPressed: onPressed,
      ),
    );
  }
}

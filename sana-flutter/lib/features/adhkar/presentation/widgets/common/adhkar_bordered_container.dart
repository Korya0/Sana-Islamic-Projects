import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';

/// Outlined container shared by the adhkar pill, tiles, chips, and preview
/// boxes: a 1px divider-colored border (or [borderColor]) around [child]
/// at [borderRadius], with optional [backgroundColor].
class AdhkarBorderedContainer extends StatelessWidget {
  const AdhkarBorderedContainer({
    required this.borderRadius,
    required this.padding,
    required this.child,
    this.backgroundColor,
    this.borderColor,
    this.alignment,
    this.constraints,
    super.key,
  });

  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final Widget child;
  final Color? backgroundColor;
  final Color? borderColor;
  final AlignmentGeometry? alignment;
  final BoxConstraints? constraints;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: constraints,
      alignment: alignment,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          width: AppSpacing.bw1,
          color: borderColor ?? context.colors.dividerColor,
        ),
      ),
      child: child,
    );
  }
}

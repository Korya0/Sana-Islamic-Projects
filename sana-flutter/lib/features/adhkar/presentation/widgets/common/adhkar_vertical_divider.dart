import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';

/// The 1px vertical divider used inside adhkar pills, stat rows, and grid
/// cells. A null [height] stretches to the parent's height.
class AdhkarVerticalDivider extends StatelessWidget {
  const AdhkarVerticalDivider({
    this.height,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  final double? height;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: SizedBox(
        width: AppSpacing.bw1,
        height: height,
        child: ColoredBox(color: context.colors.dividerColor),
      ),
    );
  }
}

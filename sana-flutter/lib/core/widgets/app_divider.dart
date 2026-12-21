import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';

class AppDivider extends StatelessWidget {
  const AppDivider({super.key, this.indent, this.endIndent});

  final double? indent;
  final double? endIndent;

  @override
  Widget build(BuildContext context) {
    return Divider(
      color: context.colors.dividerColor,
      height: AppSpacing.bw1,
      thickness: AppSpacing.bw1,
      indent: indent,
      endIndent: endIndent,
    );
  }
}

/// The 1px vertical counterpart, for rows and grid separators. A null
/// [height] stretches to the parent's height when that height is bounded.
class AppVerticalDivider extends StatelessWidget {
  const AppVerticalDivider({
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

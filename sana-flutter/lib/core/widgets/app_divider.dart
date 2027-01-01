import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';

class AppDivider extends StatelessWidget {
  const AppDivider({super.key, this.indent, this.endIndent})
    : _vertical = false,
      height = null,
      padding = EdgeInsets.zero;

  /// The 1px vertical counterpart, for rows and grid separators. A null
  /// [height] stretches to the parent's height when that height is bounded.
  const AppDivider.vertical({
    super.key,
    this.height,
    this.padding = EdgeInsets.zero,
  }) : _vertical = true,
       indent = null,
       endIndent = null;

  final bool _vertical;
  final double? indent;
  final double? endIndent;
  final double? height;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.dividerColor;
    if (_vertical) {
      return Padding(
        padding: padding,
        child: SizedBox(
          width: AppSpacing.bw1,
          height: height,
          child: ColoredBox(color: color),
        ),
      );
    }

    return Divider(
      color: color,
      height: AppSpacing.bw1,
      thickness: AppSpacing.bw1,
      indent: indent,
      endIndent: endIndent,
    );
  }
}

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
      height: AppSpacing.borderWidth,
      thickness: AppSpacing.borderWidth,
      indent: indent,
      endIndent: endIndent,
    );
  }
}

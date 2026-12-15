import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';

class AppCircleProgress extends StatelessWidget {
  const AppCircleProgress({
    super.key,
    this.size = AppSpacing.s24,
    this.color,
    this.strokeWidth = AppSpacing.bw2,
  });

  final double size;
  final Color? color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(color: color, strokeWidth: strokeWidth),
    );
  }
}

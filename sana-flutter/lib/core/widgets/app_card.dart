import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';

/// The app's standard card surface: a rounded panel with an inner 1px
/// border frame and clipped, padded content (mirrors the old app's inset
/// card). Reuse it wherever a card is needed instead of restyling a
/// container per feature.
class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.s12),
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final outerRadius = BorderRadius.circular(AppRadius.r16);
    final innerRadius = BorderRadius.circular(AppRadius.r16 - AppSpacing.s4);
    return Container(
      decoration: BoxDecoration(
        color: context.colors.secondaryScaffoldBackgroundColor,
        borderRadius: outerRadius,
      ),
      child: Container(
        margin: const EdgeInsets.all(AppSpacing.s4),
        decoration: BoxDecoration(
          borderRadius: innerRadius,
          border: Border.all(
            width: AppSpacing.bw1,
            color: context.colors.dividerColor,
          ),
        ),
        child: ClipRRect(
          borderRadius: innerRadius,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';

/// The app's single skeleton entry point (see ui.md): bones the real
/// [child] widget tree with a shimmer while keeping its exact layout.
///
/// Features render the real widget with fake data inside this instead of
/// hand-building a parallel skeleton tree.
class AppSkeleton extends StatelessWidget {
  const AppSkeleton({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final shimmer = context.shimmer;
    final colors = context.colors;
    return Skeletonizer(
      effect: context.shouldReduceMotion
          ? SolidColorEffect(color: colors.textDisabled)
          : ShimmerEffect(
              baseColor: colors.textDisabled.withValues(
                alpha: AppConstants.skeletonBaseAlpha45,
              ),
              highlightColor: shimmer.color.withValues(alpha: shimmer.peakAlpha),
              duration: shimmer.duration,
            ),
      child: child,
    );
  }
}

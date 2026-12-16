import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/animations/app_shimmer_theme.dart';

/// The app's single skeleton entry point (see ui.md): bones the real
/// [child] widget tree with a shimmer while keeping its exact layout.
///
/// Features render the real widget with fake data inside this instead of
/// hand-building a parallel skeleton tree.
class AppSkeleton extends StatelessWidget {
  const AppSkeleton({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final shimmer =
        Theme.of(context).extension<AppShimmerTheme>() ??
        AppShimmerTheme.defaults;
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Skeletonizer(
      enabled: enabled,
      effect: MediaQuery.disableAnimationsOf(context)
          ? SolidColorEffect(color: colors.textDisabled)
          : ShimmerEffect(
              baseColor: colors.textDisabled,
              highlightColor: isDark ? colors.surfaceSelected : shimmer.color,
              duration: shimmer.duration,
            ),
      child: child,
    );
  }
}

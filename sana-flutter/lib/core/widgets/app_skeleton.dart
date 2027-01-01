import 'dart:async';

import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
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

/// Delays [skeleton] until [loading] has lasted longer than [delay], so a
/// very fast load never flashes loading bones (spec Part 3: the custom azkar
/// list avoids a skeleton for very fast loads). Shows [child] whenever
/// [loading] is false, and nothing during the first [delay].
class AppDelayedSkeleton extends StatefulWidget {
  const AppDelayedSkeleton({
    required this.loading,
    required this.skeleton,
    required this.child,
    this.delay = AppDurations.ms300,
    super.key,
  });

  final bool loading;
  final Widget skeleton;
  final Widget child;
  final Duration delay;

  @override
  State<AppDelayedSkeleton> createState() => _AppDelayedSkeletonState();
}

class _AppDelayedSkeletonState extends State<AppDelayedSkeleton> {
  Timer? _timer;
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(AppDelayedSkeleton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.loading == widget.loading &&
        oldWidget.delay == widget.delay) {
      return;
    }
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    _revealed = false;
    if (!widget.loading) return;
    _timer = Timer(widget.delay, () {
      if (mounted && widget.loading) setState(() => _revealed = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.loading) return widget.child;
    return _revealed ? widget.skeleton : const SizedBox.shrink();
  }
}

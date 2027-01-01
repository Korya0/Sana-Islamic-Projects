import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';

/// Fades [child] to [opacity], skipped under reduce motion.
class AppAnimatedOpacity extends StatelessWidget {
  const AppAnimatedOpacity({
    required this.opacity,
    required this.child,
    this.duration = AppDurations.ms180,
    super.key,
  });

  final double opacity;
  final Duration duration;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: opacity,
      duration: context.shouldReduceMotion ? Duration.zero : duration,
      child: child,
    );
  }
}

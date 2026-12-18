import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_curves.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';

/// Tweens a double to [value] whenever it changes and rebuilds [builder]
/// with the animated value; skipped under reduce motion.
class AppAnimatedValue extends StatelessWidget {
  const AppAnimatedValue({
    required this.value,
    required this.builder,
    this.duration = AppDurations.ms200,
    this.curve = AppCurves.easeOutCubic,
    super.key,
  });

  final double value;
  final Widget Function(BuildContext context, double value) builder;
  final Duration duration;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value),
      duration: context.shouldReduceMotion ? Duration.zero : duration,
      curve: curve,
      builder: (context, animated, _) => builder(context, animated),
    );
  }
}

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/animations/app_animated_value.dart';
import 'package:sana/core/widgets/animations/app_cross_fade.dart';

/// Circular counter for the reader pill: shows the remaining repetitions in
/// a progress ring, or a check when the item is complete.
class AdhkarCounterRing extends StatelessWidget {
  const AdhkarCounterRing({
    required this.count,
    required this.target,
    this.dimension = AppSpacing.icon40,
    super.key,
  });

  final int count;
  final int target;
  final double dimension;

  @override
  Widget build(BuildContext context) {
    final isComplete = target > 0 && count >= target;
    final remaining = (target - count).clamp(0, AppSpacing.adhkarCountCap);
    final progress = target <= 0 ? 0.0 : (count / target).clamp(0.0, 1.0);
    return SizedBox.square(
      dimension: dimension,
      child: AppAnimatedValue(
        value: progress,
        builder: (context, value) => CustomPaint(
          painter: _RingPainter(
            progress: value,
            trackColor: context.colors.dividerColor,
            progressColor: context.colors.iconNeutral,
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s6),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: AppCrossFade(
                  child: isComplete
                      ? Icon(
                          AppIcons.check,
                          key: const ValueKey('adhkar_counter_done'),
                          size: AppSpacing.icon16,
                          color: context.colors.iconNeutral,
                        )
                      : Text(
                          '$remaining',
                          key: ValueKey<int>(remaining),
                          style: AppTextStyles.font14W700Primary(context),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - AppSpacing.bw2;
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSpacing.bw2
      ..color = trackColor;
    canvas.drawCircle(center, radius, track);
    if (progress <= 0) return;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSpacing.bw2
      ..strokeCap = StrokeCap.round
      ..color = progressColor;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.progressColor != progressColor;
}

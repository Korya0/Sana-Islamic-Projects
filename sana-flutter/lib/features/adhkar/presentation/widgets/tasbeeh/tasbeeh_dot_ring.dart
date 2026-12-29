import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/animations/app_animated_value.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/counter_fraction_text.dart';

/// 33-dot circular gauge for the tasbeeh home card (spec Part 2): dots fill
/// by progress and the ascending `current / target` (or `current / ∞`) shows
/// inside; free counting wraps only the gauge progress at 1000.
class TasbeehDotRing extends StatelessWidget {
  const TasbeehDotRing({
    required this.count,
    this.targetCount,
    this.dimension = AppSpacing.icon56,
    super.key,
  });

  final int count;
  final int? targetCount;
  final double dimension;

  /// Progress toward the target, or the free-mode wrap at 1000.
  double get progress {
    final target = targetCount;
    if (target != null && target > 0) return (count / target).clamp(0.0, 1.0);
    return (count % AdhkarLimits.tasbeehGaugeWrap) /
        AdhkarLimits.tasbeehGaugeWrap;
  }

  int get filledDots => (progress * AppConstants.adhkarProgressDots).round();

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: dimension,
      child: AppAnimatedValue(
        value: progress,
        duration: AppDurations.ms200,
        builder: (context, value) => Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size.square(dimension),
              painter: _DotRingPainter(
                filled: value * AppConstants.adhkarProgressDots,
                total: AppConstants.adhkarProgressDots,
                filledColor: context.colors.primary,
                emptyColor: context.colors.trackColor,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: CounterFractionText(
                  currentCount: count,
                  targetCount: targetCount,
                  currentStyle: AppTextStyles.font14W700Brand(context),
                  secondaryStyle: AppTextStyles.font12W500Secondary(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DotRingPainter extends CustomPainter {
  const _DotRingPainter({
    required this.filled,
    required this.total,
    required this.filledColor,
    required this.emptyColor,
  });

  final double filled;
  final int total;
  final Color filledColor;
  final Color emptyColor;

  // Share of each angular slot the dot fills.
  static const double _dotSlotFraction = 0.3;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final dotRadius = math.max(
      AppSpacing.bw1,
      2 * math.pi * radius / total * _dotSlotFraction,
    );
    final paint = Paint();
    for (var i = 0; i < total; i++) {
      final angle = -math.pi / 2 + i * 2 * math.pi / total;
      final offset =
          center +
          Offset(math.cos(angle), math.sin(angle)) * (radius - dotRadius);
      paint.color =
          Color.lerp(emptyColor, filledColor, (filled - i).clamp(0.0, 1.0)) ??
          emptyColor;
      canvas.drawCircle(offset, dotRadius, paint);
    }
  }

  @override
  bool shouldRepaint(_DotRingPainter oldDelegate) =>
      oldDelegate.filled != filled ||
      oldDelegate.total != total ||
      oldDelegate.filledColor != filledColor ||
      oldDelegate.emptyColor != emptyColor;
}

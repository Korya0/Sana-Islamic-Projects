import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/animations/app_animated_value.dart';
import 'package:sana/core/widgets/animations/app_cross_fade.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/counter_fraction_text.dart';

/// Circular counter for the reader pill and the tasbeeh screen: ascending
/// progress (`current / target`, or `current / ∞` when free) inside a
/// progress ring without the background fingerprint icon.
class AdhkarCounterRing extends StatelessWidget {
  const AdhkarCounterRing({
    required this.count,
    required this.target,
    this.dimension = AppSpacing.icon56,
    super.key,
  });

  final int count;

  /// Repetitions target, or null for free counting.
  final int? target;
  final double dimension;

  /// Whether a targeted item has reached its target.
  bool get isComplete {
    final targetCount = target;
    return targetCount != null && targetCount > 0 && count >= targetCount;
  }

  /// Whether a targeted item has counted past its target.
  bool get isAboveTarget {
    final targetCount = target;
    return targetCount != null && targetCount > 0 && count > targetCount;
  }

  /// Ring fill: progress toward the target, or the free-mode wrap at 1,000.
  double get progress {
    final targetCount = target;
    if (targetCount == null) {
      return (count % AdhkarLimits.tasbeehGaugeWrap) /
          AdhkarLimits.tasbeehGaugeWrap;
    }
    return targetCount <= 0 ? 0.0 : (count / targetCount).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final ringProgress = progress;
    return SizedBox.square(
      dimension: dimension,
      child: AppAnimatedValue(
        value: ringProgress,
        builder: (context, value) => CustomPaint(
          painter: _RingPainter(
            progress: value,
            trackColor: context.colors.dividerColor,
            progressColor: isComplete
                ? context.colors.primary
                : context.colors.iconNeutral,
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(AppSpacing.s8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: AppCrossFade(
                  child: _RingContent(
                    count: count,
                    target: target,
                    isComplete: isComplete,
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

class _RingContent extends StatelessWidget {
  const _RingContent({
    required this.count,
    required this.target,
    required this.isComplete,
  });

  final int count;
  final int? target;
  final bool isComplete;

  @override
  Widget build(BuildContext context) {
    final fraction = CounterFractionText(
      currentCount: count,
      targetCount: target,
      currentStyle: AppTextStyles.font24W700Brand(context),
      secondaryStyle: AppTextStyles.font14W500Secondary(context),
    );
    if (isComplete) {
      return Stack(
        key: const ValueKey('adhkar_counter_complete'),
        alignment: Alignment.center,
        children: [
          Opacity(
            opacity: AppConstants.opacity40,
            child: Icon(
              AppIcons.checkCircle,
              key: const ValueKey('adhkar_counter_done'),
              size: AppSpacing.icon32,
              color: context.colors.iconPrimary,
            ),
          ),
          fraction,
        ],
      );
    }
    return KeyedSubtree(key: ValueKey<int>(count), child: fraction);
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
      ..strokeWidth = AppSpacing.bw4
      ..color = trackColor;
    canvas.drawCircle(center, radius, track);
    if (progress <= 0) return;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSpacing.bw4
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

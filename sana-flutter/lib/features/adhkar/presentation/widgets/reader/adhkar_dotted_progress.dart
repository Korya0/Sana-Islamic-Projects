import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/animations/app_animated_value.dart';

/// Dotted strip above the reader card (spec Part 1): dots light up by the
/// fraction of completed azkar.
class AdhkarDottedProgress extends StatelessWidget {
  const AdhkarDottedProgress({required this.progress, super.key});

  /// Completed fraction, 0 to 1.
  final double progress;

  @override
  Widget build(BuildContext context) {
    return AppAnimatedValue(
      value: progress.clamp(0.0, 1.0),
      duration: AppDurations.ms400,
      builder: (context, value) {
        final litDots = value * AppConstants.adhkarProgressDots;
        return Row(
          children: [
            for (
              var index = 0;
              index < AppConstants.adhkarProgressDots;
              index++
            )
              Expanded(
                child: Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color.lerp(
                        context.colors.trackColor,
                        context.colors.primary,
                        (litDots - index).clamp(0.0, 1.0),
                      ),
                    ),
                    child: const SizedBox.square(dimension: AppSpacing.s6),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

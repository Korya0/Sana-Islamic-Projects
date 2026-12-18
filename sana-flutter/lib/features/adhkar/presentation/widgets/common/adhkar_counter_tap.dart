import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_counter_ring.dart';

/// Tappable counter ring shared by the reading and tasbeeh counters: a
/// 48+ tap area around the ring with its remaining-count semantics.
class AdhkarCounterTap extends StatelessWidget {
  const AdhkarCounterTap({
    required this.count,
    required this.target,
    required this.onPressed,
    this.dimension = AppSpacing.icon64,
    super.key,
  });

  final int count;
  final int target;
  final VoidCallback? onPressed;
  final double dimension;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.adhkarCounterHint,
      value: context.l10n.adhkarRemainingCount(
        (target - count).clamp(0, AdhkarLimits.countCap),
        target,
      ),
      child: AppPressable(
        onPressed: onPressed,
        child: SizedBox.square(
          dimension: dimension,
          child: Center(
            child: AdhkarCounterRing(
              count: count,
              target: target,
              dimension: dimension,
            ),
          ),
        ),
      ),
    );
  }
}

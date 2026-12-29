import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/utils/formatters/app_number_formatter.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_counter_ring.dart';

/// Tappable counter capsule shared by the reading and tasbeeh counters: a
/// 48+ tap area around the counter whose semantics expose the full
/// un-abbreviated ascending values (`current` of `target`, or free `current`).
class AdhkarCounterTap extends StatelessWidget {
  const AdhkarCounterTap({
    required this.count,
    required this.target,
    required this.onPressed,
    this.dimension = AppSpacing.icon64,
    super.key,
  });

  final int count;

  /// Repetitions target, or null for free counting.
  final int? target;
  final VoidCallback? onPressed;
  final double dimension;

  @override
  Widget build(BuildContext context) {
    final targetCount = target;
    final semanticsValue = targetCount == null
        ? AppNumberFormatter.full(count)
        : '${AppNumberFormatter.full(count)} / ${AppNumberFormatter.full(targetCount)}';
    return Semantics(
      label: context.l10n.adhkarCounterHint,
      value: semanticsValue,
      child: AppPressable(
        onPressed: onPressed,
        child: SizedBox.square(
          dimension: dimension,
          child: Center(
            // The visual counter is hidden from screen readers; the
            // semantics above carry the full un-abbreviated values.
            child: ExcludeSemantics(
              child: AdhkarCounterRing(
                count: count,
                target: targetCount,
                dimension: dimension,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

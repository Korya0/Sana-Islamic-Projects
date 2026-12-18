import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_button.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_tap.dart';

/// Counter bar shared by the reading and tasbeeh screens (spec Parts 1/2):
/// the free circular counter at the start side and one outlined pill with
/// decrement, reset, and the screen's extra actions.
class AdhkarCounterBar extends StatelessWidget {
  const AdhkarCounterBar({
    required this.count,
    required this.target,
    required this.onIncrement,
    required this.onDecrement,
    required this.onReset,
    this.incrementEnabled,
    this.actions = const [],
    super.key,
  });

  final int count;
  final int target;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onReset;

  /// Whether the ring accepts another tap. Null derives it from the display
  /// target (`count < target`), which is right for the reader; tasbeeh
  /// passes its own rule because a tap at the target restarts the cycle
  /// and free counting runs to the count cap, past the gauge wrap.
  final bool? incrementEnabled;

  /// Extra 48x48 actions shown after a divider inside the pill (copy,
  /// audio, edit, delete...).
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final canAdjust = count > 0;
    final canIncrement = incrementEnabled ?? count < target;
    return Row(
      children: [
        AdhkarCounterTap(
          key: const ValueKey('adhkar_counter_tap'),
          count: count,
          target: target,
          onPressed: canIncrement ? onIncrement : null,
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s8,
            vertical: AppSpacing.s4,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.r24),
            border: Border.all(
              width: AppSpacing.bw1,
              color: context.colors.dividerColor,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AdhkarCounterButton(
                key: const ValueKey('adhkar_decrement'),
                icon: AppIcons.minus,
                label: context.l10n.adhkarDecrementOne,
                onPressed: canAdjust ? onDecrement : null,
              ),
              AdhkarCounterButton(
                key: const ValueKey('adhkar_reset'),
                icon: AppIcons.refresh,
                label: context.l10n.adhkarResetCounter,
                onPressed: canAdjust ? onReset : null,
              ),
              if (actions.isNotEmpty) ...[
                // Separates counting from the screen's own actions without
                // touching the pill's border.
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s4,
                  ),
                  child: SizedBox(
                    width: AppSpacing.bw1,
                    height: AppSpacing.icon24,
                    child: ColoredBox(color: context.colors.dividerColor),
                  ),
                ),
                ...actions,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

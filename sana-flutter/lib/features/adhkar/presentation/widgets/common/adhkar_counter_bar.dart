import 'dart:async';

import 'package:flutter/material.dart';

import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_button.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_tap.dart';

/// Counter bar shared by the reading and tasbeeh screens (spec Parts 1/2):
/// the free circular counter at the start side and one outlined pill with
/// decrement, reset, and the screen's extra actions. Reset asks for
/// confirmation first (spec Part 3); decrement stays immediate.
class AdhkarCounterBar extends StatelessWidget {
  const AdhkarCounterBar({
    required this.count,
    required this.target,
    required this.onIncrement,
    required this.onDecrement,
    required this.onReset,
    required this.resetMessage,
    this.incrementEnabled,
    this.actions = const [],
    super.key,
  });

  final int count;

  /// Repetitions target, or null for free counting.
  final int? target;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onReset;

  /// Screen-specific confirmation text: the reader has no daily stats, the
  /// tasbeeh does.
  final String resetMessage;

  /// Whether the ring accepts another tap. Null derives it from the shared
  /// count cap, which is right for the reader: a completed item keeps
  /// counting above its target until the cap. Tasbeeh passes its own rule
  /// because a tap at the target restarts the cycle.
  final bool? incrementEnabled;

  /// Extra 48x48 actions shown after a divider inside the pill (copy,
  /// audio, edit, delete...).
  final List<Widget> actions;

  /// Spec Part 3: reset always confirms first; X/outside/cancel keep the
  /// counter unchanged.
  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await AppDialog.show(
      context,
      title: context.l10n.adhkarResetCounterTitle,
      content: Text(
        resetMessage,
        style: AppTextStyles.font14W500Secondary(context),
      ),
      primaryLabel: context.l10n.adhkarResetCounterConfirm,
      onPrimaryPressed: () => context.pop(true),
      closeTooltip: context.l10n.close,
    );
    if (confirmed == true && context.mounted) onReset();
  }

  @override
  Widget build(BuildContext context) {
    final canAdjust = count > 0;
    final canIncrement = incrementEnabled ?? count < AdhkarLimits.countCap;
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
                onPressed: canAdjust
                    ? () => unawaited(_confirmReset(context))
                    : null,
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

import 'dart:async';

import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_button.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_tap.dart';

/// One extra action in an [AdhkarCounterBar] (copy, audio, edit, delete...).
/// The bar builds its button, so every action in the row shares one size and
/// one glyph alignment.
class AdhkarCounterAction {
  const AdhkarCounterAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isDanger = false,
    this.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool isDanger;
  final Key? key;
}

/// Counter bar shared by the reading and tasbeeh screens (spec Parts 1/2):
/// the free circular counter at the start side and one row of decrement,
/// reset, and the screen's extra actions. Reset asks for confirmation first
/// (spec Part 3); decrement stays immediate.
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

  /// Extra actions shown next to the counter controls (copy, audio, edit,
  /// delete...).
  final List<AdhkarCounterAction> actions;

  /// Spec Part 3: reset always confirms first; X/outside/cancel keep the
  /// counter unchanged.
  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await AppDialog.showConfirm(
      context,
      title: context.l10n.adhkarResetCounterTitle,
      message: resetMessage,
      confirmLabel: context.l10n.adhkarResetCounterConfirm,
      closeTooltip: context.l10n.close,
      isDestructive: true,
    );
    if (confirmed && context.mounted) onReset();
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
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AdhkarCounterButton(
              key: const ValueKey('adhkar_decrement'),
              icon: AppIcons.minus,
              label: context.l10n.adhkarDecrementOne,
              size: AppSpacing.icon20,
              iconAlignment: AlignmentDirectional.centerEnd,
              onPressed: canAdjust ? onDecrement : null,
            ),
            AdhkarCounterButton(
              key: const ValueKey('adhkar_reset'),
              icon: AppIcons.refresh,
              label: context.l10n.adhkarResetCounter,
              size: AppSpacing.icon20,
              iconAlignment: AlignmentDirectional.centerEnd,
              onPressed: canAdjust
                  ? () => unawaited(_confirmReset(context))
                  : null,
            ),
            for (final action in actions)
              AdhkarCounterButton(
                key: action.key,
                icon: action.icon,
                label: action.label,
                isDanger: action.isDanger,
                iconAlignment: AlignmentDirectional.centerEnd,
                onPressed: action.onPressed,
              ),
          ],
        ),
      ],
    );
  }
}

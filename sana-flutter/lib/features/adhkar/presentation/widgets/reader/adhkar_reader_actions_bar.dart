import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_counter_ring.dart';

/// Bottom bar of the reader (spec Part 1): the free circular counter at the
/// start side and one outlined pill holding decrement, reset, copy, and the
/// per-item audio control.
class AdhkarReaderActionsBar extends StatelessWidget {
  const AdhkarReaderActionsBar({
    required this.count,
    required this.target,
    required this.onIncrement,
    required this.onDecrement,
    required this.onReset,
    this.hasAudio = false,
    this.isPlaying = false,
    this.onCopyPressed,
    this.onPlaybackPressed,
    super.key,
  });

  final int count;
  final int target;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onReset;
  final bool hasAudio;
  final bool isPlaying;
  final VoidCallback? onCopyPressed;
  final VoidCallback? onPlaybackPressed;

  @override
  Widget build(BuildContext context) {
    final canAdjust = count > 0;
    final canIncrement = count < target;
    return Row(
      children: [
        Semantics(
          label: context.l10n.adhkarCounterHint,
          value: context.l10n.adhkarRemainingCount(
            (target - count).clamp(0, AdhkarLimits.countCap),
            target,
          ),
          child: AppPressable(
            key: const ValueKey('adhkar_counter_tap'),
            onPressed: canIncrement ? onIncrement : null,
            child: SizedBox.square(
              dimension: AppSpacing.icon64,
              child: Center(
                child: AdhkarCounterRing(
                  count: count,
                  target: target,
                  dimension: AppSpacing.icon64,
                ),
              ),
            ),
          ),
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
              _AdjustButton(
                key: const ValueKey('adhkar_decrement'),
                icon: AppIcons.minus,
                label: context.l10n.adhkarDecrementOne,
                onPressed: canAdjust ? onDecrement : null,
              ),
              _AdjustButton(
                key: const ValueKey('adhkar_reset'),
                icon: AppIcons.refresh,
                label: context.l10n.adhkarResetCounter,
                onPressed: canAdjust ? onReset : null,
              ),
              // Separates counting from the copy/audio actions without
              // touching the pill's border.
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
                child: SizedBox(
                  width: AppSpacing.bw1,
                  height: AppSpacing.icon24,
                  child: ColoredBox(color: context.colors.dividerColor),
                ),
              ),
              _AdjustButton(
                key: const ValueKey('adhkar_copy_chip'),
                icon: AppIcons.copy,
                label: context.l10n.adhkarCopy,
                size: AppSpacing.icon20,
                onPressed: onCopyPressed,
              ),
              if (hasAudio)
                _AdjustButton(
                  key: const ValueKey('adhkar_playback_chip'),
                  icon: isPlaying ? AppIcons.pause : AppIcons.play,
                  label: isPlaying
                      ? context.l10n.adhkarPauseAudio
                      : context.l10n.adhkarPlayAudio,
                  size: AppSpacing.icon20,
                  onPressed: onPlaybackPressed,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AdjustButton extends StatelessWidget {
  const _AdjustButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.size = AppSpacing.icon24,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: AppPressable(
        onPressed: onPressed,
        child: SizedBox.square(
          dimension: AppConstants.tap48,
          child: Icon(
            icon,
            size: size,
            color: onPressed == null
                ? context.colors.iconDisabled
                : context.colors.iconNeutral,
          ),
        ),
      ),
    );
  }
}

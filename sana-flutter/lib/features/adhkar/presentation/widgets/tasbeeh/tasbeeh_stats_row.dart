import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_number_text.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_progress.dart';

/// Today, best day, and streak above the tasbeeh card (spec Part 2).
/// Each value stays compact on screen while screen readers get the full
/// un-abbreviated number.
class TasbeehStatsRow extends StatelessWidget {
  const TasbeehStatsRow({required this.progress, super.key});

  final TasbeehProgress progress;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Flexible(
          child: _StatCell(
            key: const ValueKey('tasbeeh_stat_today'),
            value: progress.todayCount,
            label: context.l10n.tasbeehStatsToday,
          ),
        ),
        const _StatDivider(),
        Flexible(
          child: _StatCell(
            key: const ValueKey('tasbeeh_stat_best'),
            value: progress.bestDayCount,
            label: context.l10n.tasbeehStatsBestDay,
          ),
        ),
        const _StatDivider(),
        Flexible(
          child: _StatCell(
            key: const ValueKey('tasbeeh_stat_streak'),
            value: progress.streakDays,
            label: context.l10n.tasbeehStatsStreak,
          ),
        ),
      ],
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.value, required this.label, super.key});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            label,
            maxLines: AppConstants.max1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTextStyles.font12W500Secondary(context),
          ),
        ),
        const SizedBox(width: AppSpacing.s4),
        Flexible(
          child: AppNumberText(
            value,
            style: AppTextStyles.font14W700Brand(context),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.s4),
      child: SizedBox(
        width: AppSpacing.bw1,
        height: AppSpacing.s24,
        child: ColoredBox(color: context.colors.dividerColor),
      ),
    );
  }
}

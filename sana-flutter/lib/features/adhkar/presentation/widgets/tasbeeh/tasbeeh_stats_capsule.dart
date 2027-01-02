import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_progress.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/app_number_text.dart';

/// Sleek single-row inline stats capsule:
/// `[icon] اليوم 142 | [icon] أيام متتالية 7 | [icon] أفضل يوم 330`.
class TasbeehStatsCapsule extends StatelessWidget {
  const TasbeehStatsCapsule({required this.progress, super.key});

  final TasbeehProgress progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.s8,
        vertical: AppSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: colors.secondaryScaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.r24),
        border: Border.all(color: colors.dividerColor, width: AppSpacing.bw1),
      ),
      child: Row(
        children: [
          Expanded(
            child: _CapsuleCell(
              key: const ValueKey('tasbeeh_stat_today'),
              icon: AppIcons.calendarToday,
              iconColor: colors.primary,
              label: context.l10n.tasbeehStatsToday,
              value: progress.todayCount,
            ),
          ),
          const _CapsuleDivider(),
          Expanded(
            child: _CapsuleCell(
              key: const ValueKey('tasbeeh_stat_streak'),
              icon: AppIcons.flame,
              iconColor: colors.primary,
              label: context.l10n.tasbeehStatsStreak,
              value: progress.streakDays,
            ),
          ),
          const _CapsuleDivider(),
          Expanded(
            child: _CapsuleCell(
              key: const ValueKey('tasbeeh_stat_best'),
              icon: AppIcons.award,
              iconColor: colors.primary,
              label: context.l10n.tasbeehStatsBestDay,
              value: progress.bestDayCount,
            ),
          ),
        ],
      ),
    );
  }
}

class _CapsuleDivider extends StatelessWidget {
  const _CapsuleDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSpacing.bw1,
      height: AppSpacing.s32,
      margin: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.s8),
      color: context.colors.dividerColor,
    );
  }
}

class _CapsuleCell extends StatelessWidget {
  const _CapsuleCell({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    super.key,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: AppSpacing.icon13, color: iconColor),
            const AppGap.horizontal(AppSpacing.s4),
            Flexible(
              child: Text(
                label,
                maxLines: AppConstants.max2,
                textAlign: TextAlign.center,
                style: AppTextStyles.font12W500Secondary(context),
              ),
            ),
          ],
        ),
        const AppGap(AppSpacing.s2),
        AppNumberText(
          value,
          textAlign: TextAlign.center,
          style: AppTextStyles.font12W700Primary(context),
        ),
      ],
    );
  }
}

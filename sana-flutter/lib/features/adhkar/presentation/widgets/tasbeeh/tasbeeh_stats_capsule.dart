import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_number_text.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_progress.dart';

/// Sleek single-row inline stats capsule matching the approved Tasbeeh mockup:
/// `[icon] اليوم 142 | [icon] أيام متتالية 7 | [icon] أفضل يوم 330`.
class TasbeehStatsCapsule extends StatelessWidget {
  const TasbeehStatsCapsule({required this.progress, super.key});

  final TasbeehProgress progress;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = context.colors;
    final iconColor = isDark ? const Color(0xFFD9B24C) : colors.primary;

    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF141416).withValues(alpha: 0.88)
            : colors.secondaryScaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.r24),
        border: Border.all(
          color: isDark ? const Color(0xFF3A362B) : colors.dividerColor,
          width: AppSpacing.bw1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: _CapsuleCell(
              key: const ValueKey('tasbeeh_stat_today'),
              icon: Icons.calendar_today_rounded,
              iconColor: iconColor,
              label: context.l10n.tasbeehStatsToday,
              value: progress.todayCount,
            ),
          ),
          _CapsuleDivider(isDark: isDark),
          Flexible(
            child: _CapsuleCell(
              key: const ValueKey('tasbeeh_stat_streak'),
              icon: Icons.local_fire_department_rounded,
              iconColor: iconColor,
              label: context.l10n.tasbeehStatsStreak,
              value: progress.streakDays,
            ),
          ),
          _CapsuleDivider(isDark: isDark),
          Flexible(
            child: _CapsuleCell(
              key: const ValueKey('tasbeeh_stat_best'),
              icon: Icons.workspace_premium_rounded,
              iconColor: iconColor,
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
  const _CapsuleDivider({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: AppSpacing.s32,
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
      color: isDark ? const Color(0xFF3A362B) : context.colors.dividerColor,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: iconColor),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: AppConstants.max1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTextStyles.font12W500Secondary(context).copyWith(
                  color: isDark
                      ? const Color(0xFFD0CEC6)
                      : context.colors.textSecondary,
                  fontSize: 11.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        AppNumberText(
          value,
          textAlign: TextAlign.center,
          style: AppTextStyles.font12W700Primary(context).copyWith(
            color: isDark ? Colors.white : context.colors.textPrimary,
            fontSize: 12.5,
          ),
        ),
      ],
    );
  }
}

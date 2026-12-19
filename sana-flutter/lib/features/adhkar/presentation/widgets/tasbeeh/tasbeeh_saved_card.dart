import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_number_text.dart';
import 'package:sana/core/widgets/controls/app_button.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_progress.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_dot_ring.dart';

/// The saved-tasbeeh home card (spec Part 2): the 33-dot gauge in a row with
/// a column holding the zikr (up to two lines), the compact today indicator,
/// and one primary continue action. No outer card.
class TasbeehSavedCard extends StatelessWidget {
  const TasbeehSavedCard({
    required this.item,
    required this.progress,
    required this.onContinuePressed,
    super.key,
  });

  final TasbeehItem item;
  final TasbeehProgress progress;
  final VoidCallback onContinuePressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        TasbeehDotRing(count: item.count, targetCount: item.targetCount),
        const AppGap.horizontal(AppSpacing.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.text,
                maxLines: AppConstants.max2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.font16W700Primary(context),
              ),
              const AppGap(AppSpacing.s4),
              FittedBox(
                key: const ValueKey('tasbeeh_home_progress'),
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      context.l10n.tasbeehStatsToday,
                      style: AppTextStyles.font12W500Secondary(context),
                    ),
                    const AppGap.horizontal(AppSpacing.s4),
                    AppNumberText(
                      progress.todayCount,
                      style: AppTextStyles.font12W700Brand(context),
                    ),
                  ],
                ),
              ),
              const AppGap(AppSpacing.s8),
              AppButton(
                label: context.l10n.tasbeehContinue,
                onPressed: onContinuePressed,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

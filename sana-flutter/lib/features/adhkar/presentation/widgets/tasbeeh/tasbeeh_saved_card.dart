import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/controls/app_button.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_dot_ring.dart';

/// The saved-tasbeeh home card (spec Part 2): the 33-dot gauge in a row with
/// a column holding the zikr (up to two lines) and one primary continue
/// action. No remaining-count line, no outer card.
class TasbeehSavedCard extends StatelessWidget {
  const TasbeehSavedCard({
    required this.item,
    required this.onContinuePressed,
    super.key,
  });

  final TasbeehItem item;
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

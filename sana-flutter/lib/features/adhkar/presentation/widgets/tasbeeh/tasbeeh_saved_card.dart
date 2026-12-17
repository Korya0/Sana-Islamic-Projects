import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_dot_ring.dart';

/// The saved-tasbeeh home card (spec Part 2): the zikr on up to two lines,
/// the 33-dot gauge with the count inside, and one continue action. No
/// remaining-count line.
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            TasbeehDotRing(count: item.count, targetCount: item.targetCount),
            const AppGap.horizontal(AppSpacing.s12),
            Expanded(
              child: Text(
                item.text,
                maxLines: AppConstants.max2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.font14W700Primary(context),
              ),
            ),
          ],
        ),
        const AppGap(AppSpacing.s12),
        AppPressable(
          onPressed: onContinuePressed,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.r12),
              border: Border.all(
                width: AppSpacing.bw1,
                color: context.colors.dividerColor,
              ),
            ),
            child: Text(
              context.l10n.tasbeehContinue,
              textAlign: TextAlign.center,
              style: AppTextStyles.font14W700Brand(context),
            ),
          ),
        ),
      ],
    );
  }
}

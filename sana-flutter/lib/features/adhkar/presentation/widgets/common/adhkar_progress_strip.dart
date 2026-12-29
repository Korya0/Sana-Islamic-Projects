import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';

/// Compact progress header for adhkar/tasbeeh readers.
///
/// Shows a row of small squares (one per item) and a `current / total`
/// position label. The visual row is excluded from semantics; the label
/// carries the live position.
class AdhkarProgressStrip extends StatelessWidget {
  const AdhkarProgressStrip({
    required this.total,
    required this.currentIndex,
    required this.isDone,
    super.key,
  });

  static const int _firstIndex = 1;
  static const int _denseItemsThreshold = 40;

  final int total;
  final int currentIndex;
  final bool Function(int index) isDone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final minTotal = total < _firstIndex ? _firstIndex : total;
    final current = (currentIndex + _firstIndex).clamp(_firstIndex, minTotal);
    final position = context.l10n.adhkarProgressPosition(current, total);
    final isDense = total > _denseItemsThreshold;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s4,
      ),
      child: Row(
        children: [
          Expanded(
            child: ExcludeSemantics(
              child: Wrap(
                spacing: isDense ? AppSpacing.s2 : AppSpacing.s4,
                runSpacing: AppSpacing.s2,
                children: [
                  for (var index = 0; index < total; index++)
                    Container(
                      width: AppSpacing.s8,
                      height: AppSpacing.s8,
                      decoration: BoxDecoration(
                        color: isDone(index)
                            ? colors.iconBrand
                            : index == currentIndex
                            ? colors.textSecondary
                            : colors.dividerColor,
                        borderRadius: BorderRadius.circular(AppRadius.r4),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const AppGap(AppSpacing.s12),
          Semantics(
            container: true,
            liveRegion: true,
            child: Text(
              position,
              maxLines: AppConstants.max1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.font12W500Secondary(context),
            ),
          ),
        ],
      ),
    );
  }
}

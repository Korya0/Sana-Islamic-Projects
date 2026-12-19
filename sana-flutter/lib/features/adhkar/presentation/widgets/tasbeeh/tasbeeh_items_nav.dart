import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';

/// Previous/next navigation between saved tasbeeh items, compact enough to
/// sit beside the stats card. [currentIndex] is zero-based.
class TasbeehItemsNav extends StatelessWidget {
  const TasbeehItemsNav({
    required this.currentIndex,
    required this.total,
    required this.onPrevious,
    required this.onNext,
    super.key,
  });

  final int currentIndex;
  final int total;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  bool get _canGoPrevious => currentIndex > 0;

  bool get _canGoNext => currentIndex < total - 1;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          context.l10n.tasbeehItemsProgress(currentIndex + 1, total),
          textAlign: TextAlign.center,
          maxLines: AppConstants.max1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.font12W500Secondary(context),
        ),
        const AppGap(AppSpacing.s4),
        Row(
          children: [
            Expanded(
              child: _NavButton(
                key: const ValueKey('tasbeeh_previous'),
                label: context.l10n.tasbeehPreviousZikr,
                onPressed: _canGoPrevious ? onPrevious : null,
              ),
            ),
            const AppGap.horizontal(AppSpacing.s4),
            Expanded(
              child: _NavButton(
                key: const ValueKey('tasbeeh_next'),
                label: context.l10n.tasbeehNextZikr,
                onPressed: _canGoNext ? onNext : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.label, required this.onPressed, super.key});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onPressed: onPressed,
      child: Text(
        label,
        maxLines: AppConstants.max2,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: AppTextStyles.withOverrides(
          AppTextStyles.font12W500Secondary(context),
          color: onPressed == null ? context.colors.textDisabled : null,
        ),
      ),
    );
  }
}

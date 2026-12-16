import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_dotted_progress.dart';

/// Progress strip above the reader card (spec Part 1): previous/next
/// controls around the read/total label and the dotted strip.
class AdhkarReaderProgressBar extends StatelessWidget {
  const AdhkarReaderProgressBar({
    required this.completed,
    required this.total,
    required this.canGoPrevious,
    required this.canGoNext,
    required this.onPrevious,
    required this.onNext,
    super.key,
  });

  final int completed;
  final int total;
  final bool canGoPrevious;
  final bool canGoNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _NavButton(
          key: const ValueKey('adhkar_previous'),
          icon: AppIcons.back,
          label: context.l10n.adhkarPrevious,
          onPressed: canGoPrevious ? onPrevious : null,
        ),
        const AppGap.horizontal(AppSpacing.s4),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.adhkarReadProgress(completed, total),
                textAlign: TextAlign.center,
                style: AppTextStyles.font12W500Secondary(context),
              ),
              const AppGap(AppSpacing.s4),
              AdhkarDottedProgress(
                progress: total == 0 ? 0 : completed / total,
              ),
            ],
          ),
        ),
        const AppGap.horizontal(AppSpacing.s4),
        _NavButton(
          key: const ValueKey('adhkar_next'),
          icon: AppIcons.arrowForward,
          label: context.l10n.adhkarNext,
          onPressed: canGoNext ? onNext : null,
        ),
      ],
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final color = onPressed == null
        ? context.colors.iconDisabled
        : context.colors.iconNeutral;
    return AppPressable(
      onPressed: onPressed,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: AppConstants.tap48,
          minHeight: AppConstants.tap48,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: AppSpacing.icon16, color: color),
            const AppGap(AppSpacing.s2),
            Text(
              label,
              maxLines: AppConstants.max1,
              overflow: TextOverflow.ellipsis,
              softWrap: false,
              style: AppTextStyles.font12W500Secondary(context),
            ),
          ],
        ),
      ),
    );
  }
}

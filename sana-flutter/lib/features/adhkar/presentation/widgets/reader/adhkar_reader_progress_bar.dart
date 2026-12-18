import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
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
          label: context.l10n.adhkarNext,
          onPressed: canGoNext ? onNext : null,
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
        maxLines: AppConstants.max1,
        overflow: TextOverflow.ellipsis,
        softWrap: false,
        style: AppTextStyles.font12W500Secondary(context).copyWith(
          color: onPressed == null ? context.colors.textDisabled : null,
        ),
      ),
    );
  }
}

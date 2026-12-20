import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';

/// Previous/next text controls around a center widget, shared by the adhkar
/// reader progress strip, the tasbeeh items navigation, and the names detail
/// screen. A null callback renders that side disabled; the optional labels
/// preview what each side opens.
class AppPrevNextBar extends StatelessWidget {
  const AppPrevNextBar({
    required this.center,
    required this.onPrevious,
    required this.onNext,
    this.previousLabel,
    this.nextLabel,
    this.previousKey,
    this.nextKey,
    super.key,
  });

  final Widget center;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  /// Labels over the generic previous/next words (e.g. a dhikr preview).
  final String? previousLabel;
  final String? nextLabel;

  final Key? previousKey;
  final Key? nextKey;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _NavButton(
          buttonKey: previousKey,
          label: previousLabel ?? context.l10n.adhkarPrevious,
          onPressed: onPrevious,
          isLeading: true,
        ),
        const AppGap.horizontal(AppSpacing.s4),
        Expanded(child: center),
        const AppGap.horizontal(AppSpacing.s4),
        _NavButton(
          buttonKey: nextKey,
          label: nextLabel ?? context.l10n.adhkarNext,
          onPressed: onNext,
          isLeading: false,
        ),
      ],
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.label,
    required this.onPressed,
    required this.isLeading,
    this.buttonKey,
  });

  final String label;
  final VoidCallback? onPressed;

  /// True for the previous side: its chevron sits before the text (the start
  /// edge), false for the next side (after the text).
  final bool isLeading;

  final Key? buttonKey;

  @override
  Widget build(BuildContext context) {
    final color = onPressed == null ? context.colors.textDisabled : null;
    final text = Text(
      label,
      maxLines: AppConstants.max2,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: AppTextStyles.withOverrides(
        AppTextStyles.font12W500Secondary(context),
        color: color,
      ),
    );
    // Chevron direction per the developer's correction: previous points
    // toward the end edge, next toward the start edge.
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final pointsToStart = !isLeading;
    final icon = (pointsToStart == isRtl)
        ? AppIcons.chevronEnd
        : AppIcons.chevronStart;
    final chevron = Icon(
      icon,
      size: AppSpacing.icon16,
      color: color ?? context.colors.textSecondary,
    );
    return AppPressable(
      key: buttonKey,
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: isLeading ? [chevron, text] : [text, chevron],
      ),
    );
  }
}

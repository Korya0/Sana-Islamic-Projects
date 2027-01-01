import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/controls/app_arrow_button.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';

/// Clean focused active dhikr header for the Tasbeeh screen:
/// - Floating, serene Arabic text that scrolls freely inside its zone so even
///   very long dhikrs display in full without colliding with the bead string.
/// - Flanked by subtle Previous / Next chevron buttons when there is more than
///   one saved tasbeeh.
class TasbeehFocusedHeader extends StatelessWidget {
  const TasbeehFocusedHeader({
    required this.item,
    required this.total,
    required this.fontSize,
    this.onTextPressed,
    this.onPreviousPressed,
    this.onNextPressed,
    super.key,
  });

  final TasbeehItem item;
  final int total;
  final double fontSize;
  final VoidCallback? onTextPressed;
  final VoidCallback? onPreviousPressed;
  final VoidCallback? onNextPressed;

  @override
  Widget build(BuildContext context) {
    final hasMultiple = total > 1;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (hasMultiple)
          AppArrowButton(
            key: const ValueKey('tasbeeh_prev_item'),
            direction: AppArrowDirection.forward,
            alignment: Alignment.center,
            tooltip: context.l10n.adhkarPrevious,
            color: onPreviousPressed != null
                ? context.colors.iconBrand
                : context.colors.iconDisabled,
            onPressed: onPreviousPressed,
          )
        else
          const SizedBox(width: AppSpacing.s8),
        Expanded(
          child: AppPressable(
            key: const ValueKey('tasbeeh_active_text'),
            onPressed: onTextPressed,
            child: SizedBox(
              width: double.infinity,
              child: Scrollbar(
                thumbVisibility: false,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s4,
                    vertical: AppSpacing.s4,
                  ),
                  child: Text(
                    item.text,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.fontReadingW400Primary(
                      context,
                      fontSize,
                    ).copyWith(height: AppConstants.lh155),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (hasMultiple)
          AppArrowButton(
            key: const ValueKey('tasbeeh_next_item'),
            direction: AppArrowDirection.back,
            alignment: Alignment.center,
            tooltip: context.l10n.adhkarNext,
            color: onNextPressed != null
                ? context.colors.iconBrand
                : context.colors.iconDisabled,
            onPressed: onNextPressed,
          )
        else
          const SizedBox(width: AppSpacing.s8),
      ],
    );
  }
}

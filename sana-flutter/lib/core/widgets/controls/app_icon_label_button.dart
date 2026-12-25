import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_marquee_text.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';

/// Centered icon stacked over a single-line marquee label, used inside
/// [AppActionToolbar] strips.
class AppIconLabelButton extends StatelessWidget {
  const AppIconLabelButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.icon,
    this.iconWidget,
    this.onLongPress,
    this.semanticLabel,
    this.iconColor,
    this.labelColor,
    this.labelFontSize,
    this.iconSize,
    this.minWidth,
    this.isFilled = true,
  }) : assert((icon == null) != (iconWidget == null)),
       assert(iconSize == null || iconSize >= 0),
       assert(labelFontSize == null || labelFontSize >= 0),
       assert(minWidth == null || minWidth >= 0);

  final IconData? icon;
  final Widget? iconWidget;
  final String label;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final String? semanticLabel;
  final Color? iconColor;
  final Color? labelColor;
  final double? labelFontSize;
  final double? iconSize;
  final double? minWidth;
  final bool isFilled;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    if ((icon == null) == (iconWidget == null)) {
      throw ArgumentError('Provide exactly one of icon or iconWidget.');
    }

    final resolvedIconColor = enabled
        ? iconColor ??
              (isFilled
                  ? context.colors.iconOnPrimary
                  : context.colors.iconNeutral)
        : context.colors.iconDisabled;
    final baseLabelStyle = enabled
        ? isFilled
              ? AppTextStyles.font12W700PrimaryLabel(context)
                    .copyWith(color: context.colors.textOnPrimary)
              : AppTextStyles.font12W700PrimaryLabel(context)
        : AppTextStyles.font12W500Secondary(context)
              .copyWith(color: context.colors.textDisabled);
    final resolvedLabelStyle = AppTextStyles.withOverrides(
      baseLabelStyle,
      color: labelColor,
      fontSize: labelFontSize ?? AppSpacing.f11,
    );

    final leadingIcon =
        iconWidget ??
        Icon(
          icon,
          size: iconSize ?? AppSpacing.icon16,
          color: resolvedIconColor,
        );

    final button = Container(
      height: AppSpacing.h64,
      constraints: BoxConstraints(minWidth: minWidth ?? AppSpacing.w88),
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: isFilled
          ? BoxDecoration(
              color: enabled
                  ? context.colors.actionPrimary
                  : context.colors.surfaceDisabled,
              borderRadius: BorderRadius.circular(AppRadius.r16),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          leadingIcon,
          const AppGap(AppSpacing.s4),
          SizedBox(
            height: AppSpacing.h18,
            child: Center(
              child: AppMarqueeText(text: label, style: resolvedLabelStyle),
            ),
          ),
        ],
      ),
    );

    return AppPressable(
      onPressed: onPressed,
      onLongPress: onLongPress,
      child: Semantics(
        label: semanticLabel ?? label,
        excludeSemantics: true,
        child: button,
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/animations/app_underline_sweep.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';

/// Text-only action: one component owns the press, the enabled/disabled
/// colors, and the attention underline, so call sites never wrap the
/// animation themselves. When [onPressed] is non-null the underline sweeps
/// under the label; disabled renders the muted color with no sweep.
class AppTextButton extends StatelessWidget {
  const AppTextButton({
    required this.label,
    required this.onPressed,
    this.textStyle,
    this.color,
    this.leadingIcon,
    this.trailingIcon,
    this.iconSize = AppSpacing.icon16,
    this.buttonKey,
    this.decorator,
    this.showUnderline = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Enabled style; the button applies the disabled color itself.
  final TextStyle? textStyle;

  /// Enabled accent for the text fallback and the underline.
  final Color? color;

  /// Optional icons around the label (they share the underline span).
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final double iconSize;

  /// Key of the tappable area (what tests find and tap).
  final Key? buttonKey;

  /// Wraps the underlined label inside the tap area (e.g. a chip border), so
  /// the visual stays tight around the text while the 48x48 tap floor stays
  /// outside it.
  final Widget Function(Widget content)? decorator;

  /// When false, renders the label without the [AppUnderlineSweep] wrapper
  /// (used for compact chip/button contexts like preset suggestions).
  final bool showUnderline;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final baseStyle = textStyle ?? AppTextStyles.font14W700Brand(context);
    final enabledColor = color ?? baseStyle.color ?? context.colors.textBrand;
    final effectiveColor = enabled ? enabledColor : context.colors.textDisabled;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leadingIcon != null) ...[
          Icon(leadingIcon, size: iconSize, color: effectiveColor),
          const AppGap.horizontal(AppSpacing.s4),
        ],
        Text(label, style: baseStyle.copyWith(color: effectiveColor)),
        if (trailingIcon != null) ...[
          const AppGap.horizontal(AppSpacing.s4),
          Icon(trailingIcon, size: iconSize, color: effectiveColor),
        ],
      ],
    );
    final labelContent = showUnderline
        ? AppUnderlineSweep(
            active: enabled,
            color: enabledColor,
            child: content,
          )
        : content;
    return AppPressable(
      key: buttonKey,
      onPressed: onPressed,
      child: decorator?.call(labelContent) ?? labelContent,
    );
  }
}

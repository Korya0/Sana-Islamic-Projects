import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';

/// One options row (icon + label) shared by every adhkar menu sheet:
/// a null [onPressed] renders the disabled state, [isDanger] renders the
/// destructive-action colors.
class AdhkarMenuTile extends StatelessWidget {
  const AdhkarMenuTile({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isDanger = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final iconColor = !enabled
        ? context.colors.iconDisabled
        : isDanger
        ? context.colors.errorText
        : context.colors.iconBrand;
    final textColor = !enabled
        ? context.colors.textDisabled
        : isDanger
        ? context.colors.errorText
        : null;
    return AppPressable(
      onPressed: onPressed,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.s8,
          vertical: AppSpacing.s12,
        ),
        child: Row(
          children: [
            Icon(icon, size: AppSpacing.icon20, color: iconColor),
            const AppGap.horizontal(AppSpacing.s12),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.withOverrides(
                  AppTextStyles.font14W700Primary(context),
                  color: textColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/animations/app_circle_progress.dart';

enum AppButtonVariant { primary, outline, text, danger }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.isExpanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.r16),
    );
    final isDisabled = !isLoading && onPressed == null;
    final child = isLoading
        ? AppCircleProgress(
            size: AppSpacing.s16,
            color: switch (variant) {
              AppButtonVariant.primary => colors.textOnPrimary,
              // White on the fixed error red in both themes: the dark
              // textOnPrimary would be black on red.
              AppButtonVariant.danger => AppColorsCommon.white,
              AppButtonVariant.outline ||
              AppButtonVariant.text => colors.textBrand,
            },
          )
        : Text(
            label,
            style: AppTextStyles.withOverrides(
              AppTextStyles.font14W700Primary(context),
              color: isDisabled
                  ? colors.textDisabled
                  : variant == AppButtonVariant.primary
                  ? colors.textOnPrimary
                  : variant == AppButtonVariant.danger
                  ? AppColorsCommon.white
                  : colors.textBrand,
            ),
          );
    final button = switch (variant) {
      AppButtonVariant.primary => ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          disabledBackgroundColor: colors.surfaceDisabled,
          disabledForegroundColor: colors.textDisabled,
          backgroundColor: colors.actionPrimary,
          foregroundColor: colors.textOnPrimary,
          shape: shape,
          minimumSize: const Size(AppConstants.tap48, AppConstants.tap48),
        ),
        child: child,
      ),
      AppButtonVariant.outline => OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          disabledForegroundColor: colors.textDisabled,
          foregroundColor: colors.textBrand,
          side: BorderSide(color: colors.borderBrand),
          shape: shape,
          minimumSize: const Size(AppConstants.tap48, AppConstants.tap48),
        ),
        child: child,
      ),
      AppButtonVariant.danger => ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          disabledBackgroundColor: colors.surfaceDisabled,
          disabledForegroundColor: colors.textDisabled,
          // Fixed common red, not the theme error text: one readable
          // danger look in light and dark.
          backgroundColor: AppColorsCommon.errorColor,
          foregroundColor: AppColorsCommon.white,
          shape: shape,
          minimumSize: const Size(AppConstants.tap48, AppConstants.tap48),
        ),
        child: child,
      ),
      AppButtonVariant.text => TextButton(
        onPressed: isLoading ? null : onPressed,
        style: TextButton.styleFrom(
          disabledForegroundColor: colors.textDisabled,
          foregroundColor: colors.textBrand,
          shape: shape,
          minimumSize: const Size(AppConstants.tap48, AppConstants.tap48),
        ),
        child: child,
      ),
    };
    return isExpanded
        ? SizedBox(width: double.infinity, child: button)
        : button;
  }
}

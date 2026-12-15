import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';

enum AppButtonVariant { primary, outline, text }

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
        ? SizedBox(
            width: AppSpacing.s16,
            height: AppSpacing.s16,
            child: CircularProgressIndicator(
              color: variant == AppButtonVariant.primary
                  ? colors.textOnPrimary
                  : colors.textBrand,
            ),
          )
        : Text(
            label,
            style: AppTextStyles.withOverrides(
              AppTextStyles.font14W700Primary(context),
              color: isDisabled
                  ? colors.textDisabled
                  : variant == AppButtonVariant.primary
                  ? colors.textOnPrimary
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

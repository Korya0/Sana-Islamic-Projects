import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/controls/app_button.dart';
import 'package:sana/core/widgets/controls/app_icon_button.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';

abstract final class AppDialog {
  static Future<bool?> show(
    BuildContext context, {
    required String title,
    required Widget content,
    String? outlineLabel,
    VoidCallback? onOutlinePressed,
    String? primaryLabel,
    VoidCallback? onPrimaryPressed,
    String? closeTooltip,
    bool isDismissible = true,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: isDismissible,
      builder: (context) => Dialog(
        backgroundColor: context.colors.secondaryScaffoldBackgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.r24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.s8,
                AppSpacing.s4,
                AppSpacing.s8,
                0,
              ),
              child: Row(
                children: [
                  AppIconButton(
                    tooltip: closeTooltip,
                    icon: AppIcons.close,
                    onPressed: () => Navigator.pop(context),
                  ),
                  const AppGap.horizontal(AppSpacing.s4),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: AppConstants.max1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.font16W700Primary(context),
                    ),
                  ),
                ],
              ),
            ),
            const AppDivider(),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.s16,
                  AppSpacing.s16,
                  AppSpacing.s16,
                  AppSpacing.s16,
                ),
                child: content,
              ),
            ),
            if (outlineLabel != null || primaryLabel != null)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.s16,
                  0,
                  AppSpacing.s16,
                  AppSpacing.s16,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (outlineLabel != null)
                      Flexible(
                        child: AppButton(
                          label: outlineLabel,
                          variant: AppButtonVariant.outline,
                          onPressed: onOutlinePressed,
                        ),
                      ),
                    if (outlineLabel != null && primaryLabel != null)
                      const AppGap.horizontal(AppSpacing.s8),
                    if (primaryLabel != null)
                      Flexible(
                        child: AppButton(
                          label: primaryLabel,
                          onPressed: onPrimaryPressed,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

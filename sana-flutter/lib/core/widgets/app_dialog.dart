import 'package:flutter/material.dart';

import 'package:sana/core/extensions/context_extensions.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_button.dart';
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
                AppSpacing.s8,
                AppSpacing.s8,
                AppSpacing.s8,
              ),
              child: Row(
                children: [
                  IconButton(
                    tooltip: closeTooltip,
                    icon: const Icon(AppIcons.close),
                    onPressed: () => context.pop(),
                  ),
                  const AppGap.horizontal(AppSpacing.s4),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.font16W700Primary(context),
                    ),
                  ),
                ],
              ),
            ),
            const AppDivider(),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.s16,
                AppSpacing.s16,
                AppSpacing.s16,
                AppSpacing.s16,
              ),
              child: content,
            ),
            if (outlineLabel != null || primaryLabel != null)
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.s16,
                  0,
                  AppSpacing.s16,
                  context.screenBottom,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (outlineLabel != null)
                      AppButton(
                        label: outlineLabel,
                        variant: AppButtonVariant.outline,
                        onPressed: onOutlinePressed,
                      ),
                    if (outlineLabel != null && primaryLabel != null)
                      const AppGap.horizontal(AppSpacing.s8),
                    if (primaryLabel != null)
                      AppButton(
                        label: primaryLabel,
                        onPressed: onPrimaryPressed,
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

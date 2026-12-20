import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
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
    bool isPrimaryDanger = false,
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
          // Full-width children keep short content at the start edge instead
          // of centering it in the dialog.
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
                          variant: isPrimaryDanger
                              ? AppButtonVariant.danger
                              : AppButtonVariant.primary,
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

  /// Two-button confirmation with a plain secondary [message]: the cancel
  /// action pops `false`, the confirm action pops `true`, and dismissal
  /// counts as cancel.
  static Future<bool> showConfirm(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    String? cancelLabel,
    String? closeTooltip,
    bool isDestructive = false,
  }) async {
    final result = await show(
      context,
      title: title,
      content: Text(message, style: AppTextStyles.font14W500Secondary(context)),
      outlineLabel: cancelLabel,
      onOutlinePressed: cancelLabel == null
          ? null
          : () => Navigator.pop(context, false),
      primaryLabel: confirmLabel,
      onPrimaryPressed: () => Navigator.pop(context, true),
      isPrimaryDanger: isDestructive,
      closeTooltip: closeTooltip ?? cancelLabel ?? context.l10n.cancel,
    );
    return result ?? false;
  }

  /// The shared unsaved-changes confirmation: the header X keeps the draft,
  /// the one action ([discardChangesConfirm]) discards it.
  static Future<bool> showDiscardConfirm(BuildContext context) {
    return showConfirm(
      context,
      title: context.l10n.discardChangesTitle,
      message: context.l10n.discardChangesMessage,
      confirmLabel: context.l10n.discardChangesConfirm,
      closeTooltip: context.l10n.discardChangesCancel,
    );
  }
}

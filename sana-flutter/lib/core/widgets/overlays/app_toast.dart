import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';

enum AppToastType { success, error, info }

abstract final class AppToast {
  static void show(
    BuildContext context,
    String message, {
    AppToastType type = AppToastType.info,
  }) {
    Toastification().show(
      context: context,
      title: Text(message, style: AppTextStyles.font14W700Primary(context)),
      type: switch (type) {
        AppToastType.success => ToastificationType.success,
        AppToastType.error => ToastificationType.error,
        AppToastType.info => ToastificationType.info,
      },
      style: ToastificationStyle.flat,
      alignment: Alignment.topCenter,
      autoCloseDuration: AppDurations.s2,
      backgroundColor: context.colors.secondaryScaffoldBackgroundColor,
      primaryColor: switch (type) {
        AppToastType.success => AppColorsCommon.successColor,
        AppToastType.error => context.colors.errorText,
        AppToastType.info => AppColorsCommon.infoColor,
      },
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s8,
      ),
      borderRadius: BorderRadius.circular(AppRadius.r24),
      borderSide: BorderSide.none,
      showIcon: true,
      closeButton: const ToastCloseButton(showType: CloseButtonShowType.always),
      dragToClose: true,
      dismissDirection: DismissDirection.horizontal,
    );
  }

  /// Shows [failure]'s localized message as an error toast.
  static void showError(BuildContext context, Failure failure) {
    show(context, failure.message(context.l10n), type: AppToastType.error);
  }
}

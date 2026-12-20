import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/controls/app_text_button.dart';
import 'package:sana/features/adhkar/presentation/cubits/shared/notification_permission_flags.dart';

/// Permission, exact-alarm, and battery guidance shared by the adhkar
/// reminder sheet and the tasbih reminder settings (spec Part 5 line 86).
class NotificationPermissionContent extends StatelessWidget {
  const NotificationPermissionContent({
    required this.permissionGranted,
    required this.permissionRequested,
    required this.permissionFinalDenial,
    required this.exactAlarmsAvailable,
    required this.batteryExempt,
    required this.onRequestPermission,
    required this.onOpenSettings,
    required this.onRequestExactAlarms,
    required this.onRequestBatteryExemption,
    super.key,
  });

  /// Builds from a cubit's [NotificationPermissionFlags] record plus its
  /// requested/denied tracking, so call sites map their state once.
  factory NotificationPermissionContent.fromFlags({
    required NotificationPermissionFlags flags,
    required bool permissionRequested,
    required bool permissionFinalDenial,
    required VoidCallback onRequestPermission,
    required VoidCallback onOpenSettings,
    required VoidCallback onRequestExactAlarms,
    required VoidCallback onRequestBatteryExemption,
    Key? key,
  }) => NotificationPermissionContent(
    key: key,
    permissionGranted: flags.permissionGranted,
    permissionRequested: permissionRequested,
    permissionFinalDenial: permissionFinalDenial,
    exactAlarmsAvailable: flags.exactAlarmsAvailable,
    batteryExempt: flags.batteryExempt,
    onRequestPermission: onRequestPermission,
    onOpenSettings: onOpenSettings,
    onRequestExactAlarms: onRequestExactAlarms,
    onRequestBatteryExemption: onRequestBatteryExemption,
  );

  final bool permissionGranted;
  final bool permissionRequested;
  final bool permissionFinalDenial;
  final bool exactAlarmsAvailable;
  final bool batteryExempt;
  final VoidCallback onRequestPermission;
  final VoidCallback onOpenSettings;
  final VoidCallback onRequestExactAlarms;
  final VoidCallback onRequestBatteryExemption;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!permissionGranted && !permissionFinalDenial)
          ReminderNotice(
            message: context.l10n.reminderPermissionNeeded,
            action: context.l10n.reminderAllow,
            onPressed: onRequestPermission,
          ),
        if (!permissionGranted && permissionRequested)
          ReminderNotice(
            message: context.l10n.reminderPermissionFromSettings,
            action: context.l10n.reminderOpenSettings,
            onPressed: onOpenSettings,
          ),
        if (!exactAlarmsAvailable)
          ReminderNotice(
            message: context.l10n.reminderExactAlarmNeeded,
            action: context.l10n.reminderAllow,
            onPressed: onRequestExactAlarms,
          ),
        // Battery comes after notifications: one step at a time.
        if (!batteryExempt && permissionGranted)
          ReminderNotice(
            message: context.l10n.reminderBatteryGuidance,
            action: context.l10n.reminderOpenSettings,
            onPressed: onRequestBatteryExemption,
          ),
      ],
    );
  }
}

/// Permission or error line under a header, without an extra card.
class ReminderNotice extends StatelessWidget {
  const ReminderNotice({
    required this.message,
    this.action,
    this.onPressed,
    this.isError = false,
    super.key,
  });

  final String message;
  final String? action;
  final VoidCallback? onPressed;
  final bool isError;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.s8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          message,
          style: isError
              ? AppTextStyles.font12W700Error(context)
              : AppTextStyles.font12W500Secondary(context),
        ),
        if (action != null)
          AppTextButton(
            label: action!,
            textStyle: AppTextStyles.font12W700Brand(context),
            color: context.colors.textBrand,
            onPressed: onPressed,
          ),
      ],
    ),
  );
}

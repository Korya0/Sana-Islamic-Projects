import 'dart:async';

import 'package:flutter/material.dart';

import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/services/notifications/notification_permission_flags.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/controls/app_text_button.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';

/// Sequential 3-step notification permission guidance shared by every feature:
/// notifications -> exact alarms -> battery optimization.
///
/// Only the first missing step is shown so the user handles one precondition
/// at a time.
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

  /// Builds from a [NotificationPermissionFlags] record plus its requested/denied
  /// tracking, so call sites map their state once.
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
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!permissionGranted) ...[
          if (!permissionFinalDenial)
            NotificationPermissionNotice(
              message: l10n.reminderPermissionNeeded,
              action: l10n.reminderAllow,
              onPressed: onRequestPermission,
            ),
          if (permissionRequested)
            NotificationPermissionNotice(
              message: l10n.reminderPermissionFromSettings,
              action: l10n.openSettings,
              onPressed: onOpenSettings,
            ),
        ] else if (!exactAlarmsAvailable)
          NotificationPermissionNotice(
            message: l10n.reminderExactAlarmNeeded,
            action: l10n.reminderAllow,
            onPressed: onRequestExactAlarms,
          )
        else if (!batteryExempt)
          NotificationPermissionNotice(
            message: l10n.reminderBatteryGuidance,
            action: l10n.openSettings,
            onPressed: onRequestBatteryExemption,
          ),
      ],
    );
  }
}

/// Guidance or error line under a sheet header, without an extra card.
class NotificationPermissionNotice extends StatelessWidget {
  const NotificationPermissionNotice({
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

/// Reusable guidance sheet requiring all three notification preconditions
/// (notifications, exact alarms, battery-optimization exemption).
///
/// Re-checks flags on every app resume and closes automatically once all
/// three preconditions are granted.
abstract final class NotificationPermissionSheet {
  static Future<bool> ensureGranted(
    BuildContext context,
    NotificationService notifications, {
    Widget? footer,
    String? title,
  }) async {
    await notifications.ensureInitialized();
    final initial = await fetchNotificationPermissionFlags(notifications);
    if (!context.mounted) return false;
    if (areAllNotificationPermissionsGranted(initial)) return true;

    final granted = await AppBottomSheet.show<bool>(
      context,
      title: title ?? context.l10n.reminderSheetTitle,
      closeTooltip: context.l10n.back,
      body: _NotificationPermissionSheetBody(
        notifications: notifications,
        initialFlags: initial,
        footer: footer,
      ),
    );
    if (granted ?? false) return true;
    final after = await fetchNotificationPermissionFlags(notifications);
    return areAllNotificationPermissionsGranted(after);
  }
}

class _NotificationPermissionSheetBody extends StatefulWidget {
  const _NotificationPermissionSheetBody({
    required this.notifications,
    required this.initialFlags,
    this.footer,
  });

  final NotificationService notifications;
  final NotificationPermissionFlags initialFlags;
  final Widget? footer;

  @override
  State<_NotificationPermissionSheetBody> createState() =>
      _NotificationPermissionSheetBodyState();
}

class _NotificationPermissionSheetBodyState
    extends State<_NotificationPermissionSheetBody> {
  late final AppLifecycleListener _lifecycle;
  late NotificationPermissionFlags _flags;
  bool _permissionRequested = false;
  bool _permissionFinalDenial = false;
  bool _popped = false;

  @override
  void initState() {
    super.initState();
    _flags = widget.initialFlags;
    // Returning from system settings (including battery exemption, which may
    // or may not pause the activity) re-checks all three flags.
    _lifecycle = AppLifecycleListener(onResume: () => unawaited(_refresh()));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _maybeAutoClose() {
    if (_popped || !mounted) return;
    if (areAllNotificationPermissionsGranted(_flags)) {
      _popped = true;
      context.popRoot(true);
    }
  }

  Future<void> _refresh() async {
    final fresh = await fetchNotificationPermissionFlags(widget.notifications);
    if (!mounted) return;
    if (fresh == _flags) return;
    setState(() => _flags = fresh);
    _maybeAutoClose();
  }

  Future<void> _requestPermission() async {
    final outcome = await requestNotificationPermission(
      widget.notifications,
      wasRequested: _permissionRequested,
    );
    if (!mounted) return;
    setState(() {
      _flags = (
        permissionGranted: outcome.granted,
        exactAlarmsAvailable: _flags.exactAlarmsAvailable,
        batteryExempt: _flags.batteryExempt,
      );
      _permissionRequested = true;
      _permissionFinalDenial = outcome.finalDenial;
    });
    _maybeAutoClose();
  }

  Future<void> _requestExactAlarms() async {
    final available = await widget.notifications.requestExactAlarms();
    if (!mounted) return;
    setState(() {
      _flags = (
        permissionGranted: _flags.permissionGranted,
        exactAlarmsAvailable: available,
        batteryExempt: _flags.batteryExempt,
      );
    });
    _maybeAutoClose();
  }

  Future<void> _requestBatteryExemption() async {
    final exempt = await requestBatteryExemptionAndCheck(widget.notifications);
    if (!mounted) return;
    setState(() {
      _flags = (
        permissionGranted: _flags.permissionGranted,
        exactAlarmsAvailable: _flags.exactAlarmsAvailable,
        batteryExempt: exempt,
      );
    });
    _maybeAutoClose();
  }

  @override
  Widget build(BuildContext context) {
    final footer = widget.footer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        NotificationPermissionContent.fromFlags(
          flags: _flags,
          permissionRequested: _permissionRequested,
          permissionFinalDenial: _permissionFinalDenial,
          onRequestPermission: () => unawaited(_requestPermission()),
          onOpenSettings: () =>
              unawaited(widget.notifications.openNotificationSettings()),
          onRequestExactAlarms: () => unawaited(_requestExactAlarms()),
          onRequestBatteryExemption: () =>
              unawaited(_requestBatteryExemption()),
        ),
        ?footer,
      ],
    );
  }
}

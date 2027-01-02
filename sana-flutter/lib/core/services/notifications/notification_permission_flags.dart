import 'package:sana/core/services/notifications/notification_service.dart';

/// The three platform notification preconditions shared by every feature that
/// schedules local notifications: notification permission, exact alarms, and
/// battery-optimization exemption.
typedef NotificationPermissionFlags = ({
  bool permissionGranted,
  bool exactAlarmsAvailable,
  bool batteryExempt,
});

/// True only when all three platform preconditions are granted.
bool areAllNotificationPermissionsGranted(NotificationPermissionFlags flags) =>
    flags.permissionGranted &&
    flags.exactAlarmsAvailable &&
    flags.batteryExempt;

/// Fetches all three flags from [notifications] in one pass.
Future<NotificationPermissionFlags> fetchNotificationPermissionFlags(
  NotificationService notifications,
) async => (
  permissionGranted: await notifications.areEnabled(),
  exactAlarmsAvailable: await notifications.canScheduleExactAlarms(),
  batteryExempt: await notifications.isBatteryOptimizationExempt(),
);

/// Outcome of asking for the notification permission.
typedef NotificationPermissionRequest = ({bool granted, bool finalDenial});

/// Asks for the permission; a second refusal ([wasRequested]) means the
/// system will not ask again.
Future<NotificationPermissionRequest> requestNotificationPermission(
  NotificationService notifications, {
  required bool wasRequested,
}) async {
  final granted = await notifications.requestPermission();
  return (granted: granted, finalDenial: !granted && wasRequested);
}

/// Opens the battery-optimization request, then re-checks exemption.
Future<bool> requestBatteryExemptionAndCheck(
  NotificationService notifications,
) async {
  await notifications.requestBatteryOptimizationExemption();
  return notifications.isBatteryOptimizationExempt();
}

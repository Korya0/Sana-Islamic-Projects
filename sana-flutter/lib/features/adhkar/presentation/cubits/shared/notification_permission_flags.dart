import 'package:sana/core/services/notifications/notification_service.dart';

/// The three platform notification flags both reminder cubits surface:
/// permission, exact alarms, and battery exemption.
typedef NotificationPermissionFlags = ({
  bool permissionGranted,
  bool exactAlarmsAvailable,
  bool batteryExempt,
});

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

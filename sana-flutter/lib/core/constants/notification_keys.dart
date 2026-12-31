/// Channel, method, and resource names for local notification platform plumbing.
///
/// The Android side mirrors the battery-optimization channel/methods in native
/// code; keep the two in sync.
abstract final class NotificationKeys {
  NotificationKeys._();

  static const String batteryChannelName = 'sana/battery_optimization';
  static const String batteryIsExemptMethod = 'isExempt';
  static const String batteryRequestExemptionMethod = 'requestExemption';
  static const String notificationIcon = 'ic_notification';

  /// One notification slot per weekday (1..7) for weekly reminders.
  static const int weeklySlotsPerReminder = 7;
}

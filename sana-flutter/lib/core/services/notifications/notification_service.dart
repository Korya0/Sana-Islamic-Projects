import 'dart:async';

/// Channel metadata a feature supplies for its own notifications: the id is
/// technical, the name and description are user-visible (feature l10n).
class NotificationChannel {
  const NotificationChannel({
    required this.id,
    required this.name,
    required this.description,
  });

  final String id;
  final String name;
  final String description;
}

/// Port for local notifications, shared by every feature (spec Part 4,
/// line 114: reminders follow the app-wide rules; features never talk to
/// the plugin directly).
///
/// Feature rules (budgets, records, copy) stay in their own feature. This
/// service owns the channel, permissions, scheduling, and tap routing.
///
/// Weekdays use [DateTime.weekday] (1 = Monday .. 7 = Sunday); the UI
/// orders them Saturday-first on its own.
abstract interface class NotificationService {
  /// One-time plugin and time-zone setup; safe to call more than once.
  Future<void> ensureInitialized();

  /// Whether notifications may currently be posted (permission granted
  /// and the app toggle on).
  Future<bool> areEnabled();

  /// Shows the system notification prompt; returns the fresh state.
  Future<bool> requestPermission();

  /// Opens this app's notification settings (after a final denial).
  Future<void> openNotificationSettings();

  /// Whether exact alarms may fire (Android 12+); true elsewhere.
  Future<bool> canScheduleExactAlarms();

  /// Opens the exact-alarm permission screen; returns the fresh state.
  Future<bool> requestExactAlarms();

  /// Whether the app is exempt from battery optimization; true elsewhere.
  Future<bool> isBatteryOptimizationExempt();

  /// Opens the battery-optimization request for this app.
  Future<void> requestBatteryOptimizationExemption();

  /// Repeats a notification every [weekdays] at [minutesOfDay] (local
  /// time), replacing whatever [notificationId] owned before.
  ///
  /// [notificationId] owns a block of seven slots (one per weekday), so
  /// ids are assigned in steps of eight.
  Future<void> scheduleWeekly({
    required NotificationChannel channel,
    required int notificationId,
    required int minutesOfDay,
    required Set<int> weekdays,
    required String payload,
    required String title,
    required String body,
  });

  /// Repeats a notification every day at [minutesOfDay] local time.
  Future<void> scheduleDaily({
    required NotificationChannel channel,
    required int notificationId,
    required int minutesOfDay,
    required String payload,
    required String title,
    required String body,
  });

  /// Schedules one notification at [scheduledAt] local time.
  Future<void> scheduleOnce({
    required NotificationChannel channel,
    required int notificationId,
    required DateTime scheduledAt,
    required String payload,
    required String title,
    required String body,
  });

  /// Cancels one exact notification id (unlike [cancel], which owns a block).
  Future<void> cancelExact(int notificationId);

  /// Cancels every notification owned by [notificationId].
  Future<void> cancel(int notificationId);

  /// Payloads of tapped notifications while the app runs.
  Stream<String?> get taps;

  /// Payload of the notification that launched a cold start, if any.
  String? get launchPayload;
}

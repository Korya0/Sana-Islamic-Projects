import 'dart:async';

import 'package:sana/core/services/notifications/notification_service.dart';

/// In-memory [NotificationService] for cubit and widget tests.
final class FakeNotificationService implements NotificationService {
  bool enabled = true;
  bool exactAlarms = true;
  bool batteryExempt = true;

  final List<({int id, int minutesOfDay, Set<int> weekdays, String payload})>
  scheduled = [];
  final List<({int id, int minutesOfDay, String payload})> scheduledDaily = [];
  final List<({int id, DateTime scheduledAt, String payload})> scheduledOnce =
      [];
  final List<int> cancelled = [];
  final List<int> cancelledExact = [];

  /// When true, [scheduleWeekly] throws (the scheduling-failure path).
  bool scheduleFails = false;

  /// Throws for the next N schedule calls only (rollback tests).
  int failNextSchedules = 0;

  final StreamController<String?> tapsController =
      StreamController<String?>.broadcast();

  @override
  String? launchPayload;

  @override
  Stream<String?> get taps => tapsController.stream;

  @override
  Future<void> ensureInitialized() async {}

  @override
  Future<bool> areEnabled() async => enabled;

  @override
  Future<bool> requestPermission() async => enabled;

  int openSettingsCalls = 0;

  @override
  Future<void> openNotificationSettings() async {
    openSettingsCalls++;
  }

  @override
  Future<bool> canScheduleExactAlarms() async => exactAlarms;

  @override
  Future<bool> requestExactAlarms() async => exactAlarms;

  @override
  Future<bool> isBatteryOptimizationExempt() async => batteryExempt;

  @override
  Future<void> requestBatteryOptimizationExemption() async {
    batteryExempt = true;
  }

  @override
  Future<void> scheduleWeekly({
    required NotificationChannel channel,
    required int notificationId,
    required int minutesOfDay,
    required Set<int> weekdays,
    required String payload,
    required String title,
    required String body,
  }) async {
    if (failNextSchedules > 0) {
      failNextSchedules--;
      throw StateError('schedule failed');
    }
    if (scheduleFails) throw StateError('schedule failed');
    scheduled.add((
      id: notificationId,
      minutesOfDay: minutesOfDay,
      weekdays: weekdays,
      payload: payload,
    ));
  }

  @override
  Future<void> scheduleDaily({
    required NotificationChannel channel,
    required int notificationId,
    required int minutesOfDay,
    required String payload,
    required String title,
    required String body,
  }) async {
    _maybeFailSchedule();
    scheduledDaily.add((
      id: notificationId,
      minutesOfDay: minutesOfDay,
      payload: payload,
    ));
  }

  @override
  Future<void> scheduleOnce({
    required NotificationChannel channel,
    required int notificationId,
    required DateTime scheduledAt,
    required String payload,
    required String title,
    required String body,
  }) async {
    _maybeFailSchedule();
    scheduledOnce.add((
      id: notificationId,
      scheduledAt: scheduledAt,
      payload: payload,
    ));
  }

  void _maybeFailSchedule() {
    if (failNextSchedules > 0) {
      failNextSchedules--;
      throw StateError('schedule failed');
    }
    if (scheduleFails) throw StateError('schedule failed');
  }

  @override
  Future<void> cancelExact(int notificationId) async {
    cancelledExact.add(notificationId);
  }

  @override
  Future<void> cancel(int notificationId) async {
    cancelled.add(notificationId);
  }

  Future<void> dispose() => tapsController.close();
}

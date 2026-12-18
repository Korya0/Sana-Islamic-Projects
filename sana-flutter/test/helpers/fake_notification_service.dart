import 'dart:async';

import 'package:sana/core/services/notifications/notification_service.dart';

/// In-memory [NotificationService] for cubit and widget tests.
final class FakeNotificationService implements NotificationService {
  bool enabled = true;
  bool exactAlarms = true;
  bool batteryExempt = true;

  final List<({int id, int minutesOfDay, Set<int> weekdays, String payload})>
  scheduled = [];
  final List<int> cancelled = [];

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
  Future<void> cancel(int notificationId) async {
    cancelled.add(notificationId);
  }

  Future<void> dispose() => tapsController.close();
}

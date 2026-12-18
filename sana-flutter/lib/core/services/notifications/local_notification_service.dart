import 'dart:async';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, visibleForTesting;
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/services/notifications/notification_service.dart';

/// [NotificationService] backed by `flutter_local_notifications` and the
/// device time zone (approved 2026-12-17).
final class LocalNotificationService implements NotificationService {
  LocalNotificationService(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;
  final StreamController<String?> _taps = StreamController.broadcast();

  // Platform plumbing (technical, not user-visible).
  static const MethodChannel _batteryChannel = MethodChannel(
    'sana/battery_optimization',
  );
  static const String _batteryIsExemptMethod = 'isExempt';
  static const String _batteryRequestMethod = 'requestExemption';
  static const String _notificationIcon = 'ic_notification';

  /// One notification slot per weekday (1..7).
  static const int _slotsPerReminder = 7;

  bool _initialized = false;
  String? _launchPayload;

  /// Every reminder owns seven notification slots, one per weekday.
  @visibleForTesting
  static int slotId(int notificationId, int weekday) =>
      notificationId + weekday - 1;

  /// The next local date at [minutesOfDay] on [weekday], strictly after
  /// [now]. Built from calendar fields so DST shifts keep the wall time.
  @visibleForTesting
  static tz.TZDateTime nextOccurrence(
    tz.TZDateTime now,
    int weekday,
    int minutesOfDay,
  ) {
    final hour = minutesOfDay ~/ AppConstants.minutesPerHour;
    final minute = minutesOfDay % AppConstants.minutesPerHour;
    for (var i = 0; i <= 7; i++) {
      final candidate = tz.TZDateTime(
        now.location,
        now.year,
        now.month,
        now.day + i,
        hour,
        minute,
      );
      if (candidate.weekday == weekday && candidate.isAfter(now)) {
        return candidate;
      }
    }
    // Unreachable: a weekday always occurs within seven days.
    return tz.TZDateTime(
      now.location,
      now.year,
      now.month,
      now.day + 7,
      hour,
      minute,
    );
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      defaultTargetPlatform == TargetPlatform.android
      ? _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
      : null;

  bool get _isAndroid => defaultTargetPlatform == TargetPlatform.android;

  @override
  Stream<String?> get taps => _taps.stream;

  @override
  String? get launchPayload => _launchPayload;

  @override
  Future<void> ensureInitialized() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } on Object {
      // Keep the package default when the device zone is unavailable.
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_notificationIcon),
      ),
      onDidReceiveNotificationResponse: (response) =>
          _taps.add(response.payload),
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _launchPayload = launch?.notificationResponse?.payload;
    }
    _initialized = true;
  }

  @override
  Future<bool> areEnabled() async =>
      await _android?.areNotificationsEnabled() ?? true;

  @override
  Future<bool> requestPermission() async =>
      await _android?.requestNotificationsPermission() ?? true;

  @override
  Future<void> openNotificationSettings() async {
    await _android?.openAppNotificationSettings();
  }

  @override
  Future<bool> canScheduleExactAlarms() async =>
      await _android?.canScheduleExactNotifications() ?? true;

  @override
  Future<bool> requestExactAlarms() async =>
      await _android?.requestExactAlarmsPermission() ?? true;

  @override
  Future<bool> isBatteryOptimizationExempt() async {
    if (!_isAndroid) return true;
    return await _batteryChannel.invokeMethod<bool>(_batteryIsExemptMethod) ??
        true;
  }

  @override
  Future<void> requestBatteryOptimizationExemption() async {
    if (!_isAndroid) return;
    await _batteryChannel.invokeMethod<void>(_batteryRequestMethod);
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
    await cancel(notificationId);
    final now = tz.TZDateTime.now(tz.local);
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        channel.id,
        channel.name,
        channelDescription: channel.description,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
    );
    for (final weekday in weekdays) {
      await _plugin.zonedSchedule(
        id: slotId(notificationId, weekday),
        scheduledDate: nextOccurrence(now, weekday, minutesOfDay),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        title: title,
        body: body,
        payload: payload,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  @override
  Future<void> cancel(int notificationId) async {
    for (var weekday = 1; weekday <= _slotsPerReminder; weekday++) {
      await _plugin.cancel(id: slotId(notificationId, weekday));
    }
  }

  /// Releases the tap stream; the service lives as long as the app.
  Future<void> dispose() => _taps.close();
}

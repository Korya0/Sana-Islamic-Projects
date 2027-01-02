import 'dart:async';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb, visibleForTesting;
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'package:sana/core/constants/notification_keys.dart';
import 'package:sana/core/error/error_reporter.dart';
import 'package:sana/core/services/app_settings/app_settings_service.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/core/theme/colors/colors_light.dart';
import 'package:sana/core/utils/helpers/minutes_of_day.dart';

/// [NotificationService] backed by `flutter_local_notifications` and the
/// device time zone (approved 2026-12-17).
final class LocalNotificationService implements NotificationService {
  LocalNotificationService(
    this._plugin,
    this._appSettings, {
    this._errorReporter,
  });

  final FlutterLocalNotificationsPlugin _plugin;
  final AppSettingsService _appSettings;
  final ErrorReporter? _errorReporter;
  final StreamController<String?> _taps = StreamController.broadcast();

  // Platform plumbing (technical, not user-visible).
  static const MethodChannel _batteryChannel = MethodChannel(
    NotificationKeys.batteryChannelName,
  );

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
    final hour = MinutesOfDay.hour(minutesOfDay);
    final minute = MinutesOfDay.minute(minutesOfDay);
    for (var i = 0; i <= DateTime.daysPerWeek; i++) {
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
      now.day + DateTime.daysPerWeek,
      hour,
      minute,
    );
  }

  /// The next local occurrence of [minutesOfDay], strictly after [now].
  @visibleForTesting
  static tz.TZDateTime nextDailyOccurrence(
    tz.TZDateTime now,
    int minutesOfDay,
  ) {
    final hour = MinutesOfDay.hour(minutesOfDay);
    final minute = MinutesOfDay.minute(minutesOfDay);
    var candidate = tz.TZDateTime(
      now.location,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!candidate.isAfter(now)) {
      candidate = tz.TZDateTime(
        now.location,
        now.year,
        now.month,
        now.day + 1,
        hour,
        minute,
      );
    }
    return candidate;
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
      : null;

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Stream<String?> get taps => _taps.stream;

  @override
  String? get launchPayload => _launchPayload;

  @override
  Future<void> ensureInitialized() async {
    if (_initialized || kIsWeb) return;
    tz_data.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } on Object catch (error, stackTrace) {
      // Keep the package default when the device zone is unavailable.
      _errorReporter?.recordWarning(
        'LocalNotificationService: timezone lookup failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(
          NotificationKeys.notificationIcon,
        ),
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
    final android = _android;
    if (android != null) {
      await android.openAppNotificationSettings();
      return;
    }
    await _appSettings.openAppSettings();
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
    try {
      return await _batteryChannel.invokeMethod<bool>(
            NotificationKeys.batteryIsExemptMethod,
          ) ??
          true;
    } on Object catch (error, stackTrace) {
      _errorReporter?.recordHandledError(
        'LocalNotificationService: isBatteryOptimizationExempt failed',
        error: error,
        stackTrace: stackTrace,
      );
      return true;
    }
  }

  @override
  Future<void> requestBatteryOptimizationExemption() async {
    if (!_isAndroid) return;
    try {
      await _batteryChannel.invokeMethod<void>(
        NotificationKeys.batteryRequestExemptionMethod,
      );
    } on Object catch (error, stackTrace) {
      _errorReporter?.recordHandledError(
        'LocalNotificationService: requestBatteryOptimizationExemption failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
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
    if (kIsWeb) return;
    final now = tz.TZDateTime.now(tz.local);
    final details = _details(channel);
    try {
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
      // Cancel only weekday slots that are no longer selected so a mid-loop
      // scheduling failure never wipes existing alarms.
      for (
        var weekday = 1;
        weekday <= NotificationKeys.weeklySlotsPerReminder;
        weekday++
      ) {
        if (!weekdays.contains(weekday)) {
          await _plugin.cancel(id: slotId(notificationId, weekday));
        }
      }
    } on Object catch (error, stackTrace) {
      _errorReporter?.recordHandledError(
        'LocalNotificationService: scheduleWeekly failed',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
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
    if (kIsWeb) return;
    final now = tz.TZDateTime.now(tz.local);
    try {
      await _plugin.zonedSchedule(
        id: notificationId,
        scheduledDate: nextDailyOccurrence(now, minutesOfDay),
        notificationDetails: _details(channel),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        title: title,
        body: body,
        payload: payload,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } on Object catch (error, stackTrace) {
      _errorReporter?.recordHandledError(
        'LocalNotificationService: scheduleDaily failed',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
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
    if (kIsWeb) return;
    final scheduledTz = tz.TZDateTime.from(scheduledAt, tz.local);
    if (!scheduledTz.isAfter(tz.TZDateTime.now(tz.local))) return;
    try {
      await _plugin.zonedSchedule(
        id: notificationId,
        scheduledDate: scheduledTz,
        notificationDetails: _details(channel),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        title: title,
        body: body,
        payload: payload,
      );
    } on Object catch (error, stackTrace) {
      _errorReporter?.recordHandledError(
        'LocalNotificationService: scheduleOnce failed',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  NotificationDetails _details(NotificationChannel channel) =>
      NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          color: AppColorsLight.primary,
        ),
      );

  @override
  Future<void> cancelExact(int notificationId) async {
    if (kIsWeb) return;
    await _plugin.cancel(id: notificationId);
  }

  @override
  Future<void> cancel(int notificationId) async {
    if (kIsWeb) return;
    for (
      var weekday = 1;
      weekday <= NotificationKeys.weeklySlotsPerReminder;
      weekday++
    ) {
      await _plugin.cancel(id: slotId(notificationId, weekday));
    }
  }

  /// Releases the tap stream; the service lives as long as the app.
  Future<void> dispose() => _taps.close();
}

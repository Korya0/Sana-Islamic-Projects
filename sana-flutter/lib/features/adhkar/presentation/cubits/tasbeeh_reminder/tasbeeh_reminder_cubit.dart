import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/features/adhkar/domain/constants/tasbeeh_notification.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_reminder_settings.dart';
import 'package:sana/features/adhkar/domain/repositories/tasbeeh_reminder_repository.dart';
import 'package:sana/features/adhkar/domain/services/tasbeeh_reminder_schedule.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh_reminder/tasbeeh_reminder_state.dart';

/// Text and channel the view supplies to the reminder scheduler (l10n stays
/// out of the cubit, like the adhkar reminder flow).
typedef TasbeehReminderContent = ({
  NotificationChannel channel,
  String title,
  String body,
  String followUpTitle,
  String followUpBody,
});

/// Tasbih daily reminder (spec Part 5): one local reminder, auto-enabled on
/// opening the screen when permission is granted and the user did not turn it
/// off manually, with a same-day 2h follow-up cancelled by opening the app.
class TasbeehReminderCubit extends Cubit<TasbeehReminderState> {
  TasbeehReminderCubit({
    required this._repository,
    required this._notifications,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const TasbeehReminderLoading());

  final TasbeehReminderRepository _repository;
  final NotificationService _notifications;
  final DateTime Function() _now;

  Future<void> load() async {
    emit(const TasbeehReminderLoading());
    try {
      await _notifications.ensureInitialized();
      final settings = await _repository.read();
      final permission = await _notifications.areEnabled();
      final exact = await _notifications.canScheduleExactAlarms();
      final battery = await _notifications.isBatteryOptimizationExempt();
      if (isClosed) return;
      emit(
        TasbeehReminderReady(
          settings: settings,
          permissionGranted: permission,
          exactAlarmsAvailable: exact,
          batteryExempt: battery,
        ),
      );
    } on Object {
      if (isClosed) return;
      emit(
        const TasbeehReminderReady(
          settings: TasbeehReminderSettings(),
          permissionGranted: false,
          failure: UnknownFailure(),
        ),
      );
    }
  }

  /// Re-checks the platform flags after returning from system settings.
  Future<void> refreshPermissionFlags() async {
    final current = state;
    if (current is! TasbeehReminderReady) return;
    try {
      final permission = await _notifications.areEnabled();
      final exact = await _notifications.canScheduleExactAlarms();
      final battery = await _notifications.isBatteryOptimizationExempt();
      if (isClosed) return;
      emit(
        current.copyWith(
          permissionGranted: permission,
          exactAlarmsAvailable: exact,
          batteryExempt: battery,
        ),
      );
    } on Object {
      if (!isClosed) {
        emit(current.copyWith(failure: () => const UnknownFailure()));
      }
    }
  }

  Future<void> requestPermission() async {
    final current = state;
    if (current is! TasbeehReminderReady) return;
    try {
      final wasRequested = current.permissionRequested;
      final granted = await _notifications.requestPermission();
      if (isClosed) return;
      emit(
        current.copyWith(
          permissionGranted: granted,
          permissionRequested: true,
          // A second refusal means the system will not ask again.
          permissionFinalDenial: !granted && wasRequested,
        ),
      );
    } on Object {
      if (!isClosed) {
        emit(current.copyWith(failure: () => const UnknownFailure()));
      }
    }
  }

  Future<void> openNotificationSettings() =>
      _notifications.openNotificationSettings();

  Future<void> requestExactAlarms() async {
    final current = state;
    if (current is! TasbeehReminderReady) return;
    try {
      final available = await _notifications.requestExactAlarms();
      if (isClosed) return;
      emit(current.copyWith(exactAlarmsAvailable: available));
    } on Object {
      if (!isClosed) {
        emit(current.copyWith(failure: () => const UnknownFailure()));
      }
    }
  }

  Future<void> requestBatteryExemption() async {
    final current = state;
    if (current is! TasbeehReminderReady) return;
    try {
      await _notifications.requestBatteryOptimizationExemption();
      final exempt = await _notifications.isBatteryOptimizationExempt();
      if (isClosed) return;
      emit(current.copyWith(batteryExempt: exempt));
    } on Object {
      if (!isClosed) {
        emit(current.copyWith(failure: () => const UnknownFailure()));
      }
    }
  }

  /// Switches the reminder on/off. Turning it on without notification
  /// permission changes nothing (the view opens the guidance sheet instead).
  Future<bool> setEnabled(bool value, TasbeehReminderContent content) async {
    final current = state;
    if (current is! TasbeehReminderReady || current.isSaving) return false;
    if (value && !current.permissionGranted) return false;
    final next = current.settings.copyWith(enabled: value, manualOff: !value);
    if (next == current.settings) return true;
    return _applySettings(next, content);
  }

  /// Persists the switch and time together (the reminder sheet's Save),
  /// scheduling or cancelling as needed.
  Future<bool> saveSettings({
    required bool enabled,
    required int minutesOfDay,
    required TasbeehReminderContent content,
  }) async {
    final current = state;
    if (current is! TasbeehReminderReady || current.isSaving) return false;
    if (enabled && !current.permissionGranted) return false;
    final next = current.settings.copyWith(
      enabled: enabled,
      minutesOfDay: minutesOfDay,
      // Only an actual switch-off is a manual off; changing the time while
      // the reminder is already off must not block auto-enable later.
      manualOff: enabled
          ? false
          : (current.settings.enabled ? true : current.settings.manualOff),
    );
    if (next == current.settings) return true;
    return _applySettings(next, content);
  }

  Future<void> setTime(int minutesOfDay, TasbeehReminderContent content) async {
    final current = state;
    if (current is! TasbeehReminderReady || current.isSaving) return;
    if (minutesOfDay == current.settings.minutesOfDay) return;
    await _applySettings(
      current.settings.copyWith(minutesOfDay: minutesOfDay),
      content,
    );
  }

  /// Called when the tasbih screen opens: auto-enables after permission is
  /// granted (unless manually turned off) and re-arms the follow-up window.
  Future<void> syncOnOpen(TasbeehReminderContent content) async {
    final current = state;
    if (current is! TasbeehReminderReady) return;
    if (!current.permissionGranted) {
      await _cancelAll();
      return;
    }
    if (!current.settings.manualOff &&
        !current.settings.enabled &&
        current.permissionGranted) {
      await setEnabled(true, content);
      return;
    }
    if (current.settings.enabled) await _reschedule(current.settings, content);
  }

  /// Called on app resume: refreshes the flags and re-evaluates the follow-up
  /// (opening the app after the first reminder cancels that day's follow-up).
  Future<void> onResume(TasbeehReminderContent content) async {
    await refreshPermissionFlags();
    final current = state;
    if (current is! TasbeehReminderReady) return;
    if (!current.permissionGranted) {
      await _cancelAll();
      return;
    }
    if (!current.settings.manualOff &&
        !current.settings.enabled &&
        current.permissionGranted) {
      await setEnabled(true, content);
      return;
    }
    if (current.settings.enabled) await _reschedule(current.settings, content);
  }

  Future<bool> _applySettings(
    TasbeehReminderSettings next,
    TasbeehReminderContent content,
  ) async {
    final current = state;
    if (current is! TasbeehReminderReady) return false;
    final previous = current.settings;
    emit(current.copyWith(settings: next, isSaving: true, failure: () => null));
    final write = await _repository.write(next);
    if (isClosed) return false;
    if (write is FailureResult<void>) {
      final latest = state;
      if (latest is TasbeehReminderReady) {
        emit(
          latest.copyWith(
            settings: previous,
            isSaving: false,
            failure: () => write.failure,
          ),
        );
      }
      return false;
    }
    try {
      if (next.enabled && !current.permissionGranted) {
        await _cancelAll();
      } else {
        await _reschedule(next, content);
      }
    } on Object {
      try {
        await _cancelAll();
      } on Object {
        // Keep going: the saved state is restored below.
      }
      try {
        if (previous.enabled) await _scheduleDaily(previous, content);
      } on Object {
        // Best effort: the saved state is restored below.
      }
      try {
        await _repository.write(previous);
      } on Object {
        // The visible state still rolls back.
      }
      if (!isClosed) {
        final latest = state;
        if (latest is TasbeehReminderReady) {
          emit(
            latest.copyWith(
              settings: previous,
              isSaving: false,
              failure: () => const UnknownFailure(),
            ),
          );
        }
      }
      return false;
    }
    if (!isClosed) {
      final latest = state;
      if (latest is TasbeehReminderReady) {
        emit(latest.copyWith(settings: next, isSaving: false));
      }
    }
    return true;
  }

  Future<void>? _rescheduleFuture;

  Future<void> _reschedule(
    TasbeehReminderSettings settings,
    TasbeehReminderContent content,
  ) async {
    final running = _rescheduleFuture;
    if (running != null) {
      try {
        await running;
      } on Object {
        // The next run still gets a chance.
      }
    }
    final future = _runReschedule(settings, content);
    _rescheduleFuture = future;
    try {
      await future;
    } finally {
      if (identical(_rescheduleFuture, future)) _rescheduleFuture = null;
    }
  }

  Future<void> _runReschedule(
    TasbeehReminderSettings settings,
    TasbeehReminderContent content,
  ) async {
    await _cancelAll();
    if (!settings.enabled) return;
    await _scheduleDaily(settings, content);
    final followUp = nextTasbeehFollowUp(_now(), settings.minutesOfDay);
    if (followUp == null) return;
    await _notifications.scheduleOnce(
      channel: content.channel,
      notificationId: TasbeehNotification.followUpId,
      scheduledAt: followUp,
      payload: TasbeehNotification.payload,
      title: content.followUpTitle,
      body: content.followUpBody,
    );
  }

  Future<void> _scheduleDaily(
    TasbeehReminderSettings settings,
    TasbeehReminderContent content,
  ) => _notifications.scheduleDaily(
    channel: content.channel,
    notificationId: TasbeehNotification.mainId,
    minutesOfDay: settings.minutesOfDay,
    payload: TasbeehNotification.payload,
    title: content.title,
    body: content.body,
  );

  Future<void> _cancelAll() async {
    await _notifications.cancelExact(TasbeehNotification.mainId);
    await _notifications.cancelExact(TasbeehNotification.followUpId);
  }
}

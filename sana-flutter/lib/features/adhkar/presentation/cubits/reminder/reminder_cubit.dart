import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_category_slugs.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_notification.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_weekdays.dart';
import 'package:sana/features/adhkar/domain/entities/reminder_data.dart';
import 'package:sana/features/adhkar/domain/repositories/reminders_repository.dart';
import 'package:sana/features/adhkar/presentation/cubits/reminder/reminder_state.dart';

/// Reminder sheet logic (spec Part 4): drafts per variant, then the ordered
/// persistence rules of lines 109-110 (store before scheduling, record
/// before cancelling, with the previous state restored on failure).
class ReminderCubit extends Cubit<ReminderState> {
  ReminderCubit({required this._repository, required this._notifications})
    : super(const ReminderLoading());
  final RemindersRepository _repository;
  final NotificationService _notifications;

  Future<void> load(String categoryKey) async {
    emit(const ReminderLoading());
    try {
      await _notifications.ensureInitialized();
      final data = await _repository.read();
      final enabled = await _notifications.areEnabled();
      final exact = await _notifications.canScheduleExactAlarms();
      final exempt = await _notifications.isBatteryOptimizationExempt();
      if (isClosed) return;
      emit(
        _readyFor(
          categoryKey,
          data,
          permissionGranted: enabled,
          exactAlarmsAvailable: exact,
          batteryExempt: exempt,
        ),
      );
    } on Object {
      // A platform-channel failure is shown, never ignored (line 113).
      if (!isClosed) emit(const ReminderFailed(UnknownFailure()));
    }
  }

  void setTime(ReminderVariant? variant, int minutesOfDay) {
    final current = state;
    if (current is! ReminderReady) return;
    _updateDraft(
      current,
      current.draftFor(variant).copyWith(minutesOfDay: minutesOfDay),
    );
  }

  void toggleWeekday(ReminderVariant? variant, int weekday) {
    final current = state;
    if (current is! ReminderReady) return;
    final draft = current.draftFor(variant);
    final days = {...draft.weekdays};
    if (!days.remove(weekday)) days.add(weekday);
    _updateDraft(current, draft.copyWith(weekdays: days));
  }

  void _updateDraft(ReminderReady current, ReminderDraft updated) {
    emit(
      current.copyWith(
        drafts: [
          for (final draft in current.drafts)
            draft.variant == updated.variant ? updated : draft,
        ],
      ),
    );
  }

  /// Re-checks the platform flags after returning from system settings
  /// (the battery or exact-alarm page).
  Future<void> refreshPermissionFlags() async {
    final current = state;
    if (current is! ReminderReady) return;
    try {
      final enabled = await _notifications.areEnabled();
      final exact = await _notifications.canScheduleExactAlarms();
      final exempt = await _notifications.isBatteryOptimizationExempt();
      if (isClosed) return;
      final unchanged =
          enabled == current.permissionGranted &&
          exact == current.exactAlarmsAvailable &&
          exempt == current.batteryExempt;
      if (unchanged) return;
      emit(
        current.copyWith(
          permissionGranted: enabled,
          exactAlarmsAvailable: exact,
          batteryExempt: exempt,
        ),
      );
    } on Object {
      if (!isClosed) emit(current.copyWith(failure: const UnknownFailure()));
    }
  }

  /// Asks for the notification permission and re-emits the fresh state.
  Future<void> requestPermission() async {
    final current = state;
    if (current is! ReminderReady) return;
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
      if (!isClosed) emit(current.copyWith(failure: const UnknownFailure()));
    }
  }

  /// Opens this app's notification settings after a final denial.
  Future<void> openNotificationSettings() =>
      _notifications.openNotificationSettings();

  /// Opens the exact-alarm permission and re-emits the fresh state.
  Future<void> requestExactAlarms() async {
    final current = state;
    if (current is! ReminderReady) return;
    try {
      final available = await _notifications.requestExactAlarms();
      if (isClosed) return;
      emit(current.copyWith(exactAlarmsAvailable: available));
    } on Object {
      if (!isClosed) emit(current.copyWith(failure: const UnknownFailure()));
    }
  }

  /// Opens the battery-optimization request and re-emits the fresh state.
  Future<void> requestBatteryExemption() async {
    final current = state;
    if (current is! ReminderReady) return;
    try {
      await _notifications.requestBatteryOptimizationExemption();
      final exempt = await _notifications.isBatteryOptimizationExempt();
      if (isClosed) return;
      emit(current.copyWith(batteryExempt: exempt));
    } on Object {
      if (!isClosed) emit(current.copyWith(failure: const UnknownFailure()));
    }
  }

  /// Stores the drafts, then schedules them (line 109): a scheduling
  /// failure restores the previous payload and cancels the new schedules.
  Future<Result<void>> save({
    required NotificationChannel channel,
    required String title,
    required String body,
  }) async {
    final current = state;
    if (current is! ReminderReady || !current.canSave) {
      return const Success<void>(null);
    }
    if (!current.permissionGranted) {
      final granted = await _notifications.requestPermission();
      if (isClosed) return const Success<void>(null);
      if (!granted) {
        emit(current.copyWith(permissionGranted: false));
        return const FailureResult<void>(UnknownFailure());
      }
      emit(current.copyWith(permissionGranted: true));
    }
    final ready = state as ReminderReady;
    emit(ready.copyWith(isSaving: true));
    final previous = await _repository.read();
    var data = previous;
    final touched = <ReminderRecord>[];
    final cleared = <ReminderRecord>[];
    for (final draft in ready.drafts) {
      final existing = _recordOf(
        previous.recordsFor(ready.categoryKey),
        draft.variant,
      );
      if (!draft.hasTime) {
        if (existing != null) cleared.add(existing);
        continue;
      }
      var id = draft.notificationId;
      if (id == null) {
        final (next, taken) = data.takeNotificationId();
        data = next;
        id = taken;
      }
      touched.add(
        ReminderRecord(
          categoryKey: ready.categoryKey,
          notificationId: id,
          minutesOfDay: draft.minutesOfDay!,
          weekdays: draft.weekdays,
          variant: draft.variant,
        ),
      );
    }
    data = data.replaceFor(ready.categoryKey, touched);
    final write = await _repository.write(data);
    if (write is FailureResult<void>) {
      if (!isClosed) emit(ready.copyWith(isSaving: false));
      return write;
    }
    try {
      for (final record in cleared) {
        await _notifications.cancel(record.notificationId);
      }
      for (final record in touched) {
        await _schedule(channel, record, title: title, body: body);
      }
    } on Object {
      await _repository.write(previous);
      for (final record in touched) {
        await _notifications.cancel(record.notificationId);
      }
      // Put the previous reminders' schedules back (line 109).
      for (final record in previous.recordsFor(ready.categoryKey)) {
        try {
          await _schedule(channel, record, title: title, body: body);
        } on Object {
          // Best effort: the record is restored and reschedules later.
        }
      }
      if (!isClosed) {
        emit(
          _readyFor(
            ready.categoryKey,
            previous,
            permissionGranted: ready.permissionGranted,
            exactAlarmsAvailable: ready.exactAlarmsAvailable,
            batteryExempt: ready.batteryExempt,
          ).copyWith(failure: const UnknownFailure()),
        );
      }
      return const FailureResult<void>(UnknownFailure());
    }
    if (!isClosed) emit(_readyFor(ready.categoryKey, data));
    return const Success<void>(null);
  }

  /// Removes the record first, then cancels (line 110): a failed delete
  /// leaves the notification untouched. Works while permission is denied.
  Future<Result<void>> remove(ReminderVariant? variant) async {
    final current = state;
    if (current is! ReminderReady || current.isSaving) {
      return const Success<void>(null);
    }
    final id = current.draftFor(variant).notificationId;
    if (id == null) return const Success<void>(null);
    emit(current.copyWith(isSaving: true));
    final previous = await _repository.read();
    final next = previous.removeRecord(current.categoryKey, variant);
    final write = await _repository.write(next);
    if (write is FailureResult<void>) {
      if (!isClosed) emit(current.copyWith(isSaving: false));
      return write;
    }
    try {
      await _notifications.cancel(id);
    } on Object {
      // Cancelling is best-effort; the record is already gone.
    }
    if (!isClosed) {
      emit(
        _readyFor(
          current.categoryKey,
          next,
          permissionGranted: current.permissionGranted,
          exactAlarmsAvailable: current.exactAlarmsAvailable,
          batteryExempt: current.batteryExempt,
        ),
      );
    }
    return const Success<void>(null);
  }

  /// Category deleted: its reminders go for good (spec Part 4, line 108).
  /// Restoring a built-in never brings them back because they are gone.
  Future<void> categoryDeleted(String categoryKey) async {
    final previous = await _repository.read();
    final records = previous.recordsFor(categoryKey);
    if (records.isEmpty) return;
    final write = await _repository.write(previous.without(categoryKey));
    if (write is FailureResult<void>) return;
    for (final record in records) {
      await _notifications.cancel(record.notificationId);
    }
  }

  Future<void> _schedule(
    NotificationChannel channel,
    ReminderRecord record, {
    required String title,
    required String body,
  }) => _notifications.scheduleWeekly(
    channel: channel,
    notificationId: record.notificationId,
    minutesOfDay: record.minutesOfDay,
    weekdays: record.weekdays,
    payload: AdhkarNotification.payloadFor(record.categoryKey),
    title: title,
    body: body,
  );

  ReminderRecord? _recordOf(
    List<ReminderRecord> records,
    ReminderVariant? variant,
  ) {
    for (final record in records) {
      if (record.variant == variant) return record;
    }
    return null;
  }

  ReminderReady _readyFor(
    String categoryKey,
    RemindersData data, {
    bool permissionGranted = true,
    bool exactAlarmsAvailable = true,
    bool batteryExempt = true,
    Failure? failure,
  }) {
    final variants = categoryKey == AdhkarCategorySlugs.morningEvening
        ? const <ReminderVariant?>[
            ReminderVariant.morning,
            ReminderVariant.evening,
          ]
        : const <ReminderVariant?>[null];
    final records = data.recordsFor(categoryKey);
    final drafts = [
      for (final variant in variants)
        () {
          final record = _recordOf(records, variant);
          return ReminderDraft(
            variant: variant,
            minutesOfDay: record?.minutesOfDay,
            weekdays: record?.weekdays ?? AdhkarWeekdays.all,
            notificationId: record?.notificationId,
          );
        }(),
    ];
    return ReminderReady(
      categoryKey: categoryKey,
      drafts: drafts,
      initial: drafts,
      permissionGranted: permissionGranted,
      exactAlarmsAvailable: exactAlarmsAvailable,
      batteryExempt: batteryExempt,
      budgetFull: !data.canAdd(categoryKey),
      failure: failure,
    );
  }
}

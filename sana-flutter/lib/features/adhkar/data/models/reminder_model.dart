import 'package:sana/features/adhkar/data/constants/reminder_keys.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_weekdays.dart';
import 'package:sana/features/adhkar/domain/entities/reminder_data.dart';
import 'package:sana/features/adhkar/domain/validators/reminders_validators.dart';

/// Manual JSON for the reminders payload (spec Part 4): every field is
/// decoded tolerantly, so one corrupt record never takes the others down.
abstract final class ReminderModel {
  static Map<String, Object?> toJson(RemindersData data) => {
    ReminderKeys.recordsField: [
      for (final record in data.records)
        {
          ReminderKeys.categoryKeyField: record.categoryKey,
          ReminderKeys.notificationIdField: record.notificationId,
          ReminderKeys.minutesOfDayField: record.minutesOfDay,
          ReminderKeys.weekdaysField: record.weekdays.toList(),
          if (record.variant != null)
            ReminderKeys.variantField: record.variant!.name,
        },
    ],
    ReminderKeys.nextNotificationIdField: data.nextNotificationId,
  };

  static RemindersData fromJson(Map<String, Object?> json) {
    final records = <ReminderRecord>[];
    final rawRecords = json[ReminderKeys.recordsField];
    if (rawRecords is List) {
      for (final entry in rawRecords) {
        final record = _record(entry);
        if (record != null) records.add(record);
      }
    }
    var nextId =
        _positiveInt(json[ReminderKeys.nextNotificationIdField]) ??
        RemindersData.firstNotificationId;
    final maxId = records.fold<int>(
      0,
      (max, r) => r.notificationId > max ? r.notificationId : max,
    );
    if (nextId <= maxId) nextId = maxId + RemindersData.idStep;
    return RemindersData(records: records, nextNotificationId: nextId);
  }

  static ReminderRecord? _record(Object? entry) {
    if (entry is! Map) return null;
    final categoryKey = entry[ReminderKeys.categoryKeyField];
    final notificationId = _positiveInt(
      entry[ReminderKeys.notificationIdField],
    );
    final minutes = entry[ReminderKeys.minutesOfDayField];
    if (categoryKey is! String || categoryKey.isEmpty) return null;
    if (notificationId == null) return null;
    if (minutes is! int || !RemindersValidators.isValidTime(minutes)) {
      return null;
    }
    final rawWeekdays = entry[ReminderKeys.weekdaysField];
    final weekdays = <int>{
      if (rawWeekdays is List)
        for (final day in rawWeekdays)
          if (day is int && AdhkarWeekdays.isValid(day)) day,
    };
    if (weekdays.isEmpty) return null;
    final rawVariant = entry[ReminderKeys.variantField];
    final variant = ReminderVariant.values
        .where((value) => value.name == rawVariant)
        .firstOrNull;
    return ReminderRecord(
      categoryKey: categoryKey,
      notificationId: notificationId,
      minutesOfDay: minutes,
      weekdays: weekdays,
      variant: variant,
    );
  }

  static int? _positiveInt(Object? value) =>
      value is int && value > 0 ? value : null;
}

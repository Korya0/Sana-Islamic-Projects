import 'package:sana/features/adhkar/data/constants/reminder_keys.dart';
import 'package:sana/features/adhkar/data/models/json_parse_helpers.dart';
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
            ReminderKeys.variantField: record.variant!.key,
        },
    ],
    ReminderKeys.nextNotificationIdField: data.nextNotificationId,
  };

  static RemindersData fromJson(Map<String, Object?> json) {
    final records = parseObjectList(json[ReminderKeys.recordsField], _record);
    var nextId =
        positiveStrictIntOrNull(json[ReminderKeys.nextNotificationIdField]) ??
        RemindersData.firstNotificationId;
    final maxId = records.fold<int>(
      0,
      (max, r) => r.notificationId > max ? r.notificationId : max,
    );
    if (nextId <= maxId) nextId = maxId + RemindersData.idStep;
    return RemindersData(records: records, nextNotificationId: nextId);
  }

  static ReminderRecord? _record(Map<String, dynamic> entry) {
    final categoryKey = entry[ReminderKeys.categoryKeyField];
    final notificationId = positiveStrictIntOrNull(
      entry[ReminderKeys.notificationIdField],
    );
    final minutes = strictIntOrNull(entry[ReminderKeys.minutesOfDayField]);
    if (categoryKey is! String || categoryKey.isEmpty) return null;
    if (notificationId == null) return null;
    if (minutes == null || !RemindersValidators.isValidTime(minutes)) {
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
    final variant = ReminderVariant.fromKey(rawVariant);
    return ReminderRecord(
      categoryKey: categoryKey,
      notificationId: notificationId,
      minutesOfDay: minutes,
      weekdays: weekdays,
      variant: variant,
    );
  }
}

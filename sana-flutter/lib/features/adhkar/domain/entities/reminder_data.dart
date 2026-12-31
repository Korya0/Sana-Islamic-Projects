import 'package:sana/core/utils/helpers/minutes_of_day.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';

/// One saved reminder schedule (spec Part 4): a category, a local time,
/// the repeating weekdays, and the notification id it owns.
class ReminderRecord {
  const ReminderRecord({
    required this.categoryKey,
    required this.notificationId,
    required this.minutesOfDay,
    required this.weekdays,
  });

  final String categoryKey;

  /// Base notification id: the service owns seven weekday slots from it.
  final int notificationId;

  /// Minutes from local midnight (0..1439).
  final int minutesOfDay;

  /// [DateTime.weekday] values (1 = Monday .. 7 = Sunday).
  final Set<int> weekdays;

  int get hour => MinutesOfDay.hour(minutesOfDay);

  int get minute => MinutesOfDay.minute(minutesOfDay);

  bool get repeatsEveryDay => weekdays.length == DateTime.daysPerWeek;

  ReminderRecord copyWith({
    int? notificationId,
    int? minutesOfDay,
    Set<int>? weekdays,
  }) => ReminderRecord(
    categoryKey: categoryKey,
    notificationId: notificationId ?? this.notificationId,
    minutesOfDay: minutesOfDay ?? this.minutesOfDay,
    weekdays: weekdays ?? this.weekdays,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReminderRecord &&
          other.categoryKey == categoryKey &&
          other.notificationId == notificationId &&
          other.minutesOfDay == minutesOfDay &&
          other.weekdays.length == weekdays.length &&
          other.weekdays.containsAll(weekdays);

  @override
  int get hashCode => Object.hash(
    categoryKey,
    notificationId,
    minutesOfDay,
    Object.hashAllUnordered(weekdays),
  );
}

/// The whole reminders payload, persisted as one value.
class RemindersData {
  const RemindersData({
    this.records = const [],
    this.nextNotificationId = firstNotificationId,
  });

  /// First base id; each reminder owns [idStep] ids (seven weekdays + one
  /// gap so blocks never touch).
  static const int firstNotificationId = 1000;
  static const int idStep = 8;

  final List<ReminderRecord> records;

  /// Base id for the next added reminder.
  final int nextNotificationId;

  /// Records of [categoryKey]: at most one per category.
  List<ReminderRecord> recordsFor(String categoryKey) => [
    for (final record in records)
      if (record.categoryKey == categoryKey) record,
  ];

  /// Categories holding at least one reminder.
  Set<String> get categoryKeys => {
    for (final record in records) record.categoryKey,
  };

  /// Whether [categoryKey] may still get a reminder: it already has one,
  /// or fewer than [AdhkarLimits.reminderCategoryMax] categories do.
  bool canAdd(String categoryKey) =>
      categoryKeys.contains(categoryKey) ||
      categoryKeys.length < AdhkarLimits.reminderCategoryMax;

  /// Replaces every record of [categoryKey] with [replacement].
  RemindersData replaceFor(
    String categoryKey,
    List<ReminderRecord> replacement,
  ) => RemindersData(
    records: [
      for (final record in records)
        if (record.categoryKey != categoryKey) record,
      ...replacement,
    ],
    nextNotificationId: nextNotificationId,
  );

  /// Removes all records of [categoryKey] (category deleted or reminder
  /// removed).
  RemindersData without(String categoryKey) =>
      replaceFor(categoryKey, const []);

  /// Consumes the next base id and returns the data with it bumped.
  (RemindersData, int) takeNotificationId() => (
    RemindersData(
      records: records,
      nextNotificationId: nextNotificationId + idStep,
    ),
    nextNotificationId,
  );
}

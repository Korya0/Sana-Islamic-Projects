import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/domain/constants/adhkar_weekdays.dart';
import 'package:sana/features/adhkar/domain/entities/reminder_data.dart';
import 'package:sana/features/adhkar/domain/validators/reminders_validators.dart';

void main() {
  const morning = ReminderRecord(
    categoryKey: 'morning_evening',
    notificationId: 1000,
    minutesOfDay: 7 * 60,
    weekdays: AdhkarWeekdays.all,
    variant: ReminderVariant.morning,
  );
  const evening = ReminderRecord(
    categoryKey: 'morning_evening',
    notificationId: 1008,
    minutesOfDay: 19 * 60,
    weekdays: {DateTime.saturday},
    variant: ReminderVariant.evening,
  );
  const sleep = ReminderRecord(
    categoryKey: 'sleep',
    notificationId: 1016,
    minutesOfDay: 22 * 60,
    weekdays: AdhkarWeekdays.all,
  );

  group('RemindersData', () {
    test('recordsFor returns only that category', () {
      const data = RemindersData(records: [morning, evening, sleep]);

      expect(data.recordsFor('morning_evening'), [morning, evening]);
      expect(data.recordsFor('missing'), isEmpty);
    });

    test('the combined morning/evening category counts once', () {
      const data = RemindersData(records: [morning, evening]);

      expect(data.categoryKeys, {'morning_evening'});
    });

    test('canAdd is false at five categories but true for an existing one', () {
      final data = RemindersData(
        records: [
          for (var i = 0; i < 5; i++)
            ReminderRecord(
              categoryKey: 'category_$i',
              notificationId: 1000 + i * RemindersData.idStep,
              minutesOfDay: 60,
              weekdays: const {DateTime.monday},
            ),
        ],
      );

      expect(data.canAdd('category_0'), isTrue);
      expect(data.canAdd('category_5'), isFalse);

      final four = data.without('category_4');

      expect(four.canAdd('category_5'), isTrue);
    });

    test('replaceFor swaps every record of one category and keeps others', () {
      const data = RemindersData(records: [morning, evening, sleep]);

      final replaced = data.replaceFor('morning_evening', [
        morning.copyWith(minutesOfDay: 8 * 60),
      ]);

      expect(replaced.recordsFor('morning_evening'), hasLength(1));
      expect(replaced.recordsFor('morning_evening').single.minutesOfDay, 480);
      expect(replaced.recordsFor('sleep'), [sleep]);
    });

    test('without drops the category entirely', () {
      const data = RemindersData(records: [morning, evening, sleep]);

      expect(data.without('morning_evening').categoryKeys, {'sleep'});
    });

    test('takeNotificationId hands out spaced ids', () {
      const data = RemindersData();

      final (next, id) = data.takeNotificationId();

      expect(id, RemindersData.firstNotificationId);
      expect(next.nextNotificationId, 1008);
      final (_, second) = next.takeNotificationId();
      expect(second, 1008);
    });
  });

  group('RemindersValidators', () {
    test('a chosen time and one weekday is a valid schedule', () {
      expect(
        RemindersValidators.validSchedule(
          minutesOfDay: 7 * 60 + 30,
          weekdays: const {DateTime.saturday},
        ),
        isTrue,
      );
    });

    test('no time yet is invalid (empty until the user picks)', () {
      expect(
        RemindersValidators.validSchedule(
          minutesOfDay: null,
          weekdays: AdhkarWeekdays.all,
        ),
        isFalse,
      );
    });

    test('no weekday is invalid', () {
      expect(
        RemindersValidators.validSchedule(minutesOfDay: 60, weekdays: const {}),
        isFalse,
      );
    });

    test('a time outside the day or a bad weekday is invalid', () {
      expect(RemindersValidators.isValidTime(-1), isFalse);
      expect(RemindersValidators.isValidTime(24 * 60), isFalse);
      expect(RemindersValidators.isValidWeekdays({0}), isFalse);
      expect(RemindersValidators.isValidWeekdays({8}), isFalse);
    });
  });

  test('the display order is Saturday-first with every day once', () {
    expect(AdhkarWeekdays.saturdayFirst.first, DateTime.saturday);
    expect(AdhkarWeekdays.saturdayFirst.last, DateTime.friday);
    expect(AdhkarWeekdays.saturdayFirst.toSet(), AdhkarWeekdays.all);
    expect(AdhkarWeekdays.saturdayFirst, hasLength(7));
  });
}

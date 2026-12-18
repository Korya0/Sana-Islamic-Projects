import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_weekdays.dart';
import 'package:sana/features/adhkar/domain/entities/reminder_data.dart';
import 'package:sana/features/adhkar/presentation/cubits/reminder/reminder_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/reminder/reminder_state.dart';

import '../../../../helpers/fake_notification_service.dart';
import '../../../../helpers/fake_reminders_repository.dart';

void main() {
  const channel = NotificationChannel(
    id: 'adhkar_reminders',
    name: 'تذكيرات الأذكار',
    description: 'إشعارات تذكير قراءة الأذكار',
  );
  const savedRecord = ReminderRecord(
    categoryKey: 'sleep',
    notificationId: 1000,
    minutesOfDay: 60,
    weekdays: {DateTime.monday},
  );

  late FakeRemindersRepository repository;
  late FakeNotificationService notifications;
  late ReminderCubit cubit;

  setUp(() {
    repository = FakeRemindersRepository();
    notifications = FakeNotificationService();
    cubit = ReminderCubit(repository: repository, notifications: notifications);
    addTearDown(cubit.close);
    addTearDown(notifications.dispose);
  });

  ReminderReady ready() => cubit.state as ReminderReady;

  Future<Result<void>> save() => cubit.save(
    channel: channel,
    title: 'حان وقت الأذكار',
    body: 'افتح القسم',
  );

  test('a new reminder starts empty with every weekday selected', () async {
    await cubit.load('sleep');

    expect(ready().drafts.single.minutesOfDay, isNull);
    expect(ready().drafts.single.weekdays, AdhkarWeekdays.all);
    expect(ready().canSave, isFalse);
  });

  test('load fills the draft from the saved record', () async {
    repository.data = const RemindersData(records: [savedRecord]);

    await cubit.load('sleep');

    expect(ready().drafts.single.minutesOfDay, 60);
    expect(ready().drafts.single.weekdays, {DateTime.monday});
    expect(ready().canSave, isFalse);
  });

  test('a chosen time enables save until no weekday is left', () async {
    await cubit.load('sleep');

    cubit.setTime(null, 90);

    expect(ready().canSave, isTrue);

    for (final day in AdhkarWeekdays.all) {
      cubit.toggleWeekday(null, day);
    }

    expect(ready().canSave, isFalse);
  });

  test('save stores the record and then schedules it', () async {
    await cubit.load('sleep');
    cubit.setTime(null, 90);

    final result = await save();

    expect(result, isA<Success<void>>());
    final record = repository.data.records.single;
    expect(record.minutesOfDay, 90);
    expect(notifications.scheduled.single.id, record.notificationId);
    expect(notifications.scheduled.single.payload, 'adhkar/sleep');
    expect(ready().canSave, isFalse);
  });

  test('a scheduling failure restores the previous payload', () async {
    notifications.scheduleFails = true;
    await cubit.load('sleep');
    cubit.setTime(null, 90);

    final result = await save();

    expect(result, isA<FailureResult<void>>());
    expect(repository.data.records, isEmpty);
    expect(notifications.cancelled, contains(1000));
    expect(ready().failure, isA<UnknownFailure>());
  });

  test('a denied permission blocks saving', () async {
    notifications.enabled = false;
    await cubit.load('sleep');
    cubit.setTime(null, 90);

    expect(ready().canSave, isFalse);
    final result = await save();

    expect(result, isA<Success<void>>());
    expect(repository.data.records, isEmpty);
    expect(notifications.scheduled, isEmpty);
    expect(ready().permissionGranted, isFalse);
  });

  test('a failed edit puts the previous schedule back', () async {
    repository.data = const RemindersData(records: [savedRecord]);
    await cubit.load('sleep');
    cubit.setTime(null, 120);
    notifications.failNextSchedules = 1;

    final result = await save();

    expect(result, isA<FailureResult<void>>());
    expect(repository.data.records.single.minutesOfDay, 60);
    // After the failed new schedule, the old one was restored.
    expect(notifications.scheduled.last.minutesOfDay, 60);
  });

  test('a sixth category cannot save past the budget', () async {
    repository.data = RemindersData(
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
    await cubit.load('new_category');
    cubit.setTime(null, 90);

    expect(ready().budgetFull, isTrue);
    expect(ready().canSave, isFalse);
    await save();

    expect(repository.data.records, hasLength(5));
    expect(notifications.scheduled, isEmpty);
  });

  test('remove deletes the record then cancels the notification', () async {
    repository.data = const RemindersData(records: [savedRecord]);
    await cubit.load('sleep');

    final result = await cubit.remove(null);

    expect(result, isA<Success<void>>());
    expect(repository.data.records, isEmpty);
    expect(notifications.cancelled, [1000]);
  });

  test('a failed delete keeps the record and the schedule', () async {
    repository.data = const RemindersData(records: [savedRecord]);
    await cubit.load('sleep');
    repository.writeFailure = const UnknownFailure();

    final result = await cubit.remove(null);

    expect(result, isA<FailureResult<void>>());
    expect(repository.data.records, hasLength(1));
    expect(notifications.cancelled, isEmpty);
  });

  test('deleting a category removes its records and cancels them', () async {
    const evening = ReminderRecord(
      categoryKey: 'morning_evening',
      notificationId: 1008,
      minutesOfDay: 19 * 60,
      weekdays: {DateTime.saturday},
      variant: ReminderVariant.evening,
    );
    const morning = ReminderRecord(
      categoryKey: 'morning_evening',
      notificationId: 1000,
      minutesOfDay: 7 * 60,
      weekdays: {DateTime.saturday},
      variant: ReminderVariant.morning,
    );
    const other = ReminderRecord(
      categoryKey: 'sleep',
      notificationId: 1016,
      minutesOfDay: 22 * 60,
      weekdays: {DateTime.friday},
    );
    repository.data = const RemindersData(records: [morning, evening, other]);

    await cubit.categoryDeleted('morning_evening');

    expect(repository.data.records, [other]);
    expect(notifications.cancelled, [1000, 1008]);
  });
}

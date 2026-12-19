import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/features/adhkar/domain/constants/tasbeeh_notification.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_reminder_settings.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh_reminder/tasbeeh_reminder_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh_reminder/tasbeeh_reminder_state.dart';

import '../../../../helpers/fake_notification_service.dart';
import '../../../../helpers/fake_tasbeeh_reminder_repository.dart';

void main() {
  late FakeTasbeehReminderRepository repository;
  late FakeNotificationService notifications;
  late DateTime clock;

  const content = (
    channel: NotificationChannel(
      id: 'test_channel',
      name: 'تذكير',
      description: 'وصف',
    ),
    title: 'عنوان',
    body: 'نص',
    followUpTitle: 'متابعة',
    followUpBody: 'نص المتابعة',
  );

  setUp(() {
    repository = FakeTasbeehReminderRepository();
    notifications = FakeNotificationService();
    clock = DateTime(2026, 12, 19, 10);
  });

  TasbeehReminderCubit makeCubit() => TasbeehReminderCubit(
    repository: repository,
    notifications: notifications,
    now: () => clock,
  );

  Future<TasbeehReminderCubit> loaded() async {
    final cubit = makeCubit();
    await cubit.load();
    return cubit;
  }

  test('load reads settings and the platform flags', () async {
    notifications.enabled = false;
    notifications.exactAlarms = false;
    notifications.batteryExempt = false;
    final cubit = await loaded();
    addTearDown(cubit.close);

    final state = cubit.state as TasbeehReminderReady;
    expect(state.settings, const TasbeehReminderSettings());
    expect(state.permissionGranted, isFalse);
    expect(state.exactAlarmsAvailable, isFalse);
    expect(state.batteryExempt, isFalse);
    expect(state.blocked, isTrue);
  });

  test('enabling schedules the daily reminder and today follow-up', () async {
    final cubit = await loaded();
    addTearDown(cubit.close);

    final ok = await cubit.setEnabled(true, content);

    expect(ok, isTrue);
    expect(repository.saved.enabled, isTrue);
    expect(repository.saved.manualOff, isFalse);
    expect(notifications.scheduledDaily.single.id, TasbeehNotification.mainId);
    expect(notifications.scheduledDaily.single.minutesOfDay, 720);
    expect(
      notifications.scheduledOnce.single.scheduledAt,
      DateTime(2026, 12, 19, 14),
    );
  });

  test('disabling records a manual off and cancels both ids', () async {
    final cubit = await loaded();
    addTearDown(cubit.close);
    await cubit.setEnabled(true, content);
    notifications.cancelledExact.clear();

    await cubit.setEnabled(false, content);

    expect(repository.saved.enabled, isFalse);
    expect(repository.saved.manualOff, isTrue);
    expect(
      notifications.cancelledExact,
      containsAll([TasbeehNotification.mainId, TasbeehNotification.followUpId]),
    );
  });

  test(
    'syncOnOpen auto-enables only after permission and no manual off',
    () async {
      final cubit = await loaded();
      addTearDown(cubit.close);

      await cubit.syncOnOpen(content);
      expect(repository.saved.enabled, isTrue);

      await cubit.setEnabled(false, content);
      final scheduledBefore = notifications.scheduledDaily.length;
      await cubit.syncOnOpen(content);
      expect(repository.saved.enabled, isFalse);
      expect(notifications.scheduledDaily.length, scheduledBefore);
    },
  );

  test('syncOnOpen does nothing without permission', () async {
    notifications.enabled = false;
    final cubit = await loaded();
    addTearDown(cubit.close);

    await cubit.syncOnOpen(content);

    expect(repository.saved.enabled, isFalse);
    expect(notifications.scheduledDaily, isEmpty);
  });

  test('a resume after the first reminder cancels that follow-up', () async {
    final cubit = await loaded();
    addTearDown(cubit.close);
    await cubit.setEnabled(true, content);
    final followUps = notifications.scheduledOnce.length;

    clock = DateTime(2026, 12, 19, 13);
    await cubit.onResume(content);

    expect(notifications.scheduledOnce.length, followUps);
    expect(
      notifications.cancelledExact,
      contains(TasbeehNotification.followUpId),
    );
    expect((cubit.state as TasbeehReminderReady).settings.enabled, isTrue);
  });

  test('a resume after the follow-up window arms tomorrow', () async {
    final cubit = await loaded();
    addTearDown(cubit.close);
    await cubit.setEnabled(true, content);

    clock = DateTime(2026, 12, 19, 15);
    await cubit.onResume(content);

    expect(
      notifications.scheduledOnce.last.scheduledAt,
      DateTime(2026, 12, 20, 14),
    );
  });

  test('changing the time reschedules at the new time', () async {
    final cubit = await loaded();
    addTearDown(cubit.close);
    await cubit.setEnabled(true, content);
    clock = DateTime(2026, 12, 19, 8);

    await cubit.setTime(540, content);

    expect(repository.saved.minutesOfDay, 540);
    expect(notifications.scheduledDaily.last.minutesOfDay, 540);
    expect(
      notifications.scheduledOnce.last.scheduledAt,
      DateTime(2026, 12, 19, 11),
    );
  });

  test('a time-only save keeps manual-off false', () async {
    final cubit = await loaded();
    addTearDown(cubit.close);

    final ok = await cubit.saveSettings(
      enabled: false,
      minutesOfDay: 540,
      content: content,
    );

    expect(ok, isTrue);
    expect(repository.saved.minutesOfDay, 540);
    expect(repository.saved.manualOff, isFalse);
  });

  test('turning the switch off through Save records manual off', () async {
    final cubit = await loaded();
    addTearDown(cubit.close);
    await cubit.setEnabled(true, content);

    await cubit.saveSettings(
      enabled: false,
      minutesOfDay: 720,
      content: content,
    );

    expect(repository.saved.enabled, isFalse);
    expect(repository.saved.manualOff, isTrue);
  });

  test('a write failure keeps the previous settings', () async {
    final cubit = await loaded();
    addTearDown(cubit.close);
    repository.writeFailure = const UnknownFailure();

    final ok = await cubit.setEnabled(true, content);

    expect(ok, isFalse);
    expect(repository.saved, const TasbeehReminderSettings());
    expect((cubit.state as TasbeehReminderReady).settings.enabled, isFalse);
    expect(notifications.scheduledDaily, isEmpty);
  });

  test('a scheduling failure restores the previous settings', () async {
    final cubit = await loaded();
    addTearDown(cubit.close);
    notifications.failNextSchedules = 1;

    final ok = await cubit.setEnabled(true, content);

    expect(ok, isFalse);
    expect(repository.saved, const TasbeehReminderSettings());
    final state = cubit.state as TasbeehReminderReady;
    expect(state.settings.enabled, isFalse);
    expect(state.failure, isA<UnknownFailure>());
  });

  test('without permission enabling changes nothing', () async {
    notifications.enabled = false;
    final cubit = await loaded();
    addTearDown(cubit.close);

    final ok = await cubit.setEnabled(true, content);

    expect(ok, isFalse);
    expect(repository.saved.enabled, isFalse);
    expect(notifications.scheduledDaily, isEmpty);
  });
}

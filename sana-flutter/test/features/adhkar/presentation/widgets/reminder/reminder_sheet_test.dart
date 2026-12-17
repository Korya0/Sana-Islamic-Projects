import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_weekdays.dart';
import 'package:sana/features/adhkar/domain/entities/reminder_data.dart';
import 'package:sana/features/adhkar/presentation/cubits/reminder/reminder_cubit.dart';
import 'package:sana/features/adhkar/presentation/widgets/reminder/reminder_sheet.dart';

import '../../../../../helpers/fake_notification_service.dart';
import '../../../../../helpers/fake_reminders_repository.dart';
import '../../../../../helpers/pump_app.dart';

void main() {
  const savedRecord = ReminderRecord(
    categoryKey: 'sleep',
    notificationId: 1000,
    minutesOfDay: 60,
    weekdays: AdhkarWeekdays.all,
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

  Future<void> openSheet(WidgetTester tester, {TextScaler? textScaler}) async {
    await cubit.load('sleep');
    await pumpApp(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => AppPressable(
            onPressed: () => ReminderSheet.show(context, cubit),
            child: const Text('فتح'),
          ),
        ),
      ),
      textScaler: textScaler,
    );
    await tester.tap(find.text('فتح'));
    await tester.pumpAndSettle();
  }

  testWidgets('a new reminder starts with no time and every day', (
    tester,
  ) async {
    await openSheet(tester);

    expect(find.text('لم يُحدد'), findsOneWidget);
    for (final day in AdhkarWeekdays.all) {
      expect(
        find.byKey(ValueKey('reminder_weekday_single_$day')),
        findsOneWidget,
      );
    }

    // Save is disabled: tapping it writes nothing and keeps the sheet open.
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(repository.data.records, isEmpty);
    expect(find.text('التذكير'), findsOneWidget);
  });

  testWidgets('a chosen time saves the schedule and closes the sheet', (
    tester,
  ) async {
    await openSheet(tester);

    cubit.setTime(null, 90);
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(repository.data.records.single.minutesOfDay, 90);
    expect(notifications.scheduled, hasLength(1));
    expect(find.text('التذكير'), findsNothing);
  });

  testWidgets('a denied permission shows the notice, remove stays usable', (
    tester,
  ) async {
    repository.data = const RemindersData(records: [savedRecord]);
    notifications.enabled = false;

    await openSheet(tester);

    expect(
      find.text('الإشعارات محظورة؛ فعّلها عشان يوصلك التذكير.'),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('reminder_remove_single')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('reminder_remove_single')));
    await tester.pumpAndSettle();

    expect(repository.data.records, isEmpty);
    expect(notifications.cancelled, [1000]);
  });

  testWidgets('the sheet meets tap-target guidelines', (tester) async {
    await openSheet(tester);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  });

  testWidgets('holds up at 200% text scale', (tester) async {
    await openSheet(tester, textScaler: const TextScaler.linear(2));

    expect(find.text('التذكير'), findsOneWidget);
    expect(find.text('أيام التكرار'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

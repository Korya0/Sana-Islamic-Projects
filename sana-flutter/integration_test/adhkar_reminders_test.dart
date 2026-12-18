import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:sana/app.dart';
import 'package:sana/core/app_initializer.dart';
import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/features/adhkar/domain/entities/reminder_data.dart';
import 'package:sana/features/adhkar/domain/repositories/reminders_repository.dart';
import 'package:sana/core/theme/icons/app_icons.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(AppInitializer.initialize);

  testWidgets('the reminder sheet opens, toggles, and discards cleanly', (
    tester,
  ) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(AppIcons.morning).first);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(AppIcons.more));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('reader_menu_reminder')));
    await tester.pumpAndSettle();

    // The sheet is up with every weekday selected by default.
    expect(find.text('التذكير'), findsOneWidget);
    expect(find.text('لم يُحدد'), findsNWidgets(2)); // morning + evening rows
    expect(
      find.byKey(const ValueKey('reminder_weekday_morning_1')),
      findsOneWidget,
    );

    // Toggling a weekday is a local draft change.
    await tester.tap(find.byKey(const ValueKey('reminder_weekday_morning_1')));
    await tester.pumpAndSettle();

    // Closing a dirty draft asks first; discarding closes the sheet.
    await tester.tap(find.byIcon(AppIcons.close).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('تجاهل'));
    await tester.pumpAndSettle();

    expect(find.text('التذكير'), findsNothing);
  });

  testWidgets('the notification service answers on this device', (
    tester,
  ) async {
    final service = getIt<NotificationService>();
    await service.ensureInitialized();

    expect(await service.areEnabled(), isA<bool>());
    expect(await service.canScheduleExactAlarms(), isA<bool>());
    // The native battery-optimization channel is wired.
    expect(await service.isBatteryOptimizationExempt(), isA<bool>());
  });

  testWidgets('a reminder is stored, scheduled, and cancelled on this device', (
    tester,
  ) async {
    final repository = getIt<RemindersRepository>();
    final service = getIt<NotificationService>();
    await service.ensureInitialized();
    const record = ReminderRecord(
      categoryKey: 'device_check',
      notificationId: 9000,
      minutesOfDay: 7 * 60,
      weekdays: {DateTime.monday},
    );

    final written = await repository.write(
      const RemindersData(records: [record]),
    );
    expect(written, isA<Success<void>>());
    expect((await repository.read()).recordsFor('device_check'), [record]);

    await service.scheduleWeekly(
      channel: const NotificationChannel(
        id: 'adhkar_reminders',
        name: 'تذكيرات الأذكار',
        description: 'إشعارات تذكير قراءة الأذكار',
      ),
      notificationId: record.notificationId,
      minutesOfDay: record.minutesOfDay,
      weekdays: record.weekdays,
      payload: 'adhkar/device_check',
      title: 'حان وقت الأذكار',
      body: 'افتح القسم واقرأ أذكارك.',
    );
    await service.cancel(record.notificationId);

    // Leave the device clean.
    await repository.write(const RemindersData());
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:sana/features/adhkar/presentation/adhkar_navigation.dart';
import 'package:sana/features/adhkar/domain/constants/tasbeeh_notification.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_reminder_settings.dart';

import '../../../helpers/fake_notification_service.dart';
import '../../../helpers/fake_tasbeeh_reminder_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  GoRouter router() => GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const Scaffold(body: Text('هوم')),
      ),
      GoRoute(
        path: '/tasbeeh',
        builder: (context, state) => const Scaffold(body: Text('سبحة')),
      ),
    ],
  );

  Future<void> startListening(
    GoRouter appRouter,
    FakeNotificationService notifications, {
    FakeTasbeehReminderRepository? repository,
    DateTime Function() now = DateTime.now,
  }) async {
    final lifecycle = await listenToAdhkarNotificationTaps(
      appRouter,
      notifications: notifications,
      reminderRepository: repository ?? FakeTasbeehReminderRepository(),
      now: now,
    );
    addTearDown(lifecycle.dispose);
  }

  testWidgets('a cold-start tasbih payload opens the tasbih screen', (
    tester,
  ) async {
    final notifications = FakeNotificationService()
      ..launchPayload = TasbeehNotification.payload;
    addTearDown(notifications.dispose);
    final appRouter = router();
    await pumpRouterApp(tester, appRouter);

    await startListening(appRouter, notifications);
    await tester.pumpAndSettle();

    expect(find.text('سبحة'), findsOneWidget);
  });

  testWidgets('a tasbih tap while running opens the tasbih screen', (
    tester,
  ) async {
    final notifications = FakeNotificationService();
    addTearDown(notifications.dispose);
    final appRouter = router();
    await pumpRouterApp(tester, appRouter);
    await startListening(appRouter, notifications);

    notifications.tapsController.add(TasbeehNotification.payload);
    await tester.pumpAndSettle();

    expect(find.text('سبحة'), findsOneWidget);
  });

  testWidgets('resuming between the reminder and follow-up cancels it', (
    tester,
  ) async {
    final notifications = FakeNotificationService();
    addTearDown(notifications.dispose);
    final repository = FakeTasbeehReminderRepository(
      saved: const TasbeehReminderSettings(
        enabled: true,
        minutesOfDay: 12 * 60,
      ),
    );
    final appRouter = router();
    await pumpRouterApp(tester, appRouter);
    await startListening(
      appRouter,
      notifications,
      repository: repository,
      now: () => DateTime(2026, 12, 19, 13),
    );

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(
      notifications.cancelledExact,
      contains(TasbeehNotification.followUpId),
    );
  });

  testWidgets('resuming before the reminder keeps the follow-up', (
    tester,
  ) async {
    final notifications = FakeNotificationService();
    addTearDown(notifications.dispose);
    final repository = FakeTasbeehReminderRepository(
      saved: const TasbeehReminderSettings(
        enabled: true,
        minutesOfDay: 12 * 60,
      ),
    );
    final appRouter = router();
    await pumpRouterApp(tester, appRouter);
    await startListening(
      appRouter,
      notifications,
      repository: repository,
      now: () => DateTime(2026, 12, 19, 11),
    );

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(notifications.cancelledExact, isEmpty);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/presentation/cubits/tasbeeh_reminder/tasbeeh_reminder_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh_reminder/tasbeeh_reminder_state.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_reminder_section.dart';

import '../../../../../helpers/fake_notification_service.dart';
import '../../../../../helpers/fake_tasbeeh_reminder_repository.dart';
import '../../../../../helpers/pump_app.dart';

void main() {
  late FakeNotificationService notifications;

  Future<TasbeehReminderCubit> pumpSection(
    WidgetTester tester, {
    bool permissionGranted = true,
    TextScaler? textScaler,
    ValueNotifier<bool>? saveEnabled,
    GlobalKey<TasbeehReminderSectionState>? sectionKey,
  }) async {
    notifications = FakeNotificationService()..enabled = permissionGranted;
    final cubit = TasbeehReminderCubit(
      repository: FakeTasbeehReminderRepository(),
      notifications: notifications,
      now: () => DateTime(2026, 12, 19, 10),
    );
    addTearDown(cubit.close);
    await cubit.load();
    await pumpApp(
      tester,
      Scaffold(
        body: TasbeehReminderSection(
          key: sectionKey,
          cubit: cubit,
          saveEnabled: saveEnabled,
        ),
      ),
      textScaler: textScaler,
    );
    return cubit;
  }

  testWidgets('the switch enables and schedules the reminder', (tester) async {
    final cubit = await pumpSection(tester);

    expect(
      tester
          .widget<Switch>(find.byKey(const ValueKey('tasbeeh_reminder_toggle')))
          .value,
      isFalse,
    );

    await tester.tap(find.byKey(const ValueKey('tasbeeh_reminder_toggle')));
    await tester.pumpAndSettle();

    expect((cubit.state as TasbeehReminderReady).settings.enabled, isTrue);
    expect(notifications.scheduledDaily, hasLength(1));
  });

  testWidgets('draft mode waits for Save before scheduling', (tester) async {
    final saveEnabled = ValueNotifier<bool>(false);
    final sectionKey = GlobalKey<TasbeehReminderSectionState>();
    await pumpSection(tester, saveEnabled: saveEnabled, sectionKey: sectionKey);

    await tester.tap(find.byKey(const ValueKey('tasbeeh_reminder_toggle')));
    await tester.pump();

    expect(saveEnabled.value, isTrue);
    expect(notifications.scheduledDaily, isEmpty);

    final saved = await sectionKey.currentState!.save();
    await tester.pump();

    expect(saved, isTrue);
    expect(notifications.scheduledDaily, hasLength(1));
    expect(saveEnabled.value, isFalse);
  });

  testWidgets('without permission the switch opens the guidance sheet', (
    tester,
  ) async {
    final cubit = await pumpSection(tester, permissionGranted: false);

    await tester.tap(find.byKey(const ValueKey('tasbeeh_reminder_toggle')));
    await tester.pumpAndSettle();

    expect(
      find.text('الإشعارات محظورة؛ فعّلها عشان يوصلك التذكير.'),
      findsOneWidget,
    );
    expect((cubit.state as TasbeehReminderReady).settings.enabled, isFalse);
    expect(notifications.scheduledDaily, isEmpty);
  });

  testWidgets('holds up at 200% text scale', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await pumpSection(tester, textScaler: const TextScaler.linear(2));

    expect(tester.takeException(), isNull);
  });
}

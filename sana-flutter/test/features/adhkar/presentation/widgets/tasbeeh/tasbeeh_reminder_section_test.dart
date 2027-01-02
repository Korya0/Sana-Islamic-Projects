import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/domain/entities/tasbeeh_reminder_settings.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh_reminder/tasbeeh_reminder_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh_reminder/tasbeeh_reminder_state.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_reminder_section.dart';

import '../../../../../helpers/fake_notification_service.dart';
import '../../../../../helpers/fake_tasbeeh_reminder_repository.dart';
import '../../../../../helpers/pump_app.dart';

void main() {
  late FakeNotificationService notifications;
  late FakeTasbeehReminderRepository repository;

  Future<TasbeehReminderCubit> pumpSection(
    WidgetTester tester, {
    bool permissionGranted = true,
    bool exactAlarms = true,
    bool batteryExempt = true,
    TasbeehReminderSettings initial = const TasbeehReminderSettings(),
    TextScaler? textScaler,
    ValueNotifier<bool>? saveEnabled,
    GlobalKey<TasbeehReminderSectionState>? sectionKey,
  }) async {
    notifications = FakeNotificationService()
      ..enabled = permissionGranted
      ..exactAlarms = exactAlarms
      ..batteryExempt = batteryExempt;
    repository = FakeTasbeehReminderRepository(saved: initial);
    final cubit = TasbeehReminderCubit(
      repository: repository,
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

  testWidgets(
    'new reminder shows no time and keeps Save disabled until picked',
    (tester) async {
      final saveEnabled = ValueNotifier<bool>(false);
      final sectionKey = GlobalKey<TasbeehReminderSectionState>();
      await pumpSection(
        tester,
        saveEnabled: saveEnabled,
        sectionKey: sectionKey,
      );
      await tester.pump();

      expect(find.text('لم يُحدد'), findsOneWidget);
      expect(saveEnabled.value, isFalse);
      expect(notifications.scheduledDaily, isEmpty);

      await tester.tap(find.byKey(const ValueKey('tasbeeh_reminder_time')));
      await tester.pumpAndSettle();
      final okLabel = MaterialLocalizations.of(
        tester.element(find.byType(TimePickerDialog)),
      ).okButtonLabel;
      await tester.tap(find.text(okLabel));
      await tester.pumpAndSettle();

      expect(saveEnabled.value, isTrue);

      final saved = await sectionKey.currentState!.save();
      await tester.pump();

      expect(saved, isTrue);
      expect(notifications.scheduledDaily, hasLength(1));
      expect(saveEnabled.value, isFalse);
    },
  );

  testWidgets(
    'draft mode does not mutate sibling ValueListenableBuilder during build',
    (tester) async {
      final saveEnabled = ValueNotifier<bool>(false);
      notifications = FakeNotificationService();
      repository = FakeTasbeehReminderRepository();
      final cubit = TasbeehReminderCubit(
        repository: repository,
        notifications: notifications,
        now: () => DateTime(2026, 12, 19, 10),
      );
      addTearDown(cubit.close);
      await cubit.load();
      await pumpApp(
        tester,
        Scaffold(
          body: Column(
            children: [
              ValueListenableBuilder<bool>(
                valueListenable: saveEnabled,
                builder: (_, enabled, _) => Text(enabled ? 'ON' : 'OFF'),
              ),
              TasbeehReminderSection(cubit: cubit, saveEnabled: saveEnabled),
            ],
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('OFF'), findsOneWidget);
    },
  );

  testWidgets('shows remove action when reminder is enabled and removes it', (
    tester,
  ) async {
    final cubit = await pumpSection(
      tester,
      initial: const TasbeehReminderSettings(enabled: true),
    );

    expect(
      find.byKey(const ValueKey('tasbeeh_reminder_remove')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('tasbeeh_reminder_remove')));
    await tester.pumpAndSettle();

    expect((cubit.state as TasbeehReminderReady).settings.enabled, isFalse);
    expect(notifications.cancelledExact, isNotEmpty);
  });

  testWidgets(
    'shows sequential guidance when any of the 3 permissions is missing',
    (tester) async {
      await pumpSection(
        tester,
        permissionGranted: false,
        exactAlarms: false,
        batteryExempt: false,
      );

      expect(
        find.text('الإشعارات محظورة؛ فعّلها عشان يوصلك التذكير.'),
        findsOneWidget,
      );
      expect(find.text('صلاحية المنبهات الدقيقة مش مفعّلة.'), findsNothing);
      expect(
        find.text('استثناء البطارية بيخلّي التذكير يشتغل في الخلفية.'),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('tasbeeh_reminder_time')), findsNothing);
    },
  );

  testWidgets('shows battery guidance only after notifications and alarms', (
    tester,
  ) async {
    await pumpSection(
      tester,
      permissionGranted: true,
      exactAlarms: true,
      batteryExempt: false,
    );

    expect(
      find.text('استثناء البطارية بيخلّي التذكير يشتغل في الخلفية.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('tasbeeh_reminder_time')), findsNothing);
  });

  testWidgets('holds up at 200% text scale', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await pumpSection(tester, textScaler: const TextScaler.linear(2));

    expect(tester.takeException(), isNull);
  });
}

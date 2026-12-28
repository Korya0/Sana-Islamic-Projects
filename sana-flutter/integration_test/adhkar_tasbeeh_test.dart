import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:sana/app.dart';
import 'package:sana/core/app_initializer.dart';
import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/router/app_router.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/features/adhkar/domain/entities/saved_tasbeeh.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_progress.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_reminder_settings.dart';
import 'package:sana/features/adhkar/domain/repositories/tasbeeh_reminder_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/tasbeeh_repository.dart';
import 'package:sana/features/adhkar/presentation/views/tasbeeh_view.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppInitializer.initialize();
  });

  setUp(() async {
    // Deterministic start: no saved tasbeeh, and a manual-off reminder so the
    // device never schedules a real notification during the journeys.
    await getIt<LocalStorage>().delete(StorageKeys.tasbeehSaved);
    await getIt<TasbeehReminderRepository>().write(
      const TasbeehReminderSettings(manualOff: true),
    );
  });

  Future<void> pumpApp(WidgetTester tester) async {
    // The router is app-global; return it to Home so each journey starts from
    // the same place instead of the previous test's tasbih screen.
    appRouter.go('/');
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
  }

  Future<void> seed(WidgetTester tester, SavedTasbeeh saved) async {
    await getIt<TasbeehRepository>().write(saved);
    await pumpApp(tester);
  }

  Future<void> openSavedTasbeeh(WidgetTester tester) async {
    await tester.tap(find.text('متابعة التسبيح'));
    await tester.pumpAndSettle();
    expect(find.byType(TasbeehView), findsOneWidget);
  }

  testWidgets('a preset opens the screen and the count persists', (
    tester,
  ) async {
    await pumpApp(tester);

    // A preset on the home card is free counting (no target) and opens the
    // tasbeeh screen.
    await tester.tap(find.text('اللهم صلِّ على محمد').first);
    await tester.pumpAndSettle();
    expect(find.byType(TasbeehView), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    await tester.pumpAndSettle();

    // Back home: the card re-reads the saved state from storage.
    await tester.tap(find.byIcon(AppIcons.back));
    await tester.pumpAndSettle();
    expect(find.byType(TasbeehView), findsNothing);
    expect(find.text('متابعة التسبيح'), findsOneWidget);
  });

  testWidgets('counting past 9,999 keeps the compact display and stores it', (
    tester,
  ) async {
    await seed(
      tester,
      const SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'سبحان الله', count: 9999)],
        selectedId: 1,
      ),
    );
    await openSavedTasbeeh(tester);

    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    await tester.pumpAndSettle();

    final saved = await getIt<TasbeehRepository>().read();
    expect(saved.items.single.count, 10000);
    expect(find.text('١٠ ألف'), findsWidgets);
  });

  testWidgets('an item target opens its dialog and a new round keeps today', (
    tester,
  ) async {
    await seed(
      tester,
      const SavedTasbeeh(
        items: [TasbeehItem(id: 1, text: 'ذكر', targetCount: 2)],
        selectedId: 1,
      ),
    );
    await openSavedTasbeeh(tester);

    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
      await tester.pumpAndSettle();
    }
    expect(find.text('خلصت هدف السبحة'), findsOneWidget);

    // Closing the dialog keeps the counter available.
    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    await tester.pumpAndSettle();
    expect(find.text('خلصت هدف السبحة'), findsOneWidget);

    await tester.tap(find.text('جولة جديدة'));
    await tester.pumpAndSettle();

    final saved = await getIt<TasbeehRepository>().read();
    expect(saved.items.single.count, 0);
    expect(saved.progress.todayCount, 4);
  });

  testWidgets('reset cancel keeps the count and confirm clears only it', (
    tester,
  ) async {
    final today = TasbeehProgress.localDayKey(DateTime.now());
    await seed(
      tester,
      SavedTasbeeh(
        items: const [TasbeehItem(id: 1, text: 'سبحان الله', count: 5)],
        selectedId: 1,
        progress: TasbeehProgress(
          todayCount: 5,
          bestDayCount: 5,
          lastCountedDate: today,
          lastPositiveDate: today,
        ),
      ),
    );
    await openSavedTasbeeh(tester);

    await tester.tap(find.byKey(const ValueKey('adhkar_counter_actions')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('adhkar_reset')));
    await tester.pumpAndSettle();
    expect(find.text('تصفير العداد؟'), findsOneWidget);
    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();
    expect((await getIt<TasbeehRepository>().read()).items.single.count, 5);

    await tester.tap(find.byKey(const ValueKey('adhkar_counter_actions')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('adhkar_reset')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تصفير'));
    await tester.pumpAndSettle();

    final saved = await getIt<TasbeehRepository>().read();
    expect(saved.items.single.count, 0);
    expect(saved.progress.todayCount, 5);
    expect(saved.progress.bestDayCount, 5);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:sana/app.dart';
import 'package:sana/core/app_initializer.dart';
import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/features/adhkar/presentation/views/tasbeeh_view.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppInitializer.initialize();
    // Deterministic start: wipe any tasbeeh saved by earlier runs.
    await getIt<LocalStorage>().delete(StorageKeys.tasbeehSaved);
  });

  testWidgets('a preset opens the screen and the count persists', (
    tester,
  ) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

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
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('tasbeeh_home_progress')),
        matching: find.text('١'),
      ),
      findsOneWidget,
    );
  });
}

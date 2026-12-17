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

    // A preset on the home card opens the tasbeeh screen with a 33 target.
    await tester.tap(find.text('سبحان الله').first);
    await tester.pumpAndSettle();
    expect(find.byType(TasbeehView), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    await tester.pumpAndSettle();
    expect(
      find.text('32'),
      findsOneWidget,
      reason: 'remaining after one count',
    );

    // Count to the target: the ring flips to its completion check.
    final counter = find.byKey(const ValueKey('adhkar_counter_tap'));
    for (var i = 0; i < 32; i++) {
      await tester.tap(counter);
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('adhkar_counter_done')), findsOneWidget);

    // The next tap starts a new counting cycle at one.
    await tester.tap(counter);
    await tester.pumpAndSettle();
    expect(find.text('32'), findsOneWidget);

    // Back home: the card re-reads the saved state from storage.
    await tester.tap(find.byIcon(AppIcons.back));
    await tester.pumpAndSettle();
    expect(find.byType(TasbeehView), findsNothing);
    expect(find.text('متابعة التسبيح'), findsOneWidget);
  });
}

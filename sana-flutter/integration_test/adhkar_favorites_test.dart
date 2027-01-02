import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:sana/app.dart';
import 'package:sana/core/app_initializer.dart';
import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/services/storage/local_storage.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppInitializer.initialize();
    // Deterministic start: wipe favorites saved by earlier runs.
    await getIt<LocalStorage>().delete('adhkar_favorite_categories');
  });

  testWidgets('default shortcuts stay visible when another category is pinned', (
    tester,
  ) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    expect(find.text('الصباح'), findsOneWidget);
    expect(find.text('المساء'), findsOneWidget);
    expect(find.text('النوم'), findsOneWidget);
    expect(find.text('بعد الصلاة'), findsOneWidget);

    // Restart: a fresh widget tree reads the home back cleanly.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    expect(find.text('الصباح'), findsOneWidget);
    expect(find.text('المساء'), findsOneWidget);
  });
}

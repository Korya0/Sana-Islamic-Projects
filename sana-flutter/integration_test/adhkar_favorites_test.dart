import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:sana/app.dart';
import 'package:sana/core/app_initializer.dart';
import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';
import 'package:sana/features/adhkar/presentation/widgets/adhkar_home_section/adhkar_home_grid_cell.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppInitializer.initialize();
    // Deterministic start: wipe favorites saved by earlier runs.
    await getIt<LocalStorage>().delete(StorageKeys.adhkarFavoriteCategories);
  });

  testWidgets('a pinned category moves first and survives a restart', (
    tester,
  ) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    List<String> gridKeys() => tester
        .widgetList<AdhkarHomeGridCell>(find.byType(AdhkarHomeGridCell))
        .map((cell) => cell.category?.key ?? 'add')
        .toList();

    Finder sleepCell() => find.ancestor(
      of: find.text('النوم'),
      matching: find.byType(AdhkarHomeGridCell),
    );

    final initial = gridKeys();
    expect(initial, contains('sleep'));

    await tester.longPress(sleepCell());
    await tester.pumpAndSettle();
    await tester.tap(find.text('تثبيت في الرئيسية'));
    await tester.pumpAndSettle();

    final pinned = gridKeys();
    expect(pinned.first, 'sleep');
    expect(pinned.sublist(1), [
      for (final key in initial)
        if (key != 'sleep') key,
    ]);

    // Restart: a fresh widget tree reads the pin back from storage.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
    expect(gridKeys().first, 'sleep');

    // Unpin returns the category to its stable place.
    await tester.longPress(sleepCell());
    await tester.pumpAndSettle();
    await tester.tap(find.text('إلغاء التثبيت'));
    await tester.pumpAndSettle();

    expect(gridKeys(), initial);
  });
}

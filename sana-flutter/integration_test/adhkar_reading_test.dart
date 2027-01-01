import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:sana/app.dart';
import 'package:sana/core/app_initializer.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/controls/app_arrow_button.dart';
import 'package:sana/features/adhkar/presentation/views/adhkar_reader_view.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(AppInitializer.initialize);

  Future<void> launchApp(WidgetTester tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
  }

  Future<void> openCategory(WidgetTester tester, IconData icon) async {
    await tester.tap(find.byIcon(icon));
    await tester.pumpAndSettle();
    expect(find.byType(AdhkarReaderView), findsOneWidget);
  }

  Future<void> returnHome(WidgetTester tester) async {
    if (find.byIcon(AppIcons.close).evaluate().isNotEmpty) {
      await tester.tap(find.byIcon(AppIcons.close));
      await tester.pumpAndSettle();
    }
    if (find.byType(AdhkarReaderView).evaluate().isNotEmpty) {
      await tester.tap(find.byType(AppArrowButton));
      await tester.pumpAndSettle();
      if (find.text('Ø®Ø±ÙˆØ¬').evaluate().isNotEmpty) {
        await tester.tap(find.text('Ø®Ø±ÙˆØ¬'));
        await tester.pumpAndSettle();
      }
    }
    expect(find.byType(AdhkarReaderView), findsNothing);
  }

  testWidgets('counting a category to completion closes the reader', (
    tester,
  ) async {
    await launchApp(tester);
    await openCategory(tester, AppIcons.sleep);

    var taps = 0;
    while (find.byType(AdhkarReaderView).evaluate().isNotEmpty && taps < 400) {
      await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
      await tester.pumpAndSettle();
      taps++;
    }

    expect(taps, lessThan(400), reason: 'the session never completed');
    expect(find.byType(AdhkarReaderView), findsNothing);
    expect(find.text('Ø§Ù„Ø£Ø°ÙƒØ§Ø±'), findsOneWidget);
  });

  testWidgets('reading settings survive leaving and reopening', (tester) async {
    await launchApp(tester);
    await openCategory(tester, AppIcons.sleep);

    await tester.tap(find.byIcon(AppIcons.more));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ø§Ù„Ø¥Ø¹Ø¯Ø§Ø¯Ø§Øª'));
    await tester.pumpAndSettle();
    // In RTL the slider's maximum sits at the left end of the track.
    await tester.tapAt(
      tester.getRect(find.byType(Slider)).centerLeft + const Offset(12, 0),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<Slider>(find.byType(Slider)).value, 4);

    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(AppArrowButton));
    await tester.pumpAndSettle();
    expect(find.byType(AdhkarReaderView), findsNothing);

    // A fresh reader cubit reads the persisted settings back from storage.
    await openCategory(tester, AppIcons.sleep);
    await tester.tap(find.byIcon(AppIcons.more));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ø§Ù„Ø¥Ø¹Ø¯Ø§Ø¯Ø§Øª'));
    await tester.pumpAndSettle();
    expect(tester.widget<Slider>(find.byType(Slider)).value, 4);

    // Restore the default step so a re-run starts clean.
    await tester.tapAt(tester.getRect(find.byType(Slider)).center);
    await tester.pumpAndSettle();

    await returnHome(tester);
  });
}


import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:sana/app.dart';
import 'package:sana/core/app_initializer.dart';
import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/controls/app_arrow_button.dart';
import 'package:sana/features/adhkar/presentation/views/adhkar_reader_view.dart';
import 'package:sana/features/adhkar/presentation/views/category_editor_view.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppInitializer.initialize();
    // Deterministic start: wipe any custom azkar saved by earlier runs.
    await getIt<LocalStorage>().delete('adhkar_custom_azkar');
  });

  Future<void> launchApp(WidgetTester tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
  }

  Future<void> addZikr(WidgetTester tester, String text, String target) async {
    await tester.tap(find.byKey(const ValueKey('category_editor_add_item')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('zikr_form_text_field')), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('zikr_form_text_field')),
      text,
    );
    await tester.enterText(
      find.byKey(const ValueKey('zikr_form_target_field')),
      target,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('zikr_form_save')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('zikr_form_text_field')), findsNothing);
    expect(find.byType(CategoryEditorView), findsOneWidget);
  }

  Future<void> returnHome(WidgetTester tester) async {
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

  String counterText(WidgetTester tester) {
    return tester
        .widget<Text>(
          find.descendant(
            of: find.byKey(const ValueKey('adhkar_counter_tap')),
            matching: find.byType(Text),
          ),
        )
        .data!;
  }

  testWidgets('a custom category is created, read, and survives a restart', (
    tester,
  ) async {
    await launchApp(tester);

    // Create it from the home grid's add cell.
    await tester.tap(find.text('Ø¥Ø¶Ø§ÙØ© Ø°ÙƒØ±').first);
    await tester.pumpAndSettle();
    expect(find.byType(CategoryEditorView), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('category_editor_name_field')),
      'Ù‚Ø³Ù… ØªØ¬Ø±ÙŠØ¨ÙŠ',
    );
    await addZikr(tester, 'Ø³Ø¨Ø­Ø§Ù† Ø§Ù„Ù„Ù‡ ÙˆØ¨Ø­Ù…Ø¯Ù‡', '2');
    await addZikr(tester, 'Ø§Ù„Ø­Ù…Ø¯ Ù„Ù„Ù‡ ÙƒØ«ÙŠØ±Ø§', '1');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('category_editor_save')));
    await tester.pumpAndSettle();

    // The editor closed and the reloaded home grid shows the new category.
    expect(find.byType(CategoryEditorView), findsNothing);
    expect(find.text('Ù‚Ø³Ù… ØªØ¬Ø±ÙŠØ¨ÙŠ'), findsOneWidget);

    // Opening it reads the custom items in the reader.
    await tester.tap(find.text('Ù‚Ø³Ù… ØªØ¬Ø±ÙŠØ¨ÙŠ'));
    await tester.pumpAndSettle();
    expect(find.byType(AdhkarReaderView), findsOneWidget);
    expect(find.text('Ø³Ø¨Ø­Ø§Ù† Ø§Ù„Ù„Ù‡ ÙˆØ¨Ø­Ù…Ø¯Ù‡'), findsOneWidget);

    // One count moves the remaining down from two to one.
    expect(counterText(tester), '2');
    await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
    await tester.pumpAndSettle();
    expect(counterText(tester), '1');

    await returnHome(tester);

    // Restart: a fresh widget tree reads the saved category back.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await launchApp(tester);
    expect(find.text('Ù‚Ø³Ù… ØªØ¬Ø±ÙŠØ¨ÙŠ'), findsOneWidget);
  });

  testWidgets(
    'a built-in target edit reaches the reader and restore clears it',
    (tester) async {
      await launchApp(tester);
      await tester.tap(find.text('Ø§Ù„ØµØ¨Ø§Ø­ ÙˆØ§Ù„Ù…Ø³Ø§Ø¡'));
      await tester.pumpAndSettle();
      expect(find.byType(AdhkarReaderView), findsOneWidget);
      final originalRemaining = counterText(tester);

      // Edit the first original: only its target is editable.
      await tester.tap(find.byIcon(AppIcons.more));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('reader_menu_edit')));
      await tester.pumpAndSettle();
      expect(find.byType(CategoryEditorView), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('editor_item_edit')).first);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('zikr_form_target_field')),
        findsOneWidget,
      );
      await tester.enterText(
        find.byKey(const ValueKey('zikr_form_target_field')),
        '5',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('zikr_form_save')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('category_editor_save')));
      await tester.pumpAndSettle();

      // Back in the refreshed session the ring shows the new target.
      expect(find.byType(AdhkarReaderView), findsOneWidget);
      expect(counterText(tester), '5');

      // Restore the original so the device data ends clean.
      await tester.tap(find.byIcon(AppIcons.more));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('reader_menu_restore')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ø§Ø³ØªØ¹Ø§Ø¯Ø©'));
      await tester.pumpAndSettle();

      expect(counterText(tester), originalRemaining);

      await returnHome(tester);
    },
  );
}


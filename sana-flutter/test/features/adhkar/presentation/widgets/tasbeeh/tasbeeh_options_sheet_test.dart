import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_options_sheet.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  Future<ValueNotifier<TasbeehOptionsAction?>> openSheet(
    WidgetTester tester, {
    bool isEnabled = true,
  }) async {
    final result = ValueNotifier<TasbeehOptionsAction?>(null);
    await pumpApp(
      tester,
      Builder(
        builder: (context) => AppPressable(
          onPressed: () async {
            result.value = await TasbeehOptionsSheet.show(
              context,
              isEnabled: isEnabled,
            );
          },
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('offers reminder, settings, list, and create', (tester) async {
    await openSheet(tester);

    expect(find.text('خيارات'), findsOneWidget);
    expect(find.text('التذكير'), findsOneWidget);
    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('قائمة السبح'), findsOneWidget);
    expect(find.text('إنشاء سبحة'), findsOneWidget);
  });

  testWidgets('each tile reports its action', (tester) async {
    final cases = <(String, TasbeehOptionsAction)>[
      ('tasbeeh_menu_reminder', TasbeehOptionsAction.reminder),
      ('tasbeeh_menu_settings', TasbeehOptionsAction.settings),
      ('tasbeeh_menu_list', TasbeehOptionsAction.list),
      ('tasbeeh_menu_create', TasbeehOptionsAction.create),
    ];
    for (final (key, expected) in cases) {
      final result = await openSheet(tester);
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();

      expect(result.value, expected, reason: key);
    }
  });

  testWidgets('a disabled sheet reports nothing', (tester) async {
    final result = await openSheet(tester, isEnabled: false);

    await tester.tap(find.byKey(const ValueKey('tasbeeh_menu_create')));
    await tester.pumpAndSettle();

    expect(result.value, isNull);
    expect(find.text('إنشاء سبحة'), findsOneWidget);
  });

  testWidgets('the action rows are proper tap targets', (tester) async {
    await openSheet(tester);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  });
}

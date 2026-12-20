import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/features/adhkar/presentation/widgets/adhkar_home_section/adhkar_home_options_sheet.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  Future<ValueNotifier<AdhkarHomeOptionsAction?>> openSheet(
    WidgetTester tester,
  ) async {
    final result = ValueNotifier<AdhkarHomeOptionsAction?>(null);
    await pumpApp(
      tester,
      Builder(
        builder: (context) => AppPressable(
          onPressed: () async {
            result.value = await AdhkarHomeOptionsSheet.show(context);
          },
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('offers settings and add category under the options title', (
    tester,
  ) async {
    await openSheet(tester);

    expect(find.text('خيارات'), findsOneWidget);
    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('إضافة ذكر'), findsOneWidget);
  });

  testWidgets('the settings action reports settings', (tester) async {
    final result = await openSheet(tester);

    await tester.tap(find.byKey(const ValueKey('adhkar_options_settings')));
    await tester.pumpAndSettle();

    expect(result.value, AdhkarHomeOptionsAction.settings);
  });

  testWidgets('the add-category action reports add category', (tester) async {
    final result = await openSheet(tester);

    await tester.tap(find.byKey(const ValueKey('adhkar_options_add_category')));
    await tester.pumpAndSettle();

    expect(result.value, AdhkarHomeOptionsAction.addCategory);
  });

  testWidgets('the action rows are proper tap targets', (tester) async {
    await openSheet(tester);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  });
}

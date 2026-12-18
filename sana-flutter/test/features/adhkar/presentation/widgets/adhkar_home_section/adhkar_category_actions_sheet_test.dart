import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/features/adhkar/presentation/widgets/adhkar_home_section/adhkar_category_actions_sheet.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  Future<ValueNotifier<AdhkarCategoryAction?>> openSheet(
    WidgetTester tester, {
    required bool isFavorite,
    bool isCustom = false,
    bool isBuiltInModified = false,
  }) async {
    final result = ValueNotifier<AdhkarCategoryAction?>(null);
    await pumpApp(
      tester,
      Builder(
        builder: (context) => AppPressable(
          onPressed: () async {
            result.value = await AdhkarCategoryActionsSheet.show(
              context,
              categoryTitle: 'أذكار النوم',
              isFavorite: isFavorite,
              isCustom: isCustom,
              isBuiltInModified: isBuiltInModified,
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

  testWidgets('a plain category offers pin, reminder, and edit only', (
    tester,
  ) async {
    await openSheet(tester, isFavorite: false);

    expect(find.text('أذكار النوم'), findsOneWidget);
    expect(find.text('تثبيت في الرئيسية'), findsOneWidget);
    expect(find.text('التذكير'), findsOneWidget);
    expect(find.text('تعديل القسم'), findsOneWidget);
    expect(find.text('حذف القسم'), findsNothing);
    expect(find.text('استعادة الأصل'), findsNothing);
  });

  testWidgets('a custom category offers delete', (tester) async {
    await openSheet(tester, isFavorite: false, isCustom: true);

    expect(find.text('حذف القسم'), findsOneWidget);
    expect(find.text('استعادة الأصل'), findsNothing);
  });

  testWidgets('a modified built-in offers restore', (tester) async {
    await openSheet(tester, isFavorite: false, isBuiltInModified: true);

    expect(find.text('استعادة الأصل'), findsOneWidget);
    expect(find.text('حذف القسم'), findsNothing);
  });

  testWidgets('the pin action reports pin or unpin', (tester) async {
    final pin = await openSheet(tester, isFavorite: false);
    await tester.tap(find.text('تثبيت في الرئيسية'));
    await tester.pumpAndSettle();
    expect(pin.value, AdhkarCategoryAction.pin);

    final unpin = await openSheet(tester, isFavorite: true);
    await tester.tap(find.text('إلغاء التثبيت'));
    await tester.pumpAndSettle();
    expect(unpin.value, AdhkarCategoryAction.unpin);
  });

  testWidgets('the reminder action reports it', (tester) async {
    final result = await openSheet(tester, isFavorite: false);

    await tester.tap(find.text('التذكير'));
    await tester.pumpAndSettle();

    expect(result.value, AdhkarCategoryAction.reminder);
  });

  testWidgets('the action rows are proper tap targets', (tester) async {
    await openSheet(tester, isFavorite: false, isCustom: true);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  });
}

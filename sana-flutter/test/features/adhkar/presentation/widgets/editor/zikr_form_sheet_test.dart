import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/presentation/widgets/editor/zikr_form_sheet.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  Future<ValueNotifier<AzkarItem?>> openSheet(
    WidgetTester tester, {
    AzkarItem? initialItem,
    bool isOriginal = false,
    List<String> existingTexts = const [],
  }) async {
    final result = ValueNotifier<AzkarItem?>(null);
    await pumpApp(
      tester,
      Builder(
        builder: (context) => AppPressable(
          onPressed: () async {
            result.value = await ZikrFormSheet.show(
              context,
              initialItem: initialItem,
              isOriginal: isOriginal,
              existingTexts: existingTexts,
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

  testWidgets('shows the text and target fields but no virtue field', (
    tester,
  ) async {
    await openSheet(tester);

    expect(find.text('إضافة ذكر'), findsOneWidget);
    expect(find.byKey(const ValueKey('zikr_form_text_field')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('zikr_form_target_field')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('zikr_form_virtue_field')), findsNothing);
  });

  testWidgets('save stays disabled until the text has three Arabic letters', (
    tester,
  ) async {
    await openSheet(tester);

    AppPressable save() => tester.widget<AppPressable>(
      find.byKey(const ValueKey('zikr_form_save')),
    );

    expect(save().onPressed, isNull);

    await tester.enterText(
      find.byKey(const ValueKey('zikr_form_text_field')),
      'اب',
    );
    await tester.pumpAndSettle();
    expect(save().onPressed, isNull);

    await tester.enterText(
      find.byKey(const ValueKey('zikr_form_text_field')),
      'سبحان الله',
    );
    await tester.pumpAndSettle();
    expect(save().onPressed, isNotNull);
  });

  testWidgets('an empty target saves free counting up to the shared cap', (
    tester,
  ) async {
    final result = await openSheet(tester);

    await tester.enterText(
      find.byKey(const ValueKey('zikr_form_text_field')),
      'سبحان الله',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('zikr_form_save')));
    await tester.pumpAndSettle();

    expect(result.value?.targetCount, AdhkarLimits.countCap);
  });

  testWidgets('a typed target is saved', (
    tester,
  ) async {
    final result = await openSheet(
      tester,
      initialItem: const AzkarItem(
        id: 7,
        text: 'سبحان الله',
        targetCount: 33,
      ),
    );

    await tester.enterText(
      find.byKey(const ValueKey('zikr_form_target_field')),
      '5',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('zikr_form_save')));
    await tester.pumpAndSettle();

    final saved = result.value;
    expect(saved?.id, 7);
    expect(saved?.targetCount, 5);
    
  });

  testWidgets('an original opens with its text locked', (tester) async {
    await openSheet(
      tester,
      isOriginal: true,
      initialItem: const AzkarItem(id: 1, text: 'ذكر أصلي', targetCount: 3),
    );

    final field = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(const ValueKey('zikr_form_text_field')),
        matching: find.byType(TextField),
      ),
    );
    expect(field.enabled, isFalse);
  });

  testWidgets('closing a dirty draft asks before discarding', (tester) async {
    final result = await openSheet(tester);

    await tester.enterText(
      find.byKey(const ValueKey('zikr_form_text_field')),
      'سبحان الله',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();

    expect(find.text('تجاهل التعديلات؟'), findsOneWidget);
    await tester.tap(find.text('تجاهل'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('zikr_form_text_field')), findsNothing);
    expect(result.value, isNull);
  });

  testWidgets('a duplicate text keeps save disabled', (tester) async {
    await openSheet(tester, existingTexts: ['سبحان الله']);

    await tester.enterText(
      find.byKey(const ValueKey('zikr_form_text_field')),
      'سبحان الله',
    );
    await tester.pumpAndSettle();

    final save = tester.widget<AppPressable>(
      find.byKey(const ValueKey('zikr_form_save')),
    );
    expect(save.onPressed, isNull);
    expect(find.text('الذكر ده موجود بالفعل'), findsOneWidget);
  });
}

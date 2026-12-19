import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/presentation/views/zikr_form_view.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  late List<AzkarItem> saved;
  late int backCalls;

  setUp(() {
    saved = [];
    backCalls = 0;
  });

  Future<void> pumpForm(
    WidgetTester tester, {
    AzkarItem? initialItem,
    bool isOriginal = false,
    List<String> existingTexts = const [],
    TextScaler? textScaler,
  }) async {
    // A real router: the discard dialog pops itself through go_router.
    final router = GoRouter(
      initialLocation: '/form',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(body: Text('هوم')),
        ),
        GoRoute(
          path: '/form',
          builder: (context, state) => ZikrFormView(
            initialItem: initialItem,
            isOriginal: isOriginal,
            existingTexts: existingTexts,
            onSaved: saved.add,
            onBackPressed: () => backCalls++,
          ),
        ),
      ],
    );
    await pumpRouterApp(tester, router, textScaler: textScaler);
    await tester.pumpAndSettle();
  }

  Future<void> enter(
    WidgetTester tester, {
    String? text,
    String? virtue,
    String? target,
  }) async {
    if (text != null) {
      await tester.enterText(
        find.byKey(const ValueKey('zikr_form_text_field')),
        text,
      );
    }
    if (virtue != null) {
      await tester.enterText(
        find.byKey(const ValueKey('zikr_form_virtue_field')),
        virtue,
      );
    }
    if (target != null) {
      await tester.enterText(
        find.byKey(const ValueKey('zikr_form_target_field')),
        target,
      );
    }
    await tester.pumpAndSettle();
  }

  Future<void> tapSave(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('zikr_form_save')));
    await tester.pumpAndSettle();
  }

  testWidgets('save stays disabled until the text has three Arabic letters', (
    tester,
  ) async {
    await pumpForm(tester);

    expect(find.text('إضافة ذكر'), findsOneWidget);
    expect(find.text('نص الذكر *'), findsOneWidget);
    expect(find.text('فضل الذكر (اختياري)'), findsOneWidget);
    expect(find.text('عدد المرات (اختياري)'), findsOneWidget);

    await enter(tester, text: 'سب');
    expect(find.text('اكتب 3 حروف عربية على الأقل'), findsOneWidget);

    await tapSave(tester);
    expect(saved, isEmpty);

    await enter(tester, text: 'سبحان الله');
    await tapSave(tester);

    expect(saved.single.text, 'سبحان الله');
    expect(saved.single.description, isNull);
    expect(saved.single.targetCount, 1);
  });

  testWidgets('saving reports the normalized text, virtue, and target', (
    tester,
  ) async {
    await pumpForm(tester);

    await enter(
      tester,
      text: '  سبحان   الله ',
      virtue: ' تُقال في الصباح ',
      target: '33',
    );
    await tapSave(tester);

    expect(saved.single.text, 'سبحان الله');
    expect(saved.single.description, 'تُقال في الصباح');
    expect(saved.single.targetCount, 33);
  });

  testWidgets('the text field takes Arabic only and the target nine digits', (
    tester,
  ) async {
    await pumpForm(tester);

    await enter(tester, text: 'abc سبحان ١٢', target: '12a٤5');

    String fieldText(int index) => tester
        .widget<EditableText>(find.byType(EditableText).at(index))
        .controller
        .text;
    expect(fieldText(0).trim(), 'سبحان');
    expect(fieldText(2), '125');

    // Six digits are now accepted; a ten-digit value stops at nine.
    await enter(tester, target: '123456');
    expect(fieldText(2), '123456');
    await enter(tester, target: '1234567890123');
    expect(fieldText(2), '123456789');
  });

  testWidgets('a nine-digit target up to the shared cap saves', (tester) async {
    await pumpForm(tester);

    await enter(tester, text: 'سبحان الله', target: '999999999');
    await tapSave(tester);

    expect(saved.single.targetCount, 999999999);
  });

  testWidgets('a duplicate text shows its message', (tester) async {
    await pumpForm(tester, existingTexts: ['سبحان الله']);

    await enter(tester, text: 'سبحان  الله');

    expect(find.text('الذكر ده موجود بالفعل'), findsOneWidget);
  });

  testWidgets('a target of zero shows its message', (tester) async {
    await pumpForm(tester);

    await enter(tester, text: 'سبحان الله', target: '0');

    expect(find.text('من 1 لـ 999,999,999'), findsOneWidget);
  });

  testWidgets('an original opens target-only with its text locked', (
    tester,
  ) async {
    const original = AzkarItem(
      id: 1,
      text: 'ذكر أول',
      description: 'فضل',
      targetCount: 3,
    );
    await pumpForm(tester, initialItem: original, isOriginal: true);

    expect(find.text('تعديل الذكر'), findsOneWidget);
    expect(find.byKey(const ValueKey('zikr_form_virtue_field')), findsNothing);
    final fields = tester.widgetList<TextFormField>(find.byType(TextFormField));
    expect(fields.first.enabled, isFalse);

    await enter(tester, target: '10');
    await tapSave(tester);

    expect(saved.single.id, 1);
    expect(saved.single.text, 'ذكر أول');
    expect(saved.single.description, 'فضل');
    expect(saved.single.targetCount, 10);
  });

  testWidgets('an untouched edit keeps save disabled until changed', (
    tester,
  ) async {
    const original = AzkarItem(id: 1, text: 'سبحان الله', targetCount: 33);
    await pumpForm(tester, initialItem: original);
    AppPressable save() => tester.widget<AppPressable>(
      find.byKey(const ValueKey('zikr_form_save')),
    );

    expect(save().onPressed, isNull);

    await enter(tester, target: '5');

    expect(save().onPressed, isNotNull);
  });

  testWidgets('closing a dirty form asks before discarding', (tester) async {
    await pumpForm(tester);
    await enter(tester, text: 'سبحان الله');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('تجاهل التعديلات؟'), findsOneWidget);

    await tester.tap(find.text('تجاهل'));
    await tester.pumpAndSettle();

    expect(backCalls, 1);
    expect(saved, isEmpty);
  });

  testWidgets('an untouched form closes immediately', (tester) async {
    await pumpForm(tester);

    await tester.tap(find.byIcon(AppIcons.back));
    await tester.pumpAndSettle();

    expect(find.text('تجاهل التعديلات؟'), findsNothing);
    expect(backCalls, 1);
  });

  testWidgets('holds up at 200% text scale', (tester) async {
    await pumpForm(
      tester,
      initialItem: const AzkarItem(id: 1, text: 'سبحان الله', targetCount: 33),
      textScaler: const TextScaler.linear(2),
    );

    expect(find.byKey(const ValueKey('zikr_form_text_field')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('zikr_form_target_field')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}

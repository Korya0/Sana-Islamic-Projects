import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_form_sheet.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  late List<({String text, int? target})> submitted;

  setUp(() => submitted = []);

  Future<void> pumpForm(
    WidgetTester tester, {
    String initialText = '',
    int? initialTarget,
    List<String> existingTexts = const [],
    bool saveSucceeds = true,
    Completer<bool>? submitGate,
  }) async {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => TasbeehFormSheet.show(
                  context,
                  title: 'إنشاء سبحة',
                  initialText: initialText,
                  initialTarget: initialTarget,
                  existingTexts: existingTexts,
                  onSubmit: (text, target) async {
                    submitted.add((text: text, target: target));
                    final gate = submitGate;
                    if (gate != null) return gate.future;
                    return saveSucceeds;
                  },
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ],
    );
    await pumpRouterApp(tester, router);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  AppPressable saveButton(WidgetTester tester) =>
      tester.widget<AppPressable>(find.widgetWithText(AppPressable, 'حفظ'));

  Future<void> enterText(
    WidgetTester tester, {
    String? text,
    String? target,
  }) async {
    if (text != null) {
      await tester.enterText(
        find.byKey(const ValueKey('tasbeeh_text_field')),
        text,
      );
    }
    if (target != null) {
      await tester.enterText(
        find.byKey(const ValueKey('tasbeeh_target_field')),
        target,
      );
    }
    await tester.pumpAndSettle();
  }

  testWidgets('save stays disabled until the text has three Arabic letters', (
    tester,
  ) async {
    await pumpForm(tester);
    expect(saveButton(tester).onPressed, isNull);

    await enterText(tester, text: 'سب');
    expect(saveButton(tester).onPressed, isNull);

    await enterText(tester, text: 'سبحان الله');
    expect(saveButton(tester).onPressed, isNotNull);
  });

  testWidgets('a duplicate text keeps save disabled', (tester) async {
    await pumpForm(tester, existingTexts: ['سبحان الله']);

    await enterText(tester, text: '  سبحان   الله ');

    expect(saveButton(tester).onPressed, isNull);
  });

  testWidgets('a target of zero keeps save disabled', (tester) async {
    await pumpForm(tester);

    await enterText(tester, text: 'سبحان الله', target: '0');

    expect(saveButton(tester).onPressed, isNull);
  });

  testWidgets('saving submits the normalized text and the target', (
    tester,
  ) async {
    await pumpForm(tester);
    await enterText(tester, text: '  سبحان   الله  ', target: '33');

    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(submitted.single.text, 'سبحان الله');
    expect(submitted.single.target, 33);
    expect(find.text('حفظ'), findsNothing);
  });

  testWidgets('closing with unsaved changes asks first', (tester) async {
    await pumpForm(tester);
    await enterText(tester, text: 'سبحان الله');

    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();
    expect(find.text('تجاهل التعديلات؟'), findsOneWidget);

    await tester.tap(find.text('تجاهل'));
    await tester.pumpAndSettle();
    expect(find.text('حفظ'), findsNothing);
    expect(submitted, isEmpty);
  });

  testWidgets('closing an untouched form closes immediately', (tester) async {
    await pumpForm(tester);

    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();

    expect(find.text('تجاهل التعديلات؟'), findsNothing);
    expect(find.text('حفظ'), findsNothing);
  });

  String fieldText(WidgetTester tester, int index) => tester
      .widget<EditableText>(find.byType(EditableText).at(index))
      .controller
      .text;

  testWidgets('the target field accepts nine English digits only', (
    tester,
  ) async {
    await pumpForm(tester);

    await enterText(tester, target: '12a٤5');
    expect(fieldText(tester, 1), '125');

    await enterText(tester, target: '123456');
    expect(fieldText(tester, 1), '123456');

    await enterText(tester, target: '1234567890123');
    expect(fieldText(tester, 1), '123456789');
  });

  testWidgets('a nine-digit target up to the shared cap saves', (tester) async {
    await pumpForm(tester);

    await enterText(tester, text: 'سبحان الله', target: '999999999');
    expect(saveButton(tester).onPressed, isNotNull);

    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(submitted.single.target, 999999999);
  });

  testWidgets('the text field accepts Arabic only', (tester) async {
    await pumpForm(tester);

    await enterText(tester, text: 'abc سبحان ١٢');

    expect(fieldText(tester, 0).trim(), 'سبحان');
    expect(fieldText(tester, 0), isNot(matches(RegExp('[a-zA-Z0-9٠-٩]'))));
  });

  testWidgets('validation messages show under the fields while typing', (
    tester,
  ) async {
    await pumpForm(tester);

    await enterText(tester, text: 'سب');
    expect(find.text('اكتب 3 حروف عربية على الأقل'), findsOneWidget);

    await enterText(tester, text: 'سبحان الله', target: '0');
    expect(find.text('اكتب 3 حروف عربية على الأقل'), findsNothing);
    expect(find.text('من 1 لـ 999,999,999'), findsOneWidget);
  });

  testWidgets('a duplicate shows its message', (tester) async {
    await pumpForm(tester, existingTexts: ['سبحان الله']);

    await enterText(tester, text: 'سبحان  الله');

    expect(find.text('الذكر ده موجود بالفعل'), findsOneWidget);
  });

  testWidgets('an untouched edit keeps save disabled until changed', (
    tester,
  ) async {
    await pumpForm(tester, initialText: 'سبحان الله', initialTarget: 33);

    expect(saveButton(tester).onPressed, isNull);

    await enterText(tester, target: '5');

    expect(saveButton(tester).onPressed, isNotNull);
  });

  testWidgets('system back asks before discarding changes', (tester) async {
    await pumpForm(tester);
    await enterText(tester, text: 'سبحان الله');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('تجاهل التعديلات؟'), findsOneWidget);
    expect(find.text('حفظ'), findsOneWidget);
  });

  testWidgets('a second save tap while submitting submits once', (
    tester,
  ) async {
    final gate = Completer<bool>();
    await pumpForm(tester, submitGate: gate);
    await enterText(tester, text: 'سبحان الله');

    await tester.tap(find.text('حفظ'));
    await tester.pump();
    await tester.tap(find.text('حفظ'));
    await tester.pump();

    expect(submitted, hasLength(1));
    expect(saveButton(tester).onPressed, isNull);

    gate.complete(true);
    await tester.pumpAndSettle();

    expect(submitted, hasLength(1));
    expect(find.text('حفظ'), findsNothing);
  });

  testWidgets('save stays disabled while the sheet exits after success', (
    tester,
  ) async {
    await pumpForm(tester);
    await enterText(tester, text: 'سبحان الله');

    await tester.tap(find.text('حفظ'));
    await tester.pump();

    expect(saveButton(tester).onPressed, isNull);

    await tester.pumpAndSettle();
    expect(submitted, hasLength(1));
    expect(find.text('حفظ'), findsNothing);
  });
}

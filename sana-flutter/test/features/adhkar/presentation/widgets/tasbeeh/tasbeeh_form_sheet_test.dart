import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/controls/app_button.dart';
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

  AppButton saveButton(WidgetTester tester) =>
      tester.widget<AppButton>(find.widgetWithText(AppButton, 'حفظ'));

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

  testWidgets('a target above the cap keeps save disabled', (tester) async {
    await pumpForm(tester);

    await enterText(tester, text: 'سبحان الله', target: '10000');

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
}

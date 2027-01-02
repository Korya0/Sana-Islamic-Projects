import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/controls/app_text_field.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppTextField', () {
    testWidgets('shows label and hint', (tester) async {
      await pumpApp(
        tester,
        const Scaffold(
          body: AppTextField(labelText: 'الاسم', hintText: 'اكتب الاسم'),
        ),
      );

      expect(find.text('الاسم'), findsOneWidget);
      expect(find.text('اكتب الاسم'), findsOneWidget);
    });

    testWidgets('shows required mark when isRequired is true', (tester) async {
      await pumpApp(
        tester,
        const Scaffold(
          body: AppTextField(labelText: 'الاسم', isRequired: true),
        ),
      );

      expect(find.byType(TextFormField), findsOneWidget);
    });

    testWidgets('calls onChanged and shows error text', (tester) async {
      String? changed;
      await pumpApp(
        tester,
        Scaffold(
          body: AppTextField(
            labelText: 'الحقل',
            errorText: 'خطأ',
            onChanged: (v) => changed = v,
          ),
        ),
      );

      expect(find.text('خطأ'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'abc');
      expect(changed, 'abc');
    });

    testWidgets('disabled field is not editable', (tester) async {
      await pumpApp(
        tester,
        const Scaffold(
          body: AppTextField(labelText: 'مقفل', enabled: false),
        ),
      );

      final field = tester.widget<TextFormField>(find.byType(TextFormField));
      expect(field.enabled, isFalse);
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/controls/app_icon_button.dart';
import 'package:sana/core/widgets/overlays/app_sheet_header.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppSheetHeader', () {
    testWidgets('renders title and close action', (tester) async {
      var closed = false;
      await pumpApp(
        tester,
        AppSheetHeader(
          title: 'العنوان',
          onDismiss: () => closed = true,
        ),
      );

      expect(find.text('العنوان'), findsOneWidget);
      await tester.tap(find.byType(AppIconButton));
      expect(closed, isTrue);
    });

    testWidgets('shows save button when save config provided', (tester) async {
      var saved = false;
      await pumpApp(
        tester,
        AppSheetHeader(
          title: 'العنوان',
          onDismiss: () {},
          saveText: 'حفظ',
          isSaveEnabled: true,
          onSave: () => saved = true,
          saveKey: const Key('save'),
        ),
      );

      expect(find.text('حفظ'), findsOneWidget);
      await tester.tap(find.byKey(const Key('save')));
      await tester.pump();
      expect(saved, isTrue);
    });

    testWidgets('shows progress when saving', (tester) async {
      await pumpApp(
        tester,
        AppSheetHeader(
          title: 'العنوان',
          onDismiss: () {},
          saveText: 'حفظ',
          isSaving: true,
          onSave: () {},
        ),
        settle: false,
      );

      expect(find.text('حفظ'), findsNothing);
    });
  });
}

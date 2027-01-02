import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:sana/app.dart';
import 'package:sana/core/app_initializer.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/overlays/app_sheet_header.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/detail/name_detail_sheet.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/name_of_allah_grid_card.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('home -> grid -> search -> name tap opens details sheet', (
    tester,
  ) async {
    await AppInitializer.initialize();
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    await tester.tap(find.text('أسماء الله الحسنى'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(AppIcons.search));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'غيرموجود');
    await tester.pumpAndSettle();
    expect(find.text('لا توجد أسماء مطابقة لبحثك'), findsOneWidget);
    await tester.tap(find.text('مسح البحث'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'الأول');
    await tester.pumpAndSettle();
    expect(find.byType(NameOfAllahGridCard), findsOneWidget);

    await tester.tap(find.byType(NameOfAllahGridCard).first);
    await tester.pumpAndSettle();

    // The details live in a bottom sheet: core sections are visible,
    // and there is no previous/next navigation between names.
    expect(find.byType(NameDetailSheet), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(NameDetailSheet),
        matching: find.text('المعنى المختصر'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(NameDetailSheet),
        matching: find.text('الشرح'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('names_next')), findsNothing);
    expect(find.byKey(const ValueKey('names_previous')), findsNothing);

    await tester.tap(
      find.descendant(
        of: find.byType(AppSheetHeader),
        matching: find.byIcon(AppIcons.close),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NameDetailSheet), findsNothing);
    expect(find.byType(NameOfAllahGridCard), findsOneWidget);
  });
}

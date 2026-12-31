import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/l10n/generated/app_localizations.dart';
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
              categoryTitle: 'category',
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
    final l10n = AppLocalizations.of(
      tester.element(find.byType(AdhkarCategoryActionsSheet)),
    );

    expect(find.text(l10n.adhkarOptions), findsOneWidget);
    expect(find.text(l10n.adhkarFavoritePin), findsOneWidget);
    expect(find.text(l10n.reminderSheetTitle), findsOneWidget);
    expect(find.text(l10n.categoryEditorEditTitle), findsOneWidget);
    expect(find.text(l10n.categoryMenuDelete), findsNothing);
    expect(find.text(l10n.categoryMenuRestore), findsNothing);
  });

  testWidgets('a custom category offers delete', (tester) async {
    await openSheet(tester, isFavorite: false, isCustom: true);
    final l10n = AppLocalizations.of(
      tester.element(find.byType(AdhkarCategoryActionsSheet)),
    );

    expect(find.text(l10n.categoryMenuDelete), findsOneWidget);
    expect(find.text(l10n.categoryMenuRestore), findsNothing);
  });

  testWidgets('a modified built-in offers restore', (tester) async {
    await openSheet(tester, isFavorite: false, isBuiltInModified: true);
    final l10n = AppLocalizations.of(
      tester.element(find.byType(AdhkarCategoryActionsSheet)),
    );

    expect(find.text(l10n.categoryMenuRestore), findsOneWidget);
    expect(find.text(l10n.categoryMenuDelete), findsNothing);
  });

  testWidgets('the pin action reports pin or unpin', (tester) async {
    final pin = await openSheet(tester, isFavorite: false);
    final l10n = AppLocalizations.of(
      tester.element(find.byType(AdhkarCategoryActionsSheet)),
    );
    await tester.tap(find.text(l10n.adhkarFavoritePin));
    await tester.pumpAndSettle();
    expect(pin.value, AdhkarCategoryAction.pin);

    final unpin = await openSheet(tester, isFavorite: true);
    final l10nUnpin = AppLocalizations.of(
      tester.element(find.byType(AdhkarCategoryActionsSheet)),
    );
    await tester.tap(find.text(l10nUnpin.adhkarFavoriteUnpin));
    await tester.pumpAndSettle();
    expect(unpin.value, AdhkarCategoryAction.unpin);
  });

  testWidgets('the reminder action reports it', (tester) async {
    final result = await openSheet(tester, isFavorite: false);
    final l10n = AppLocalizations.of(
      tester.element(find.byType(AdhkarCategoryActionsSheet)),
    );

    await tester.tap(find.text(l10n.reminderSheetTitle));
    await tester.pumpAndSettle();

    expect(result.value, AdhkarCategoryAction.reminder);
  });

  testWidgets('the action rows are proper tap targets', (tester) async {
    await openSheet(tester, isFavorite: false, isCustom: true);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  });
}

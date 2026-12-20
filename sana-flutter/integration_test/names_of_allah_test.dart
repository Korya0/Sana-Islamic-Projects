import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:sana/app.dart';
import 'package:sana/core/app_initializer.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/detail/name_detail_hero_card.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/detail/name_detail_related_names.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/name_of_allah_grid_card.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('home -> grid -> search -> detail -> prev/next -> related name', (
    tester,
  ) async {
    await AppInitializer.initialize();
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    await tester.tap(find.text('أسماء الله الحسنى'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(AppIcons.search));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'الأول');
    await tester.pumpAndSettle();
    expect(find.byType(NameOfAllahGridCard), findsOneWidget);

    await tester.tap(find.byType(NameOfAllahGridCard).first);
    await tester.pumpAndSettle();

    // Sequential navigation: Previous is disabled on the first name.
    expect(
      tester
          .widget<AppPressable>(find.byKey(const ValueKey('names_previous')))
          .onPressed,
      isNull,
    );
    await tester.tap(find.byKey(const ValueKey('names_next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('names_previous')));
    await tester.pumpAndSettle();

    // Related name chip opens that name.
    final chip = find
        .descendant(
          of: find.byType(NameDetailRelatedNames),
          matching: find.byType(AppPressable),
        )
        .first;
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();
    final chipLabel = tester
        .widget<Text>(
          find.descendant(of: chip, matching: find.byType(Text)).first,
        )
        .data!;
    await tester.tap(chip);
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(NameDetailHeroCard),
        matching: find.text(chipLabel),
      ),
      findsOneWidget,
    );
  });
}

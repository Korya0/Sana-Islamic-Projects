import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/l10n/generated/app_localizations.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/app_scroll_behavior.dart';

Widget _harness(ScrollController controller, int itemCount) {
  return MaterialApp(
    theme: AppTheme.light(),
    scrollBehavior: const AppScrollBehavior(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: ListView.builder(
        controller: controller,
        itemCount: itemCount,
        itemBuilder: (context, index) =>
            SizedBox(height: 80, child: Text('item $index')),
      ),
    ),
  );
}

void main() {
  testWidgets('fitting content has no needless scroll', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_harness(controller, 1));
    await tester.pumpAndSettle();

    expect(find.byType(Scrollable), findsOneWidget);
    expect(controller.position.extentAfter, closeTo(0, 0.01));
  });

  testWidgets('tall content is scrollable', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_harness(controller, 100));
    await tester.pumpAndSettle();

    expect(find.byType(Scrollable), findsOneWidget);
    expect(controller.position.extentAfter, greaterThan(0));
  });
}

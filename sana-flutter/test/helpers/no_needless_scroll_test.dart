import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/theme/app_spacing.dart';

import 'pump_app.dart';

// Asserts insets live inside the scroll and fitting content does not scroll.
void main() {
  Future<double> extentAfter(WidgetTester tester, double childHeight) async {
    await pumpApp(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: ListView(
            padding: EdgeInsetsDirectional.fromSTEB(
              context.screenPaddingX,
              context.topPadding + AppSpacing.s16,
              context.screenPaddingX,
              context.screenBottom,
            ),
            children: [SizedBox(height: childHeight)],
          ),
        ),
      ),
    );
    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    return scrollable.position.extentAfter;
  }

  testWidgets('fitting content has no scroll extent', (tester) async {
    expect(await extentAfter(tester, AppSpacing.s48), 0);
  });

  testWidgets('tall content keeps a positive scroll extent', (tester) async {
    expect(await extentAfter(tester, AppSpacing.s48 * 40), greaterThan(0));
  });
}

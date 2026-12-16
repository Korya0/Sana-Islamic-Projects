import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/home/presentation/views/home_view.dart';

import '../../../../helpers/pump_app.dart';

// Main home renders the composed adhkar section in light and dark.
void main() {
  const section = SizedBox(key: Key('adhkarSection'), height: 10);

  testWidgets('shows the composed section in light', (tester) async {
    await pumpApp(tester, const HomeView(adhkarSection: section));

    expect(find.byType(HomeView), findsOneWidget);
    expect(find.byKey(const Key('adhkarSection')), findsOneWidget);
  });

  testWidgets('shows the composed section in dark', (tester) async {
    await pumpApp(
      tester,
      const HomeView(adhkarSection: section),
      brightness: Brightness.dark,
    );

    expect(find.byKey(const Key('adhkarSection')), findsOneWidget);
  });
}

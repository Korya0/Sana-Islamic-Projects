import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/home/presentation/views/home_view.dart';

import '../../../../helpers/pump_app.dart';

// Placeholder home renders its localized title in light and dark.
void main() {
  testWidgets('shows app title in light', (tester) async {
    // The temporary preview animates forever (circle + shimmer).
    await pumpApp(tester, const HomeView(), settle: false);

    expect(find.byType(HomeView), findsOneWidget);
    expect(find.text('سَـنَـا'), findsOneWidget);
  });

  testWidgets('shows app title in dark', (tester) async {
    await pumpApp(
      tester,
      const HomeView(),
      brightness: Brightness.dark,
      settle: false,
    );

    expect(find.text('سَـنَـا'), findsOneWidget);
  });
}

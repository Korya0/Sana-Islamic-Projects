import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/app_delayed_skeleton.dart';

void main() {
  const child = Text('محتوى');
  const skeleton = Text('هيكل');

  Widget wrap({required bool loading}) => MaterialApp(
    home: AppDelayedSkeleton(
      loading: loading,
      skeleton: skeleton,
      child: child,
    ),
  );

  testWidgets('shows the child immediately when not loading', (tester) async {
    await tester.pumpWidget(wrap(loading: false));

    expect(find.text('محتوى'), findsOneWidget);
    expect(find.text('هيكل'), findsNothing);
  });

  testWidgets('holds the skeleton back until the delay passes', (tester) async {
    await tester.pumpWidget(wrap(loading: true));

    expect(find.text('هيكل'), findsNothing);

    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('هيكل'), findsOneWidget);
  });

  testWidgets('a load finishing inside the window never flashes bones', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(loading: true));
    await tester.pumpWidget(wrap(loading: false));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('محتوى'), findsOneWidget);
    expect(find.text('هيكل'), findsNothing);
  });
}

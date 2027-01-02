import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/app_skeleton.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('AppSkeleton', () {
    testWidgets('renders child wrapped in skeletonizer', (tester) async {
      await pumpApp(
        tester,
        const AppSkeleton(
          child: SizedBox(width: 40, height: 10),
        ),
        settle: false,
      );

      expect(find.byType(AppSkeleton), findsOneWidget);
      expect(find.byType(SizedBox), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });

  group('AppDelayedSkeleton', () {
    const child = Text('content');
    const skeleton = Text('skeleton');

    Widget wrap({required bool loading}) => MaterialApp(
      home: AppDelayedSkeleton(
        loading: loading,
        skeleton: skeleton,
        child: child,
      ),
    );

    testWidgets('shows the child immediately when not loading', (tester) async {
      await tester.pumpWidget(wrap(loading: false));

      expect(find.text('content'), findsOneWidget);
      expect(find.text('skeleton'), findsNothing);
    });

    testWidgets('holds the skeleton back until the delay passes', (tester) async {
      await tester.pumpWidget(wrap(loading: true));

      expect(find.text('skeleton'), findsNothing);

      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('skeleton'), findsOneWidget);
    });

    testWidgets('a load finishing inside the window never flashes bones', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(loading: true));
      await tester.pumpWidget(wrap(loading: false));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('content'), findsOneWidget);
      expect(find.text('skeleton'), findsNothing);
    });
  });
}

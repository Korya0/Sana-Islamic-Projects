import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/animations/app_shimmer.dart';
import 'package:sana/core/widgets/animations/app_shimmer_theme.dart';

void main() {
  group('AppShimmer', () {
    testWidgets('renders its child with the default theme settings', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: const AppShimmer(child: Text('Loading')),
        ),
      );
      await tester.pump();

      expect(find.text('Loading'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shimmer band animates while motion is allowed', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AppShimmer(child: SizedBox(width: 100, height: 50)),
        ),
      );
      await tester.pump(const Duration(milliseconds: 700));

      expect(find.byType(ShaderMask), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('reduced motion renders the child without the band', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: AppShimmer(child: SizedBox(width: 100, height: 50)),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 700));

      expect(find.byType(ShaderMask), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('falls back to defaults without a registered theme', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: AppShimmer(child: Text('Loading'))),
      );
      await tester.pump();

      expect(find.text('Loading'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('accepts custom settings from the app theme', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(
            shimmer: const AppShimmerTheme(
              color: Color(0xFF112233),
              peakAlpha: AppConstants.half50,
              duration: Duration(milliseconds: 700),
              bandFactor: AppConstants.band50,
              sweepFactor: AppConstants.sweep80,
            ),
          ),
          home: const AppShimmer(child: Text('Loading')),
        ),
      );
      await tester.pump();

      expect(find.text('Loading'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

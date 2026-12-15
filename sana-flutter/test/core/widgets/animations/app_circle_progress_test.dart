import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/widgets/animations/app_circle_progress.dart';

void main() {
  group('AppCircleProgress', () {
    testWidgets('renders a circular indicator at the requested size', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Center(
            child: AppCircleProgress(
              size: AppSpacing.s32,
              color: Color(0xFF112233),
            ),
          ),
        ),
      );
      await tester.pump();

      final indicator = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(indicator.color, const Color(0xFF112233));
      expect(
        tester.getSize(find.byType(AppCircleProgress)),
        const Size(32, 32),
      );
      expect(tester.takeException(), isNull);
    });
  });
}

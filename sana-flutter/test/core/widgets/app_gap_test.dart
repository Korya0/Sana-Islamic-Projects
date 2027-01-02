import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/app_gap.dart';

void main() {
  group('AppGap', () {
    testWidgets('vertical gap creates sized box with height', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AppGap(12)));
      final box = tester.widget<SizedBox>(find.byType(SizedBox));
      expect(box.height, 12);
      expect(box.width, isNull);
    });

    testWidgets('horizontal gap creates sized box with width', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AppGap.horizontal(8)));
      final box = tester.widget<SizedBox>(find.byType(SizedBox));
      expect(box.width, 8);
      expect(box.height, isNull);
    });
  });
}

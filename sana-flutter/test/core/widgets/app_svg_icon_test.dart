import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/constants/app_assets.dart';
import 'package:sana/core/widgets/app_svg_icon.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('AppSvgIcon', () {
    testWidgets('renders svg icon with size', (tester) async {
      await pumpApp(
        tester,
        const AppSvgIcon(AppAssets.tasbih, size: 24),
      );

      expect(find.byType(AppSvgIcon), findsOneWidget);
    });

    testWidgets('flips horizontally when flipX is true', (tester) async {
      await pumpApp(
        tester,
        const AppSvgIcon(AppAssets.tasbih, size: 24, flipX: true),
      );

      expect(find.byType(Transform), findsWidgets);
    });
  });
}

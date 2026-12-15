import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/animations/app_marquee_scroller.dart';

void main() {
  group('AppMarqueeScroller', () {
    double scrollPixels(WidgetTester tester) {
      final scrollView = tester.widget<SingleChildScrollView>(
        find.byType(SingleChildScrollView),
      );
      return scrollView.controller!.position.pixels;
    }

    Widget host({required bool reducedMotion}) {
      return MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reducedMotion),
          child: const Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 200,
              child: AppMarqueeScroller(
                text: 'A very long scrolling text for the marquee test',
                style: TextStyle(fontSize: 14),
                contentWidth: 300,
                viewportWidth: 200,
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('scrolls after the pause when motion is allowed', (
      tester,
    ) async {
      await tester.pumpWidget(host(reducedMotion: false));
      await tester.pump(const Duration(seconds: 3));

      expect(scrollPixels(tester), greaterThan(0));
    });

    testWidgets('stays at the start when motion is reduced', (tester) async {
      await tester.pumpWidget(host(reducedMotion: true));
      await tester.pump(const Duration(seconds: 3));

      expect(scrollPixels(tester), 0);
    });
  });
}

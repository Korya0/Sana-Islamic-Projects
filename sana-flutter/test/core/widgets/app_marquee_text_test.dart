import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/app_marquee_text.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('AppMarqueeText', () {
    const style = TextStyle(fontSize: 14);
    const longText = 'A very long scrolling text for the marquee test';

    // A tight parent would override SizedBox(width:), so cap the width
    // with maxWidth constraints instead.
    Widget inNarrowBox(Widget child) => Align(
      alignment: AlignmentDirectional.topStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 120),
        child: child,
      ),
    );

    testWidgets('short text renders statically without scrolling', (
      tester,
    ) async {
      await pumpApp(
        tester,
        const SizedBox(
          width: 300,
          child: AppMarqueeText(text: 'short label', style: style),
        ),
      );

      expect(find.text('short label'), findsOneWidget);
      expect(find.byType(AppMarqueeScroller), findsNothing);
      expect(tester.takeException(), isNull);
    });

    // Manual pumps instead of pumpApp: the marquee ticker never settles.
    Future<void> pumpMarquee(WidgetTester tester, Widget child) async {
      await tester.pumpWidget(MaterialApp(home: child));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
    }

    testWidgets('long text switches to the marquee scroller', (tester) async {
      await pumpMarquee(
        tester,
        inNarrowBox(const AppMarqueeText(text: longText, style: style)),
      );

      expect(find.byType(AppMarqueeScroller), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('re-measures when the text changes', (tester) async {
      await pumpMarquee(
        tester,
        inNarrowBox(const AppMarqueeText(text: 'short', style: style)),
      );
      expect(find.byType(AppMarqueeScroller), findsNothing);

      await pumpMarquee(
        tester,
        inNarrowBox(const AppMarqueeText(text: longText, style: style)),
      );

      expect(find.byType(AppMarqueeScroller), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('reduced motion renders static ellipsized text', (
      tester,
    ) async {
      await pumpApp(
        tester,
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: inNarrowBox(
            const AppMarqueeText(text: longText, style: style),
          ),
        ),
      );

      expect(find.byType(AppMarqueeScroller), findsNothing);
      expect(find.text(longText), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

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

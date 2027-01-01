import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/app_number_text.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  group('AppNumberText', () {
    testWidgets('shows the full value in Arabic digits below 1,000', (
      tester,
    ) async {
      await pumpApp(
        tester,
        Builder(
          builder: (context) =>
              AppNumberText(999, style: AppTextStyles.font24W700Brand(context)),
        ),
      );

      expect(find.text('٩٩٩'), findsOneWidget);
    });

    testWidgets('shows thousands compactly with the unit word', (tester) async {
      await pumpApp(
        tester,
        Builder(
          builder: (context) => AppNumberText(
            12345,
            style: AppTextStyles.font24W700Brand(context),
          ),
        ),
      );

      expect(find.text('١٢٫٣ ألف'), findsOneWidget);
    });

    testWidgets('shows millions compactly with the unit word', (tester) async {
      await pumpApp(
        tester,
        Builder(
          builder: (context) => AppNumberText(
            1200000,
            style: AppTextStyles.font24W700Brand(context),
          ),
        ),
      );

      expect(find.text('١٫٢ مليون'), findsOneWidget);
    });

    testWidgets('uses the next unit when rounding crosses the boundary', (
      tester,
    ) async {
      await pumpApp(
        tester,
        Builder(
          builder: (context) => AppNumberText(
            999999999,
            style: AppTextStyles.font24W700Brand(context),
          ),
        ),
      );

      expect(find.text('١ مليار'), findsOneWidget);
    });

    testWidgets('exposes the full un-abbreviated value to screen readers', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();

      await pumpApp(
        tester,
        Builder(
          builder: (context) => AppNumberText(
            12345,
            style: AppTextStyles.font24W700Brand(context),
          ),
        ),
      );

      expect(find.bySemanticsLabel('١٢٣٤٥'), findsOneWidget);
      expect(find.bySemanticsLabel('١٢٫٣ ألف'), findsNothing);
      semantics.dispose();
    });

    testWidgets('uses a caller-provided accessibility label verbatim', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();

      await pumpApp(
        tester,
        Builder(
          builder: (context) => AppNumberText(
            12345,
            semanticsLabel: 'باقي ١٢٣٤٥ من ٩٩٩٩٩٩',
            style: AppTextStyles.font24W700Brand(context),
          ),
        ),
      );

      expect(find.bySemanticsLabel('باقي ١٢٣٤٥ من ٩٩٩٩٩٩'), findsOneWidget);
      expect(find.bySemanticsLabel('١٢٣٤٥'), findsNothing);
      semantics.dispose();
    });

    testWidgets('does not overflow at the maximum value and 2.0 text scale', (
      tester,
    ) async {
      await pumpApp(
        tester,
        Builder(
          builder: (context) => Center(
            child: SizedBox(
              width: 56,
              child: AppNumberText(
                999999999,
                style: AppTextStyles.font24W700Brand(context),
              ),
            ),
          ),
        ),
        textScaler: const TextScaler.linear(2),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('١ مليار'), findsOneWidget);
    });
  });
}

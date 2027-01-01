import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/app_top_bar.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('AppTopBar', () {
    testWidgets('extends AppBar with standard height', (tester) async {
      await pumpApp(tester, Scaffold(appBar: AppTopBar(title: 'عنوان')));

      final appBarFinder = find.byType(AppTopBar);
      expect(appBarFinder, findsOneWidget);
      expect(tester.widget(appBarFinder), isA<AppBar>());
      expect(tester.getSize(appBarFinder).height, kToolbarHeight);
    });

    testWidgets('shows back button when route can pop', (tester) async {
      final semantics = tester.ensureSemantics();

      await pumpApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => Scaffold(appBar: AppTopBar(title: 'عنوان')),
              ),
            ),
            child: const Text('go'),
          ),
        ),
      );

      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();

      expect(find.byType(AppTopBar), findsOneWidget);
      expect(find.bySemanticsLabel('رجوع'), findsOneWidget);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      semantics.dispose();
    });
  });
}

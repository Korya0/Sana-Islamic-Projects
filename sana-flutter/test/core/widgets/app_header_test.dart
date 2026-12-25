import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/app_header.dart';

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

    testWidgets('back button is labeled for screen readers', (tester) async {
      final semantics = tester.ensureSemantics();

      await pumpApp(tester, Scaffold(appBar: AppTopBar(title: 'عنوان')));

      expect(find.bySemanticsLabel('رجوع'), findsOneWidget);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      semantics.dispose();
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/app_header.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('AppTopBar', () {
    testWidgets('back button is labeled for screen readers', (tester) async {
      final semantics = tester.ensureSemantics();

      await pumpApp(tester, const Scaffold(body: AppTopBar(title: 'عنوان')));

      expect(find.bySemanticsLabel('رجوع'), findsOneWidget);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      semantics.dispose();
    });
  });

  group('AppSliverAppBar', () {
    testWidgets('back button is labeled for screen readers', (tester) async {
      final semantics = tester.ensureSemantics();

      await pumpApp(
        tester,
        const Scaffold(
          body: CustomScrollView(slivers: [AppSliverAppBar(title: 'عنوان')]),
        ),
      );

      expect(find.bySemanticsLabel('رجوع'), findsOneWidget);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      semantics.dispose();
    });
  });
}

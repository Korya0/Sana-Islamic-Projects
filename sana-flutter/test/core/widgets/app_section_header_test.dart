import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/app_section_header.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('AppSectionHeader', () {
    testWidgets('renders title', (tester) async {
      await pumpApp(tester, const AppSectionHeader(title: 'القسم'));
      expect(find.text('القسم'), findsOneWidget);
    });

    testWidgets('renders trailing widget when provided', (tester) async {
      await pumpApp(
        tester,
        const AppSectionHeader(
          title: 'القسم',
          trailing: Icon(Icons.more_horiz),
        ),
      );

      expect(find.text('القسم'), findsOneWidget);
      expect(find.byIcon(Icons.more_horiz), findsOneWidget);
    });
  });
}

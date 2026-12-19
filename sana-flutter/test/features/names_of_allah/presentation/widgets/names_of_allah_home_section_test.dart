import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/names_of_allah/presentation/widgets/names_of_allah_home_section.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  testWidgets('shows the title and subtitle and fires onTap', (tester) async {
    var tapped = false;
    await pumpApp(
      tester,
      Scaffold(body: NamesOfAllahHomeSection(onTap: () => tapped = true)),
    );

    expect(find.text('أسماء الله الحسنى'), findsOneWidget);
    expect(find.text('٩٩ اسماً بمعانيها وأدلتها'), findsOneWidget);

    await tester.tap(find.byType(NamesOfAllahHomeSection));
    expect(tapped, isTrue);
  });
}

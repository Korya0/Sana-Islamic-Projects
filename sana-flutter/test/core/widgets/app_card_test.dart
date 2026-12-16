import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/app_card.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('renders its child inside the card frame', (tester) async {
    await pumpApp(tester, const AppCard(child: Text('محتوى الكارت')));

    expect(find.text('محتوى الكارت'), findsOneWidget);
  });

  testWidgets('uses the default padding and accepts a custom one', (
    tester,
  ) async {
    const custom = EdgeInsets.all(2);
    await pumpApp(tester, const AppCard(child: SizedBox()));

    List<EdgeInsetsGeometry> paddings() => tester
        .widgetList<Padding>(
          find.descendant(
            of: find.byType(AppCard),
            matching: find.byType(Padding),
          ),
        )
        .map((padding) => padding.padding)
        .toList();

    expect(paddings(), contains(const EdgeInsets.all(12)));

    await pumpApp(tester, const AppCard(padding: custom, child: SizedBox()));

    expect(paddings(), contains(custom));
  });
}

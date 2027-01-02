import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/app_svg_icon.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/names_of_allah_home_section.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  testWidgets('shows only the icon and title', (tester) async {
    await pumpApp(tester, const Scaffold(body: NamesOfAllahHomeSection()));

    expect(find.byType(AppSvgIcon), findsOneWidget);
    expect(find.text('أسماء الله الحسنى'), findsOneWidget);
    expect(find.text('٩٩ اسماً بمعانيها وأدلتها'), findsNothing);
  });
}

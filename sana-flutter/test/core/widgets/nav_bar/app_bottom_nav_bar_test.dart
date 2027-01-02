import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/nav_bar/app_bottom_nav_bar.dart';
import 'package:sana/core/widgets/nav_bar/bottom_nav_tab_config.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppBottomNavBar', () {
    testWidgets('renders tabs and reports selection', (tester) async {
      var selected = -1;
      final tabs = [
        BottomNavTabConfig(
          labelBuilder: (_) => 'الرئيسية',
          iconBuilder: (color) => Icon(Icons.home, color: color),
        ),
        BottomNavTabConfig(
          labelBuilder: (_) => 'الإعدادات',
          iconBuilder: (color) => Icon(Icons.settings, color: color),
        ),
      ];

      await pumpApp(
        tester,
        Scaffold(
          bottomNavigationBar: AppBottomNavBar(
            tabs: tabs,
            currentIndex: 0,
            onTabSelected: (i) => selected = i,
          ),
        ),
      );

      expect(find.text('الرئيسية'), findsOneWidget);
      expect(find.text('الإعدادات'), findsOneWidget);
      await tester.tap(find.text('الإعدادات'));
      await tester.pump();
      expect(selected, 1);
    });
  });
}

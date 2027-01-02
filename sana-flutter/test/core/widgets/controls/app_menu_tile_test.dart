import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/controls/app_menu_tile.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppMenuTile / AppMenuList / AppListTile', () {
    testWidgets('AppMenuTile renders and taps when enabled', (tester) async {
      var taps = 0;
      await pumpApp(
        tester,
        AppMenuTile(
          icon: Icons.edit,
          label: 'تعديل',
          onPressed: () => taps++,
        ),
      );

      expect(find.text('تعديل'), findsOneWidget);
      expect(find.byIcon(Icons.edit), findsOneWidget);
      await tester.tap(find.text('تعديل'));
      expect(taps, 1);
    });

    testWidgets('AppMenuTile disabled when onPressed is null', (tester) async {
      await pumpApp(
        tester,
        const AppMenuTile(
          icon: Icons.delete,
          label: 'حذف',
          onPressed: null,
          isDanger: true,
        ),
      );

      await tester.tap(find.text('حذف'));
      expect(tester.takeException(), isNull);
    });

    testWidgets('AppMenuList renders children with dividers', (tester) async {
      await pumpApp(
        tester,
        AppMenuList(
          children: [
            AppMenuTile(icon: Icons.edit, label: 'تعديل', onPressed: () {}),
            AppMenuTile(icon: Icons.delete, label: 'حذف', onPressed: () {}),
          ],
        ),
      );

      expect(find.byType(AppMenuTile), findsNWidgets(2));
      expect(find.byType(Divider), findsOneWidget);
    });

    testWidgets('AppListTile renders leading/trailing and tap', (tester) async {
      var tapped = false;
      await pumpApp(
        tester,
        AppListTile(
          leading: const Icon(Icons.settings),
          title: 'الإعدادات',
          trailing: const Icon(Icons.chevron_right),
          onPressed: () => tapped = true,
        ),
      );

      expect(find.text('الإعدادات'), findsOneWidget);
      expect(find.byIcon(Icons.settings), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
      await tester.tap(find.text('الإعدادات'));
      expect(tapped, isTrue);
    });
  });
}

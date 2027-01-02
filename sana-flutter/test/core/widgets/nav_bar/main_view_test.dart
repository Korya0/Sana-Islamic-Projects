import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/core/widgets/nav_bar/app_bottom_nav_bar.dart';
import 'package:sana/core/widgets/nav_bar/main_view.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('MainView', () {
    GoRouter buildRouter() {
      return GoRouter(
        initialLocation: '/a',
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (context, state, navigationShell) =>
                MainView(navigationShell: navigationShell),
            branches: [
              StatefulShellBranch(routes: [
                GoRoute(path: '/a', builder: (context, state) => const Text('A')),
              ]),
              StatefulShellBranch(routes: [
                GoRoute(path: '/b', builder: (context, state) => const Text('B')),
              ]),
              StatefulShellBranch(routes: [
                GoRoute(path: '/c', builder: (context, state) => const Text('C')),
              ]),
            ],
          ),
        ],
      );
    }

    testWidgets('renders shell body and custom bottom nav', (tester) async {
      final router = buildRouter();
      addTearDown(router.dispose);

      await pumpRouterApp(tester, router);
      await tester.pumpAndSettle();

      expect(find.text('A'), findsOneWidget);
      expect(find.byType(AppBottomNavBar), findsOneWidget);
    });

    testWidgets('tapping a tab switches branch', (tester) async {
      final router = buildRouter();
      addTearDown(router.dispose);

      await pumpRouterApp(tester, router);
      await tester.pumpAndSettle();

      final navItems = find.descendant(
        of: find.byType(AppBottomNavBar),
        matching: find.byType(AppPressable),
      );
      await tester.tap(navItems.at(2));
      await tester.pumpAndSettle();

      expect(find.text('C'), findsOneWidget);
      expect(find.text('A'), findsNothing);
    });

    testWidgets('back on non-root branch returns to first branch', (tester) async {
      final router = buildRouter();
      addTearDown(router.dispose);

      await pumpRouterApp(tester, router);
      await tester.pumpAndSettle();

      final navItems = find.descendant(
        of: find.byType(AppBottomNavBar),
        matching: find.byType(AppPressable),
      );
      await tester.tap(navItems.at(2));
      await tester.pumpAndSettle();
      expect(find.text('C'), findsOneWidget);

      // Simulate Android/system back.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('A'), findsOneWidget);
    });
  });
}

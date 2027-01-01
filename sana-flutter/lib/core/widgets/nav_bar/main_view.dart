import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:sana/core/widgets/nav_bar/app_bottom_nav_bar.dart';
import 'package:sana/core/widgets/nav_bar/bottom_nav_tab_config.dart';

class MainView extends StatelessWidget {
  const MainView({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: navigationShell.currentIndex == 0,
    onPopInvokedWithResult: (didPop, _) {
      if (didPop) return;
      navigationShell.goBranch(0, initialLocation: true);
    },
    child: Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppBottomNavBar(
        tabs: mainBottomNavTabs(context),
        currentIndex: navigationShell.currentIndex,
        onTabSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
      ),
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:sana/core/constants/app_assets.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_svg_icon.dart';
import 'package:sana/core/widgets/navigation/app_bottom_nav_bar.dart';
import 'package:sana/core/widgets/navigation/bottom_nav_tab_config.dart';

Widget _homeTabIcon(Color color) =>
    Icon(AppIcons.home, size: AppSpacing.icon24, color: color);

Widget _adhkarTabIcon(Color color) =>
    AppSvgIcon(AppAssets.tasbih, size: AppSpacing.icon24, color: color);

Widget _settingsTabIcon(Color color) =>
    Icon(AppIcons.settings, size: AppSpacing.icon24, color: color);

const List<BottomNavTabConfig> mainBottomNavTabs = [
  BottomNavTabConfig(label: BottomNavTabLabel.home, iconBuilder: _homeTabIcon),
  BottomNavTabConfig(
    label: BottomNavTabLabel.adhkar,
    iconBuilder: _adhkarTabIcon,
  ),
  BottomNavTabConfig(
    label: BottomNavTabLabel.settings,
    iconBuilder: _settingsTabIcon,
  ),
];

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
        tabs: mainBottomNavTabs,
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

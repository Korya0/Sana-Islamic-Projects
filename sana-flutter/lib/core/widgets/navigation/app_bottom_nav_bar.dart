import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/core/widgets/navigation/bottom_nav_tab_config.dart';

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.tabs,
    required this.currentIndex,
    required this.onTabSelected,
  });

  final List<BottomNavTabConfig> tabs;
  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.secondaryScaffoldBackgroundColor,
      ),
      child: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.s8),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: context.colors.dividerColor)),
          ),
          child: Row(
            children: [
              for (var index = 0; index < tabs.length; index++)
                Expanded(
                  child: _NavItem(
                    tab: tabs[index],
                    isActive: index == currentIndex,
                    onTap: () => onTabSelected(index),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.tab,
    required this.isActive,
    required this.onTap,
  });

  final BottomNavTabConfig tab;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isActive
        ? context.colors.iconBrand
        : context.colors.iconSecondary;
    final label = switch (tab.label) {
      BottomNavTabLabel.home => context.l10n.homeTab,
      BottomNavTabLabel.adhkar => context.l10n.adhkarSectionTitle,
      BottomNavTabLabel.settings => context.l10n.settingsTitle,
    };

    return Semantics(
      selected: isActive,
      child: AppPressable(
        onPressed: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            tab.iconBuilder(color),
            const AppGap(AppSpacing.s4),
            Text(
              label,
              maxLines: AppConstants.max1,
              overflow: TextOverflow.ellipsis,
              style: isActive
                  ? AppTextStyles.font12W700Brand(context)
                  : AppTextStyles.font12W500Secondary(context),
            ),
          ],
        ),
      ),
    );
  }
}

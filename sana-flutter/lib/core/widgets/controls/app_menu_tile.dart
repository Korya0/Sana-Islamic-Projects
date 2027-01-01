import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';

/// One action row (icon + label) for menus and action sheets.
///
/// A null [onPressed] renders the disabled state. [isDanger] renders
/// destructive-action colors.
class AppMenuTile extends StatelessWidget {
  const AppMenuTile({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isDanger = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final iconColor = !enabled
        ? context.colors.iconDisabled
        : isDanger
        ? context.colors.errorText
        : context.colors.iconBrand;
    final textColor = !enabled
        ? context.colors.textDisabled
        : isDanger
        ? context.colors.errorText
        : null;
    return AppPressable(
      onPressed: onPressed,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.s8,
          vertical: AppSpacing.s12,
        ),
        child: Row(
          children: [
            Icon(icon, size: AppSpacing.icon20, color: iconColor),
            const AppGap.horizontal(AppSpacing.s12),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.withOverrides(
                  AppTextStyles.font14W700Primary(context),
                  color: textColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vertical list of menu/action rows with dividers between items.
class AppMenuList extends StatelessWidget {
  const AppMenuList({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const AppDivider(),
          children[i],
        ],
      ],
    );
  }
}

/// Generic tappable list row for sheets/lists.
///
/// Shows a required [title], with optional [leading] and [trailing] widgets.
class AppListTile extends StatelessWidget {
  const AppListTile({
    required this.title,
    this.onPressed,
    this.leading,
    this.trailing,
    this.titleStyle,
    this.padding = const EdgeInsetsDirectional.fromSTEB(
      AppSpacing.s16,
      AppSpacing.s8,
      AppSpacing.s8,
      AppSpacing.s8,
    ),
    super.key,
  });

  final String title;
  final VoidCallback? onPressed;
  final Widget? leading;
  final Widget? trailing;
  final TextStyle? titleStyle;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onPressed: onPressed,
      child: Padding(
        padding: padding,
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const AppGap.horizontal(AppSpacing.s12),
            ],
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.start,
                style:
                    titleStyle ?? AppTextStyles.font14W500Primary(context),
              ),
            ),
            if (trailing != null) ...[
              const AppGap.horizontal(AppSpacing.s8),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

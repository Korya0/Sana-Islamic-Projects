import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quran_library/quran_library.dart'
    show QuranLibraryIcon, QuranLibraryIconType;

import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_action_toolbar.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_section_header.dart';
import 'package:sana/core/widgets/controls/app_icon_label_button.dart';
import 'package:sana/features/quran/presentation/quran_library_shortcut.dart';

/// Home quick-action strip for the Quran reader: start reading, index, and
/// bookmarks.
class QuranReadingSection extends StatelessWidget {
  const QuranReadingSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final iconColor = context.colors.iconPrimary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: l10n.quranReadingTitle),
        const AppGap(AppSpacing.s8),
        AppActionToolbar(
          direction: Axis.horizontal,
          shouldSpreadHorizontally: true,
          items: [
            _QuickActionItem(
              width: AppSpacing.w72,
              icon: AppIcons.play,
              label: l10n.quranStartReading,
              iconColor: iconColor,
              onPressed: () => context.push(AppRoutes.quran),
            ),
            _QuickActionItem(
              width: AppSpacing.w52,
              iconWidget: QuranLibraryIcon(
                type: QuranLibraryIconType.menu,
                size: AppSpacing.icon20,
                color: iconColor,
              ),
              label: l10n.quranIndex,
              iconColor: iconColor,
              onPressed: () => _openReader(context, QuranLibraryShortcut.tab),
            ),
            _QuickActionItem(
              width: AppSpacing.w52,
              icon: AppIcons.bookmark,
              label: l10n.quranBookmarks,
              iconColor: iconColor,
              onPressed: () =>
                  _openReader(context, QuranLibraryShortcut.quranBookmarks),
            ),
          ],
        ),
      ],
    );
  }

  void _openReader(BuildContext context, QuranLibraryShortcut shortcut) {
    context.push(AppRoutes.quran, extra: shortcut);
  }
}

class _QuickActionItem extends StatelessWidget {
  const _QuickActionItem({
    required this.width,
    required this.label,
    required this.iconColor,
    required this.onPressed,
    this.icon,
    this.iconWidget,
  }) : assert((icon == null) != (iconWidget == null));

  final double width;
  final IconData? icon;
  final Widget? iconWidget;
  final String label;
  final Color iconColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final resolvedWidth = math.max(width, AppSpacing.tap48);
    return ConstrainedBox(
      constraints: BoxConstraints.tightFor(width: resolvedWidth),
      child: AppIconLabelButton(
        icon: icon,
        iconWidget: iconWidget != null
            ? SizedBox.square(
                dimension: AppSpacing.icon20,
                child: Center(child: iconWidget),
              )
            : null,
        label: label,
        iconColor: iconColor,
        iconSize: AppSpacing.icon20,
        minWidth: resolvedWidth,
        isFilled: false,
        onPressed: onPressed,
      ),
    );
  }
}

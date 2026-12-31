import 'package:flutter/material.dart';
import 'package:quran_library/quran_library.dart'
    show QuranLibraryIcon, QuranLibraryIconType;

import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_action_toolbar.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_section_header.dart';
import 'package:sana/features/quran/presentation/quran_library_shortcut.dart';
import 'package:sana/features/quran/presentation/widgets/reader/quran_top_bar_action.dart';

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
            QuranTopBarAction(
              width: AppSpacing.w72,
              icon: AppIcons.play,
              iconSize: AppSpacing.icon20,
              label: l10n.quranStartReading,
              iconColor: iconColor,
              onPressed: () => context.push(AppRoutes.quran),
            ),
            QuranTopBarAction(
              width: AppSpacing.w52,
              iconWidget: SizedBox.square(
                dimension: AppSpacing.icon20,
                child: Center(
                  child: QuranLibraryIcon(
                    type: QuranLibraryIconType.menu,
                    size: AppSpacing.icon20,
                    color: iconColor,
                  ),
                ),
              ),
              label: l10n.quranIndex,
              iconColor: iconColor,
              iconSize: AppSpacing.icon20,
              onPressed: () => _openReader(context, QuranLibraryShortcut.tab),
            ),
            QuranTopBarAction(
              width: AppSpacing.w52,
              icon: AppIcons.bookmark,
              iconSize: AppSpacing.icon20,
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

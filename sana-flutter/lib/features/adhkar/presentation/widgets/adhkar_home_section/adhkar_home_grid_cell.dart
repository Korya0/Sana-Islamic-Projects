import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_marquee_text.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/presentation/utils/adhkar_category_icon.dart';

/// One home-grid cell: a category card, or the trailing add-category cell
/// when [category] is null. The loading look is produced by [AppSkeleton]
/// around this real tree (ui.md), so the cell has no skeleton mode; the
/// label takes the space the grid extent leaves.
class AdhkarHomeGridCell extends StatelessWidget {
  const AdhkarHomeGridCell({
    required this.onTap,
    this.onLongPress,
    this.category,
    this.isFavorite = false,
    this.hasEndDivider = false,
    super.key,
  });

  final AzkarCategory? category;
  final VoidCallback onTap;

  /// Opens the category actions (spec Part 1 line 26); null on the add cell.
  final VoidCallback? onLongPress;

  /// Pinned to the favorites section: draws the small bookmark marker.
  final bool isFavorite;

  /// Draws the column separator inset from the row separators, so the
  /// dividers never meet at a cross.
  final bool hasEndDivider;

  @override
  Widget build(BuildContext context) {
    final category = this.category;
    return Stack(
      children: [
        Positioned.fill(
          child: AppPressable(
            onPressed: onTap,
            onLongPress: onLongPress,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s4,
                vertical: AppSpacing.s16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: AppSpacing.icon24,
                    child: Center(
                      child: category == null
                          ? Icon(
                              AppIcons.add,
                              size: AppSpacing.icon24,
                              color: context.colors.iconPrimary,
                            )
                          : adhkarCategoryIconWidget(
                              category.key,
                              size: AppSpacing.icon24,
                              color: context.colors.iconPrimary,
                            ),
                    ),
                  ),
                  const AppGap(AppSpacing.s4),
                  Expanded(
                    child: Center(
                      child: AppMarqueeText(
                        text:
                            category?.cardTitle ??
                            context.l10n.adhkarAddCategory,
                        style: AppTextStyles.font12W700PrimaryLabel(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (isFavorite && category != null)
          PositionedDirectional(
            top: AppSpacing.s4,
            end: AppSpacing.s4,
            child: Semantics(
              label: context.l10n.adhkarFavoritePinned,
              child: Icon(
                AppIcons.bookmark,
                size: AppSpacing.icon16,
                color: context.colors.iconBrand,
              ),
            ),
          ),
        if (hasEndDivider)
          PositionedDirectional(
            top: AppSpacing.s8,
            bottom: AppSpacing.s8,
            end: 0,
            child: const IgnorePointer(child: AppDivider.vertical()),
          ),
      ],
    );
  }
}

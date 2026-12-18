import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/presentation/widgets/adhkar_home_section/adhkar_home_grid_cell.dart';

/// Category grid with the trailing add cell, bounded to about two and a
/// half visible rows so it scrolls internally (a peek of the next row
/// signals scrollability). The loading state renders this same grid with
/// fake data inside [AppSkeleton] (ui.md) — no separate skeleton tree.
class AdhkarHomeGrid extends StatelessWidget {
  const AdhkarHomeGrid({
    required this.categories,
    required this.onCategoryTap,
    required this.onAddCategoryTap,
    this.onCategoryLongPress,
    this.favoriteKeys = const {},
    this.isSkeleton = false,
    super.key,
  });

  final List<AzkarCategory> categories;
  final ValueChanged<AzkarCategory> onCategoryTap;
  final VoidCallback onAddCategoryTap;

  /// Opens the category actions; null while loading.
  final ValueChanged<AzkarCategory>? onCategoryLongPress;

  /// Keys pinned to the favorites section, drawn with the bookmark marker.
  final Set<String> favoriteKeys;

  final bool isSkeleton;

  @override
  Widget build(BuildContext context) {
    final shownCategories = isSkeleton
        ? List<AzkarCategory>.filled(
            AppConstants.adhkarSkeletonCells,
            // No label text: bones only, so nothing reads as real content.
            const AzkarCategory(key: '', title: '', cardTitle: ''),
          )
        : categories;
    // A grid needs a concrete extent: vertical cell padding + icon + gap +
    // one label line, the line scaled so the cell holds up at any text scale.
    final cellHeight =
        AppSpacing.s16 * 2 +
        AppSpacing.icon24 +
        AppSpacing.s4 +
        MediaQuery.textScalerOf(context).scale(AppSpacing.f12) *
            AppConstants.lh13;
    final longPress = onCategoryLongPress;
    final cells = <Widget>[
      for (var index = 0; index < shownCategories.length; index++)
        AdhkarHomeGridCell(
          category: shownCategories[index],
          isFavorite:
              !isSkeleton && favoriteKeys.contains(shownCategories[index].key),
          hasEndDivider:
              index % AppConstants.adhkarGridColumns !=
              AppConstants.adhkarGridColumns - 1,
          onTap: () => onCategoryTap(shownCategories[index]),
          onLongPress: longPress == null
              ? null
              : () => longPress(shownCategories[index]),
        ),
      AdhkarHomeGridCell(
        hasEndDivider:
            shownCategories.length % AppConstants.adhkarGridColumns !=
            AppConstants.adhkarGridColumns - 1,
        onTap: onAddCategoryTap,
      ),
    ];
    final slotCount =
        ((cells.length + AppConstants.adhkarGridColumns - 1) ~/
            AppConstants.adhkarGridColumns) *
        AppConstants.adhkarGridColumns;

    final grid = ColoredBox(
      // The 1px grid gaps show this color as the row/cell separators.
      color: context.colors.dividerColor,
      child: GridView.builder(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: isSkeleton ? const NeverScrollableScrollPhysics() : null,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: AppConstants.adhkarGridColumns,
          mainAxisExtent: cellHeight,
          mainAxisSpacing: AppSpacing.bw1,
          // Column separators are drawn inside the cells (inset), so the
          // vertical lines never meet the horizontal row separators.
          crossAxisSpacing: 0,
        ),
        itemCount: slotCount,
        itemBuilder: (context, index) => ColoredBox(
          color: context.colors.secondaryScaffoldBackgroundColor,
          child: index < cells.length ? cells[index] : const SizedBox.expand(),
        ),
      ),
    );

    final boundedGrid = ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: cellHeight * AppConstants.rows25 + AppSpacing.bw1,
      ),
      child: grid,
    );

    return isSkeleton ? AppSkeleton(child: boundedGrid) : boundedGrid;
  }
}

import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/presentation/widgets/adhkar_home_section/adhkar_home_grid_cell.dart';

const int _columnCount = 4;
const int _skeletonCount = 6;
// Fake data for the loading bones: short enough that the marquee never
// runs inside a skeleton at any text scale.
const AzkarCategory _skeletonCategory = AzkarCategory(
  key: '',
  title: '',
  cardTitle: 'أذكار',
);
final List<AzkarCategory> _skeletonCategories = List<AzkarCategory>.filled(
  _skeletonCount,
  _skeletonCategory,
);

/// Category grid with the trailing add cell, bounded to about two and a
/// half visible rows so it scrolls internally (a peek of the next row
/// signals scrollability). The loading state renders this same grid with
/// fake data inside [AppSkeleton] (ui.md) — no separate skeleton tree.
class AdhkarHomeGrid extends StatelessWidget {
  const AdhkarHomeGrid({
    required this.categories,
    required this.onCategoryTap,
    required this.onAddCategoryTap,
    this.isSkeleton = false,
    super.key,
  });

  final List<AzkarCategory> categories;
  final ValueChanged<AzkarCategory> onCategoryTap;
  final VoidCallback onAddCategoryTap;
  final bool isSkeleton;

  @override
  Widget build(BuildContext context) {
    final shownCategories = isSkeleton ? _skeletonCategories : categories;
    // A grid needs a concrete extent: padding + icon + gap + one label
    // line, the line scaled so the cell holds up at any text scale.
    final cellHeight =
        AppSpacing.s6 * 2 +
        AppSpacing.icon24 +
        AppSpacing.s4 +
        MediaQuery.textScalerOf(context).scale(AppSpacing.f12) *
            AppConstants.lh13;
    final cells = <Widget>[
      for (final category in shownCategories)
        AdhkarHomeGridCell(
          category: category,
          onTap: () => onCategoryTap(category),
        ),
      AdhkarHomeGridCell(onTap: onAddCategoryTap),
    ];
    final slotCount =
        ((cells.length + _columnCount - 1) ~/ _columnCount) * _columnCount;

    final grid = ColoredBox(
      // The 1px grid gaps show this color as the row/cell separators.
      color: context.colors.dividerColor,
      child: GridView.builder(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: isSkeleton ? const NeverScrollableScrollPhysics() : null,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: _columnCount,
          mainAxisExtent: cellHeight,
          mainAxisSpacing: AppSpacing.bw1,
          crossAxisSpacing: AppSpacing.bw1,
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

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_card.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/name_of_allah_grid_card.dart';

/// A 2-column grid of the Names of Allah inside a single [AppCard] that
/// fills the padded screen area, scrolling internally and clipping at
/// the card border (mirrors the Adhkar home section).
class NamesOfAllahGrid extends StatelessWidget {
  const NamesOfAllahGrid({
    required this.names,
    required this.onNameTap,
    this.isSkeleton = false,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  final List<NameOfAllahModel> names;
  final ValueChanged<NameOfAllahModel> onNameTap;
  final bool isSkeleton;

  /// Screen padding applied around the card — never between the card
  /// border and the grid, which reaches the border and clips there.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = isSkeleton
        ? List<NameOfAllahModel>.generate(
            AppConstants.namesSkeletonCells,
            (index) => NameOfAllahModel(
              id: index + 1,
              name: l10n.namesOfAllahTitle,
              nameArabic: l10n.namesOfAllahTitle,
              meaning: l10n.namesOfAllahExplanationLabel,
              explanation: '',
              quranEvidence: const [],
              hadithEvidence: const [],
              scholarlyStatements: const [],
              relatedNames: const [],
            ),
          )
        : names;

    final scaler = MediaQuery.textScalerOf(context);
    final cellHeight =
        AppSpacing.s12 * 2 +
        scaler.scale(AppSpacing.f16) * AppConstants.lh13 +
        AppSpacing.s4 +
        scaler.scale(AppSpacing.f12) * AppConstants.lh15 * 2;

    final card = AppCard(
      // The grid draws its own separators and owns the card height: no
      // top/bottom card padding, so scrolling clips exactly at the card
      // border like the Adhkar home grid (the horizontal inset keeps the
      // side separators off the frame). The screen padding passed in
      // wraps the card, never the space between the border and the grid.
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.s6,
        AppConstants.zero,
        AppSpacing.s6,
        AppConstants.zero,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final crossAxisCount =
              (constraints.maxWidth / AppConstants.namesGridMaxCrossAxisExtent)
                  .ceil()
                  .clamp(AppConstants.max1, AppConstants.namesGridMaxColumns);

          return GridView.builder(
            padding: EdgeInsets.zero,
            physics: isSkeleton ? const NeverScrollableScrollPhysics() : null,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              mainAxisExtent: cellHeight,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final isLastRow =
                  index >=
                  ((items.length - 1) ~/ crossAxisCount) * crossAxisCount;
              return NameOfAllahGridCard(
                item: item,
                hasEndDivider: index % crossAxisCount != crossAxisCount - 1,
                hasBottomDivider: !isLastRow,
                showNumber: !isSkeleton,
                onTap: isSkeleton ? () {} : () => onNameTap(item),
              );
            },
          );
        },
      ),
    );

    return Padding(
      padding: padding,
      child: isSkeleton ? AppSkeleton(child: card) : card,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/name_of_allah_grid_card.dart';

/// A 2-column grid of the Names of Allah that scrolls directly on the screen.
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

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount =
            (constraints.maxWidth / AppConstants.namesGridMaxCrossAxisExtent)
                .ceil()
                .clamp(AppConstants.max1, AppConstants.namesGridMaxColumns);

        final grid = GridView.builder(
          padding: padding,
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
              onTap: isSkeleton ? () {} : () => onNameTap(item),
            );
          },
        );

        return isSkeleton ? AppSkeleton(child: grid) : grid;
      },
    );
  }
}

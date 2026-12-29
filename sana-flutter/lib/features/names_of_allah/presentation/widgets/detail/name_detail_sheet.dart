import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';
import 'package:sana/features/names_of_allah/presentation/utils/name_detail_related_resolver.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/detail/name_detail_hero_card.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/detail/name_detail_related_names.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/detail/name_detail_sections.dart';

/// All data of one Name of Allah in a scrollable bottom sheet: the name
/// and its short meaning, then every non-empty evidence section. Related
/// names are resolved for display only �?" the sheet never navigates.
class NameDetailSheet extends StatelessWidget {
  const NameDetailSheet({
    required this.item,
    required this.allNames,
    super.key,
  });

  final NameOfAllahModel item;
  final List<NameOfAllahModel> allNames;

  /// Opens the details of [item] as a bottom sheet over the grid.
  static Future<void> show(
    BuildContext context, {
    required NameOfAllahModel item,
    required List<NameOfAllahModel> allNames,
  }) {
    final l10n = context.l10n;
    return AppBottomSheet.show<void>(
      context,
      title: l10n.namesOfAllahDetailTitle,
      body: NameDetailSheet(item: item, allNames: allNames),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final relatedTargets = NameDetailRelatedResolver.resolve(
      allNames,
      item.relatedNames,
    );
    final sections = <Widget>[
      if (item.explanation.isNotEmpty)
        NameDetailTextSection(
          title: l10n.namesOfAllahExplanationLabel,
          body: item.explanation,
        ),
      if (item.quranEvidence.isNotEmpty)
        NameDetailEvidenceSection(
          title: l10n.namesOfAllahQuranEvidenceLabel,
          evidences: item.quranEvidence,
          isQuran: true,
        ),
      if (item.hadithEvidence.isNotEmpty)
        NameDetailEvidenceSection(
          title: l10n.namesOfAllahHadithEvidenceLabel,
          evidences: item.hadithEvidence,
          isQuran: false,
        ),
      if (item.scholarlyStatements.isNotEmpty)
        NameDetailScholarlySection(
          title: l10n.namesOfAllahScholarlyStatementsLabel,
          statements: item.scholarlyStatements,
        ),
      if (relatedTargets.isNotEmpty)
        NameDetailRelatedNames(
          title: l10n.namesOfAllahRelatedNamesLabel,
          targets: relatedTargets,
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        NameDetailHeroCard(item: item),
        for (final section in sections) ...[
          const AppGap(AppSpacing.s12),
          section,
        ],
      ],
    );
  }
}

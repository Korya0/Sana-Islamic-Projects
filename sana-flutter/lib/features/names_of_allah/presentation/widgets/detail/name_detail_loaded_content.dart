import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/detail/name_detail_hero_card.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/detail/name_detail_related_names.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/detail/name_detail_sections.dart';

/// The hero card and optional detail sections for one selected name.
class NameDetailLoadedContent extends StatelessWidget {
  const NameDetailLoadedContent({
    required this.item,
    required this.relatedTargets,
    required this.onSelectId,
    required this.onPrevious,
    required this.onNext,
    this.previousLabel,
    this.nextLabel,
    super.key,
  });

  final NameOfAllahModel item;
  final List<NameOfAllahModel> relatedTargets;
  final ValueChanged<int> onSelectId;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final String? previousLabel;
  final String? nextLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
          onTap: (target) => onSelectId(target.id),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NameDetailHeroCard(
          item: item,
          onPrevious: onPrevious,
          onNext: onNext,
          previousLabel: previousLabel,
          nextLabel: nextLabel,
        ),
        for (final section in sections) ...[
          const AppGap(AppSpacing.s12),
          section,
        ],
      ],
    );
  }
}

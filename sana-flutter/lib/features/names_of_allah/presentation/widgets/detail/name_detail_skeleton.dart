import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/detail/name_detail_hero_card.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/detail/name_detail_sections.dart';

/// Loading state of the detail screen (ui.md): the real sections with fake
/// data inside [AppSkeleton], so layout and dimensions match by construction.
class NameDetailSkeleton extends StatelessWidget {
  const NameDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Real l10n labels as fake data: bones keep realistic lengths.
    final placeholder = NameOfAllahModel(
      id: 1,
      name: l10n.namesOfAllahTitle,
      nameArabic: l10n.namesOfAllahTitle,
      meaning: l10n.namesOfAllahMeaningLabel,
      explanation: l10n.namesOfAllahExplanationLabel,
      quranEvidence: [
        NameEvidenceModel(
          text: l10n.namesOfAllahQuranEvidenceLabel,
          source: l10n.namesOfAllahTitle,
        ),
      ],
      hadithEvidence: const [],
      scholarlyStatements: const [],
      relatedNames: const [],
    );
    return AppSkeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NameDetailHeroCard(item: placeholder),
          const AppGap(AppSpacing.s12),
          NameDetailTextSection(
            title: l10n.namesOfAllahExplanationLabel,
            body: placeholder.explanation,
          ),
          const AppGap(AppSpacing.s12),
          NameDetailEvidenceSection(
            title: l10n.namesOfAllahQuranEvidenceLabel,
            evidences: placeholder.quranEvidence,
            isQuran: true,
          ),
        ],
      ),
    );
  }
}

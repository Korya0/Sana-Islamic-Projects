import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/clipboard_copy.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/controls/app_icon_button.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/core/widgets/share/image_share_sheet.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';
import 'package:sana/features/names_of_allah/presentation/utils/name_detail_related_resolver.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/detail/name_detail_hero_card.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/detail/name_detail_related_names.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/detail/name_detail_sections.dart';
import 'package:sana/features/names_of_allah/data/constants/names_of_allah_share_keys.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/share/name_of_allah_share_card.dart';

/// All data of one Name of Allah in a scrollable bottom sheet: the name
/// and its short meaning, then every non-empty evidence section. Related
/// names are resolved for display only — the sheet never navigates.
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
      trailingActions: [
        AppIconButton(
          icon: AppIcons.copy,
          tooltip: l10n.copy,
          onPressed: () => _copyName(context, item),
        ),
        AppIconButton(
          icon: AppIcons.share,
          tooltip: l10n.quranShareAction,
          onPressed: () => _shareNameAsImage(context, item),
        ),
      ],
      body: NameDetailSheet(item: item, allNames: allNames),
    );
  }

  static Future<void> _copyName(
    BuildContext context,
    NameOfAllahModel item,
  ) async {
    final copied = await copyTextToClipboard(_buildCopyText(item));
    if (!context.mounted) return;
    AppToast.show(
      context,
      copied ? context.l10n.adhkarCopied : context.l10n.adhkarCopyError,
      type: copied ? AppToastType.success : AppToastType.error,
    );
  }

  static String _buildCopyText(NameOfAllahModel item) {
    final buffer = StringBuffer()
      ..writeln(item.nameArabic)
      ..writeln(item.meaning);
    if (item.explanation.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln(item.explanation);
    }
    if (item.quranEvidence.isNotEmpty) {
      buffer.writeln();
      for (final evidence in item.quranEvidence) {
        buffer.writeln(evidence.text);
        if (evidence.source.isNotEmpty) {
          buffer.writeln(evidence.source);
        }
      }
    }
    return buffer.toString().trim();
  }

  static Future<void> _shareNameAsImage(
    BuildContext context,
    NameOfAllahModel item,
  ) {
    final layout = NameOfAllahShareCard.measure(item);
    final isDark = context.brightness == Brightness.dark;
    return ImageShareSheet.show(
      context,
      fileName: '${NamesOfAllahShareKeys.filePrefix}_${item.id}',
      initialIsDark: isDark,
      layout: layout,
      cardBuilder: ({required fontSize, required isDark}) =>
          NameOfAllahShareCard(item: item, fontSize: fontSize, isDark: isDark),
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

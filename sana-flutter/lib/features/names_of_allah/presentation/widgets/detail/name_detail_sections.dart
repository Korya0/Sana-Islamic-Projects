import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/helpers/arabic_text.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/quran_surah_banner.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/detail/name_detail_section_card.dart';

class NameDetailTextSection extends StatelessWidget {
  const NameDetailTextSection({
    required this.title,
    required this.body,
    super.key,
  });

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return NameDetailSectionCard(
      title: title,
      child: Text(body, style: AppTextStyles.font14W500Primary(context)),
    );
  }
}

class NameDetailEvidenceSection extends StatelessWidget {
  const NameDetailEvidenceSection({
    required this.title,
    required this.evidences,
    required this.isQuran,
    super.key,
  });

  final String title;
  final List<NameEvidenceModel> evidences;
  final bool isQuran;

  @override
  Widget build(BuildContext context) {
    return NameDetailSectionCard(
      title: title,
      child: _DividedEntries(
        children: [
          for (final evidence in evidences)
            if (isQuran && evidence.hasStructuredQuranReference)
              _QuranEvidenceEntry(evidence: evidence)
            else
              _FallbackEvidenceEntry(evidence: evidence, isQuran: isQuran),
        ],
      ),
    );
  }
}

class _QuranEvidenceEntry extends StatelessWidget {
  const _QuranEvidenceEntry({required this.evidence});

  final NameEvidenceModel evidence;

  String _ayahMarker() {
    final start = evidence.ayahStart;
    final end = evidence.ayahEnd;
    if (start == null) return '';
    final startDigits = ArabicText.toArabicIndicDigits(start);
    if (end == null || end == start) {
      return ' $startDigits';
    }
    return ' $startDigits-${ArabicText.toArabicIndicDigits(end)}';
  }

  @override
  Widget build(BuildContext context) {
    final surahNumber = evidence.surahNumber!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        QuranSurahBanner(
          surahNumber: surahNumber,
          bannerColor: context.colors.iconBrand,
          nameColor: context.colors.textPrimary,
        ),
        const AppGap(AppSpacing.s8),
        Text(
          '${evidence.text}${_ayahMarker()}',
          textAlign: TextAlign.center,
          // Quranic verses are always Arabic right-to-left regardless of locale.
          textDirection: TextDirection.rtl,
          // Uses the Uthmanic Hafs font so Arabic-Indic digits render inside
          // the ornate ayah-end marker (matching Adhkar Quranic cards).
          style: AppTextStyles.fontQuranReadingW400Primary(
            context,
            AppSpacing.f24,
          ),
        ),
      ],
    );
  }
}

class _FallbackEvidenceEntry extends StatelessWidget {
  const _FallbackEvidenceEntry({required this.evidence, required this.isQuran});

  final NameEvidenceModel evidence;
  final bool isQuran;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          evidence.text,
          style: isQuran
              ? AppTextStyles.fontQuran24W400Primary(context)
              : AppTextStyles.font14W500Primary(context),
        ),
        if (evidence.source.isNotEmpty) ...[
          const AppGap(AppSpacing.s4),
          Text(
            evidence.source,
            style: AppTextStyles.font12W500Secondary(context),
          ),
        ],
      ],
    );
  }
}

class NameDetailScholarlySection extends StatelessWidget {
  const NameDetailScholarlySection({
    required this.title,
    required this.statements,
    super.key,
  });

  final String title;
  final List<String> statements;

  @override
  Widget build(BuildContext context) {
    return NameDetailSectionCard(
      title: title,
      child: _DividedEntries(
        children: [
          for (final statement in statements)
            Text(statement, style: AppTextStyles.font14W500Primary(context)),
        ],
      ),
    );
  }
}

/// Stacks [children], separating consecutive entries with the shared
/// gap/divider/gap rhythm.
class _DividedEntries extends StatelessWidget {
  const _DividedEntries({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) ...[
            const AppGap(AppSpacing.s12),
            const AppDivider(),
            const AppGap(AppSpacing.s12),
          ],
          children[i],
        ],
      ],
    );
  }
}

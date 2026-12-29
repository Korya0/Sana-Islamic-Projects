import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/services/share/image_share_layout_result.dart';
import 'package:sana/core/services/share/image_share_measurer.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/text/arabic_text.dart';
import 'package:sana/core/widgets/quran/quran_surah_banner.dart';
import 'package:sana/features/names_of_allah/data/constants/names_of_allah_share_keys.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';

/// Regal, centered share-image card for a Name of Allah.
///
/// Shows the Name, its short meaning, and Quranic evidence in the unified
/// Mushaf pattern (surah banner + hafs ayah + ayah-end marker).
class NameOfAllahShareCard extends StatelessWidget {
  const NameOfAllahShareCard({
    required this.item,
    required this.fontSize,
    required this.isDark,
    super.key,
  });

  final NameOfAllahModel item;
  final double fontSize;
  final bool isDark;

  static ImageShareLayoutResult measure(NameOfAllahModel item) {
    const measurer = ImageShareMeasurer();
    final quranEvidence = item.quranEvidence;
    final contentWidth = measurer.contentWidth;

    final namePainter = TextPainter(
      text: TextSpan(
        text: item.nameArabic,
        style: TextStyle(
          fontSize: NamesOfAllahShareKeys.nameFontSize,
          height: NamesOfAllahShareKeys.nameLineHeight,
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    )..layout(maxWidth: contentWidth);
    final nameHeight = namePainter.height;
    namePainter.dispose();

    final meaningPainter = TextPainter(
      text: TextSpan(
        text: item.meaning,
        style: TextStyle(
          fontSize: NamesOfAllahShareKeys.meaningFontSize,
          height: NamesOfAllahShareKeys.meaningLineHeight,
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    )..layout(maxWidth: contentWidth);
    final meaningHeight = meaningPainter.height;
    meaningPainter.dispose();

    var chrome =
        nameHeight +
        NamesOfAllahShareKeys.afterNameGap +
        meaningHeight +
        NamesOfAllahShareKeys.textBottomClearance;

    if (quranEvidence.isNotEmpty) {
      chrome += NamesOfAllahShareKeys.afterMeaningGap;
      for (var i = 0; i < quranEvidence.length; i++) {
        if (i > 0) {
          chrome += NamesOfAllahShareKeys.evidenceGap;
        }
        final evidence = quranEvidence[i];
        if (evidence.hasStructuredQuranReference) {
          chrome +=
              NamesOfAllahShareKeys.bannerHeight +
              NamesOfAllahShareKeys.bannerToTextGap;
        }
      }
    }

    return measurer.measure(
      chromeHeight: chrome,
      measureTextHeight: (fontSize) {
        var total = 0.0;
        for (final evidence in quranEvidence) {
          final marker = _markerFor(evidence);
          final text = evidence.hasStructuredQuranReference
              ? '${evidence.text}$marker'
              : evidence.text;
          final style = evidence.hasStructuredQuranReference
              ? AppTextStyles.quranShareText(
                  fontSize: fontSize,
                  height: AppConstants.lh18,
                )
              : AppTextStyles.quranShareText(
                  fontSize: fontSize,
                  height: AppConstants.lh18,
                );
          final painter = TextPainter(
            text: TextSpan(text: text, style: style),
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
          )..layout(maxWidth: contentWidth);
          total += painter.height;
          painter.dispose();
        }
        return total;
      },
    );
  }

  static String _markerFor(NameEvidenceModel evidence) {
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
    final colors = context.colors;
    final background = colors.scaffoldBackgroundColor;
    final textColor = colors.textPrimary;
    final secondaryColor = colors.textSecondary;
    final bannerColor = colors.iconBrand;
    final quranEvidence = item.quranEvidence;

    return Container(
      width: NamesOfAllahShareKeys.cardWidth,
      constraints: const BoxConstraints(
        maxHeight: NamesOfAllahShareKeys.maxCardHeight,
      ),
      color: background,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: NamesOfAllahShareKeys.horizontalPadding,
        vertical: NamesOfAllahShareKeys.verticalPadding,
      ),
      child: ClipRect(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                item.nameArabic,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: AppTextStyles.withOverrides(
                  AppTextStyles.font48W800Primary(context),
                  color: textColor,
                  fontSize: NamesOfAllahShareKeys.nameFontSize,
                ).copyWith(height: NamesOfAllahShareKeys.nameLineHeight),
              ),
              const SizedBox(height: NamesOfAllahShareKeys.afterNameGap),
              Text(
                item.meaning,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: AppTextStyles.withOverrides(
                  AppTextStyles.font20W700Primary(context),
                  color: secondaryColor,
                  fontSize: NamesOfAllahShareKeys.meaningFontSize,
                ).copyWith(height: NamesOfAllahShareKeys.meaningLineHeight),
              ),
              if (quranEvidence.isNotEmpty) ...[
                const SizedBox(height: NamesOfAllahShareKeys.afterMeaningGap),
                for (var i = 0; i < quranEvidence.length; i++) ...[
                  if (i > 0)
                    const SizedBox(height: NamesOfAllahShareKeys.evidenceGap),
                  _ShareQuranEvidence(
                    evidence: quranEvidence[i],
                    fontSize: fontSize,
                    textColor: textColor,
                    bannerColor: bannerColor,
                  ),
                ],
              ],
              const SizedBox(height: NamesOfAllahShareKeys.textBottomClearance),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShareQuranEvidence extends StatelessWidget {
  const _ShareQuranEvidence({
    required this.evidence,
    required this.fontSize,
    required this.textColor,
    required this.bannerColor,
  });

  final NameEvidenceModel evidence;
  final double fontSize;
  final Color textColor;
  final Color bannerColor;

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
    final surahNumber = evidence.surahNumber;
    final hasStructured = evidence.hasStructuredQuranReference;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasStructured && surahNumber != null) ...[
          QuranSurahBanner(
            surahNumber: surahNumber,
            bannerColor: bannerColor,
            nameColor: textColor,
            height: NamesOfAllahShareKeys.bannerHeight,
            titleFontSize: NamesOfAllahShareKeys.bannerTitleFontSize,
          ),
          const SizedBox(height: NamesOfAllahShareKeys.bannerToTextGap),
        ],
        Text(
          hasStructured ? '${evidence.text}${_ayahMarker()}' : evidence.text,
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: AppTextStyles.quranShareText(
            fontSize: fontSize,
            height: AppConstants.lh18,
            color: textColor,
          ),
        ),
      ],
    );
  }
}


import 'package:flutter/painting.dart';

import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/features/quran/data/constants/quran_share_keys.dart';
import 'package:sana/features/quran/domain/entities/ayah_share_item.dart';
import 'package:sana/features/quran/domain/entities/ayah_share_layout_result.dart';
import 'package:sana/features/quran/domain/utils/ayah_share_sorter.dart';

/// Measures selected ayahs against a social-media friendly single-image frame
/// (1080px wide, snug height capped at 1920px story height) using [TextPainter]
/// so text auto-scales down gracefully with no wasted empty space or overflow.
final class AyahShareMeasurer {
  const AyahShareMeasurer();

  double get contentWidth =>
      QuranShareKeys.cardWidth - (QuranShareKeys.horizontalPadding * 2);

  double get maxContentHeight =>
      QuranShareKeys.maxCardHeight - (QuranShareKeys.verticalPadding * 2);

  AyahShareLayoutResult measure(List<AyahShareItem> items) {
    final groups = AyahShareSorter.groupBySurah(items);
    if (groups.isEmpty) {
      return AyahShareLayoutResult(
        fitsFrame: false,
        fontSize: QuranShareKeys.minFontSize,
        cardHeight: QuranShareKeys.verticalPadding * 2,
        estimatedHeight: 0,
        availableHeight: maxContentHeight,
      );
    }

    final chromeHeight = _measureChromeHeight(groups);
    final availableForText = (maxContentHeight - chromeHeight).clamp(
      0.0,
      maxContentHeight,
    );

    if (availableForText <= 0) {
      return AyahShareLayoutResult(
        fitsFrame: false,
        fontSize: QuranShareKeys.minFontSize,
        cardHeight: QuranShareKeys.maxCardHeight,
        estimatedHeight: chromeHeight,
        availableHeight: maxContentHeight,
      );
    }

    var lastHeight = 0.0;
    for (
      var size = QuranShareKeys.maxFontSize;
      size >= QuranShareKeys.minFontSize;
      size -= QuranShareKeys.fontStep
    ) {
      final measured = _measureGroupsTextHeight(groups, size);
      lastHeight = measured;
      if (measured <= availableForText) {
        final contentTotal = chromeHeight + measured;
        final snugHeight = (contentTotal + (QuranShareKeys.verticalPadding * 2))
            .clamp(0.0, QuranShareKeys.maxCardHeight);
        return AyahShareLayoutResult(
          fitsFrame: true,
          fontSize: size,
          cardHeight: snugHeight,
          estimatedHeight: contentTotal,
          availableHeight: maxContentHeight,
        );
      }
    }

    return AyahShareLayoutResult(
      fitsFrame: false,
      fontSize: QuranShareKeys.minFontSize,
      cardHeight: QuranShareKeys.maxCardHeight,
      estimatedHeight: chromeHeight + lastHeight,
      availableHeight: maxContentHeight,
    );
  }

  double _measureChromeHeight(List<List<AyahShareItem>> groups) {
    var total = 0.0;
    for (var i = 0; i < groups.length; i++) {
      total += QuranShareKeys.surahHeaderHeight;
      if (groups[i].first.showBasmalah) {
        total +=
            QuranShareKeys.basmalahTopGap +
            QuranShareKeys.basmalahHeight +
            QuranShareKeys.basmalahBottomGap;
      }
      total += QuranShareKeys.textBottomClearance;
      if (i > 0) {
        total += QuranShareKeys.groupGap;
      }
    }
    return total;
  }

  double _measureGroupsTextHeight(
    List<List<AyahShareItem>> groups,
    double fontSize,
  ) {
    var total = 0.0;
    final style = AppTextStyles.quranShareText(
      fontSize: fontSize,
      height: QuranShareKeys.textLineHeight,
    );
    for (final group in groups) {
      final combined = QuranShareKeys.formatAyahRun(
        group.map((a) => (a.text, a.ayahNumber)),
      );
      final painter = TextPainter(
        text: TextSpan(text: combined, style: style),
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
      )..layout(maxWidth: contentWidth);
      total += painter.height;
      painter.dispose();
    }
    return total;
  }
}

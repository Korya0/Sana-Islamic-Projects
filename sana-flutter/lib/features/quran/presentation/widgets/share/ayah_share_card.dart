import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:quran_library/quran_library.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/features/quran/data/constants/quran_share_keys.dart';
import 'package:sana/features/quran/domain/entities/ayah_share_item.dart';
import 'package:sana/features/quran/domain/utils/ayah_share_sorter.dart';

/// Borderless, brand-free Quran share card reusing `packages/quran_library`'s
/// surah banner and basmalah widget tinted with Sana's light/dark brand color.
/// Height fits the content snugly with no wasted empty space above or below.
class AyahShareCard extends StatelessWidget {
  const AyahShareCard({
    super.key,
    required this.items,
    required this.fontSize,
    required this.isDark,
  });

  final List<AyahShareItem> items;
  final double fontSize;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final background = isDark
        ? QuranShareKeys.darkBackground
        : QuranShareKeys.lightBackground;
    final textColor = isDark
        ? QuranShareKeys.darkText
        : QuranShareKeys.lightText;
    final bannerColor = isDark
        ? QuranShareKeys.darkBannerColor
        : QuranShareKeys.lightBannerColor;
    final groups = AyahShareSorter.groupBySurah(items);

    return Container(
      width: QuranShareKeys.cardWidth,
      constraints: const BoxConstraints(
        maxHeight: QuranShareKeys.maxCardHeight,
      ),
      color: background,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: QuranShareKeys.horizontalPadding,
        vertical: QuranShareKeys.verticalPadding,
      ),
      child: ClipRect(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < groups.length; i++) ...[
                if (i > 0) const SizedBox(height: QuranShareKeys.groupGap),
                _SurahShareSection(
                  group: groups[i],
                  fontSize: fontSize,
                  textColor: textColor,
                  bannerColor: bannerColor,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SurahShareSection extends StatelessWidget {
  const _SurahShareSection({
    required this.group,
    required this.fontSize,
    required this.textColor,
    required this.bannerColor,
  });

  final List<AyahShareItem> group;
  final double fontSize;
  final Color textColor;
  final Color bannerColor;

  @override
  Widget build(BuildContext context) {
    final first = group.first;
    final combinedText = QuranShareKeys.formatAyahRun(
      group.map((a) => (a.text, a.ayahNumber)),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: QuranShareKeys.surahHeaderHeight,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SvgPicture.asset(
                QuranShareKeys.surahBanner,
                height:
                    QuranShareKeys.surahHeaderHeight -
                    QuranShareKeys.bannerPaddingOffset,
                colorFilter: ColorFilter.mode(bannerColor, BlendMode.modulate),
              ),
              Text(
                first.surahName,
                textAlign: TextAlign.center,
                maxLines: AppConstants.max1,
                style: AppTextStyles.quranShareSurahTitle(
                  context,
                  fontSize: QuranShareKeys.surahTitleFontSize,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
        if (first.showBasmalah) ...[
          const SizedBox(height: QuranShareKeys.basmalahTopGap),
          SizedBox(
            height: QuranShareKeys.basmalahHeight,
            child: Center(
              child: BasmallahWidget(
                surahNumber: first.surahNumber,
                basmalaStyle: BasmalaStyle(
                  basmalaColor: bannerColor,
                  basmalaFontSize: QuranShareKeys.basmalahFontSize,
                  verticalPadding: QuranShareKeys.basmalahVerticalPadding,
                ),
              ),
            ),
          ),
          const SizedBox(height: QuranShareKeys.basmalahBottomGap),
        ],
        Text(
          combinedText,
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: AppTextStyles.quranShareText(
            fontSize: fontSize,
            height: QuranShareKeys.textLineHeight,
            color: textColor,
          ),
        ),
        const SizedBox(height: QuranShareKeys.textBottomClearance),
      ],
    );
  }
}

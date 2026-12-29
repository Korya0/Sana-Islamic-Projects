import 'package:flutter/material.dart';
import 'package:quran_library/quran_library.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/quran/quran_surah_banner.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_quran_text.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/presentation/widgets/share/adhkar_share_constants.dart';

/// Quranic adhkar share card rendered in Mushaf style (banner + hafs ayah text).
class AdhkarQuranShareCard extends StatelessWidget {
  const AdhkarQuranShareCard({
    super.key,
    required this.item,
    required this.fontSize,
    required this.isDark,
  });

  final AzkarItem item;
  final double fontSize;
  final bool isDark;

  /// Fixed chrome height inside outer card padding (excludes variable text).
  static double chromeHeight(AzkarItem item) {
    var total = AdhkarShareConstants.quranTextBottomClearance;
    if (item.surahNumber != null) {
      total +=
          AdhkarShareConstants.surahHeaderHeight +
          AdhkarShareConstants.ornamentGap;
    }
    if (item.prefix == AzkarItemPrefix.bismillah) {
      total +=
          AdhkarShareConstants.basmalahTopGap +
          AdhkarShareConstants.basmalahHeight +
          AdhkarShareConstants.basmalahBottomGap;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final background = colors.scaffoldBackgroundColor;
    final textColor = colors.textPrimary;
    final bannerColor = colors.iconBrand;
    final surahNumber = item.surahNumber;
    final displayText = AdhkarShareConstants.formatAyahText(
      item.text,
      item.ayahEnd,
    );

    return Container(
      width: AdhkarShareConstants.cardWidth,
      constraints: const BoxConstraints(
        maxHeight: AdhkarShareConstants.maxCardHeight,
      ),
      color: background,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AdhkarShareConstants.horizontalPadding,
        vertical: AdhkarShareConstants.verticalPadding,
      ),
      child: ClipRect(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (surahNumber != null) ...[
                QuranSurahBanner(
                  surahNumber: surahNumber,
                  bannerColor: bannerColor,
                  nameColor: textColor,
                  height: AdhkarShareConstants.surahHeaderHeight,
                  titleFontSize: AdhkarShareConstants.surahTitleFontSize,
                ),
                const SizedBox(height: AdhkarShareConstants.ornamentGap),
              ],
              if (item.prefix == AzkarItemPrefix.bismillah) ...[
                const SizedBox(height: AdhkarShareConstants.basmalahTopGap),
                SizedBox(
                  height: AdhkarShareConstants.basmalahHeight,
                  child: Center(
                    child: BasmallahWidget(
                      surahNumber:
                          surahNumber ??
                          AdhkarQuranText.defaultBasmalaSurahNumber,
                      basmalaStyle: BasmalaStyle(
                        basmalaColor: bannerColor,
                        basmalaFontSize: AdhkarShareConstants.basmalahFontSize,
                        verticalPadding:
                            AdhkarShareConstants.basmalahVerticalPadding,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AdhkarShareConstants.basmalahBottomGap),
              ] else if (item.prefix == AzkarItemPrefix.istiadha) ...[
                Text(
                  AdhkarQuranText.istiadha,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: AppTextStyles.quranShareText(
                    fontSize: fontSize,
                    height: AppConstants.lh18,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: AdhkarShareConstants.ornamentGap),
              ],
              Text(
                displayText,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: AppTextStyles.quranShareText(
                  fontSize: fontSize,
                  height: AppConstants.lh18,
                  color: textColor,
                ),
              ),
              const SizedBox(
                height: AdhkarShareConstants.quranTextBottomClearance,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

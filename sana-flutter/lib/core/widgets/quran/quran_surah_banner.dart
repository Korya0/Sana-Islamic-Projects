import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:sana/core/constants/app_assets.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';

/// Reusable Quran surah banner (SVG frame + ornamental surah-name glyph).
///
/// Renders [surahNumber] with `quran_library`'s `surahName` calligraphy font
/// so the name is always authentic and never breaks Arabic shaping.
class QuranSurahBanner extends StatelessWidget {
  const QuranSurahBanner({
    required this.surahNumber,
    required this.bannerColor,
    required this.nameColor,
    this.height = AppSpacing.s48,
    this.bannerHeight,
    this.titleFontSize = AppSpacing.f32,
    super.key,
  });

  /// Canonical SVG banner asset from `quran_library`.
  static const String bannerAsset = AppAssets.quranSurahSvgBanner;

  final int surahNumber;
  final Color bannerColor;
  final Color nameColor;
  final double height;
  final double? bannerHeight;
  final double titleFontSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SvgPicture.asset(
            bannerAsset,
            height: bannerHeight ?? height,
            colorFilter: ColorFilter.mode(bannerColor, BlendMode.modulate),
          ),
          Text(
            surahNumber.toString(),
            textAlign: TextAlign.center,
            style: AppTextStyles.quranShareSurahName(
              fontSize: titleFontSize,
              color: nameColor,
            ),
          ),
        ],
      ),
    );
  }
}

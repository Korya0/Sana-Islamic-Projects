import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:quran_library/quran_library.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_quran_text.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';

/// Surah-name banner and reference shown above a Quranic adhkar item.
class AdhkarQuranHeader extends StatelessWidget {
  const AdhkarQuranHeader({required this.item, super.key});

  final AzkarItem item;

  @override
  Widget build(BuildContext context) {
    final surah = item.surahNumber;
    if (surah == null) return const SizedBox.shrink();
    final name = AdhkarQuranText.surahNames[surah];
    if (name == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s4),
      child: Stack(
        alignment: Alignment.center,
        children: [
          SvgPicture.asset(
            AdhkarQuranText.surahBannerAsset,
            height: AppSpacing.s48,
            colorFilter: ColorFilter.mode(
              context.colors.iconBrand,
              BlendMode.modulate,
            ),
          ),
          Text(
            name,
            textAlign: TextAlign.center,
            style: AppTextStyles.font16W700Primary(context),
          ),
        ],
      ),
    );
  }
}

/// Basmala or istiadha shown before a Quranic adhkar item's ayah text.
class AdhkarQuranPrefix extends StatelessWidget {
  const AdhkarQuranPrefix({required this.item, super.key});

  final AzkarItem item;

  @override
  Widget build(BuildContext context) {
    return switch (item.prefix) {
      AzkarItemPrefix.bismillah => BasmallahWidget(
        surahNumber:
            item.surahNumber ?? AdhkarQuranText.defaultBasmalaSurahNumber,
        basmalaStyle: BasmalaStyle(
          basmalaColor: context.colors.textPrimary,
          basmalaFontSize: AppSpacing.f24,
          verticalPadding: AppConstants.p0,
        ),
      ),
      AzkarItemPrefix.istiadha => Text(
        AdhkarQuranText.istiadha,
        textAlign: TextAlign.center,
        style: AppTextStyles.fontQuran16W400Secondary(context),
      ),
      AzkarItemPrefix.none => const SizedBox.shrink(),
    };
  }
}

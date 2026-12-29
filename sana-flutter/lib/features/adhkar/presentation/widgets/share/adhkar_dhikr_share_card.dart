import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/features/adhkar/presentation/widgets/share/adhkar_share_constants.dart';

/// Devotional share card for a regular adhkar or tasbeeh text.
/// Renders text only (no count/target badge) with a subtle framed style.
class AdhkarDhikrShareCard extends StatelessWidget {
  const AdhkarDhikrShareCard({
    super.key,
    required this.text,
    required this.fontSize,
    required this.isDark,
  });

  final String text;
  final double fontSize;
  final bool isDark;

  /// Non-text vertical chrome inside the outer card padding.
  static double chromeHeight() {
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final background = colors.scaffoldBackgroundColor;
    final textColor = colors.textPrimary;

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
      child: Text(
        text,
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        style: AppTextStyles.fontReadingW400Primary(
          context,
          fontSize,
        ).copyWith(color: textColor, height: AdhkarShareConstants.textLineHeight),
      ),
    );
  }
}



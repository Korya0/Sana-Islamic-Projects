import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_card.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_quran_text.dart';

/// One zikr card in the reading list: the text and an optional [footer]
/// holding the item's counter and actions. It grows with its content; the list
/// owns the scroll.
class AdhkarReaderCard extends StatelessWidget {
  const AdhkarReaderCard({
    required this.text,
    required this.fontSize,
    this.footer,
    this.onTap,
    this.header,
    this.prefix,
    this.textStyle,
    this.textAlign = TextAlign.center,
    this.ayahEnd,
    super.key,
  });

  final String text;
  final double fontSize;

  /// Counter and actions shown under the content's divider.
  final Widget? footer;

  /// Counts one repetition when the content (not the footer) is tapped.
  final VoidCallback? onTap;

  /// Optional content above the text (e.g. a surah-name banner).
  final Widget? header;

  /// Optional content between header and text (e.g. basmala/istiadha).
  final Widget? prefix;

  /// Overrides the default reading text style when set.
  final TextStyle? textStyle;

  /// Alignment of the main text.
  final TextAlign textAlign;

  /// When set, renders a Quran ayah-end ornament after the text.
  final int? ayahEnd;

  static String _toArabicIndic(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final code = digits.codeUnitAt(i) - AppConstants.asciiZero;
      buffer.writeCharCode(AppConstants.arabicIndicZero + code);
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final footer = this.footer;
    final header = this.header;
    final prefix = this.prefix;
    final bodyStyle =
        textStyle ?? AppTextStyles.fontReadingW400Primary(context, fontSize);
    final ayahEnd = this.ayahEnd;
    final displayText = ayahEnd == null
        ? text
        : '$text ${AdhkarQuranText.ayahEndOpen}${_toArabicIndic(ayahEnd)}${AdhkarQuranText.ayahEndClose}';
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppPressable(
            onPressed: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (header != null) ...[header, const AppGap(AppSpacing.s8)],
                if (prefix != null) ...[prefix, const AppGap(AppSpacing.s8)],
                Text(displayText, textAlign: textAlign, style: bodyStyle),
              ],
            ),
          ),
          if (footer != null) ...[
            const AppGap(AppSpacing.s12),
            const AppDivider(),
            const AppGap(AppSpacing.s8),
            footer,
          ],
        ],
      ),
    );
  }
}

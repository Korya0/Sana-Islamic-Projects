import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/services/share/image_share_measurer.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/share/image_share_sheet.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_quran_text.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/presentation/widgets/share/adhkar_dhikr_share_card.dart';
import 'package:sana/features/adhkar/presentation/widgets/share/adhkar_quran_share_card.dart';
import 'package:sana/features/adhkar/presentation/widgets/share/adhkar_share_constants.dart';

const String _adhkarShareFileName = 'adhkar_share.png';
const String _tasbeehShareFileName = 'tasbeeh_share.png';

/// Shows the share-as-image sheet for a regular adhkar or tasbeeh text.
Future<void> showAdhkarDhikrImageShare(
  BuildContext context, {
  required String text,
  bool isTasbeeh = false,
}) async {
  const measurer = ImageShareMeasurer();
  final layout = measurer.measure(
    chromeHeight: AdhkarDhikrShareCard.chromeHeight(),
    measureTextHeight: (fontSize) {
      final painter =
          TextPainter(
            text: TextSpan(
              text: text,
              style: AppTextStyles.fontReadingW400Primary(
                context,
                fontSize,
              ).copyWith(height: AdhkarShareConstants.textLineHeight),
            ),
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
          )..layout(
            maxWidth:
                measurer.contentWidth -
                (AdhkarShareConstants.framePaddingHorizontal * 2) -
                (AdhkarShareConstants.frameBorderWidth * 2),
          );
      final height = painter.height;
      painter.dispose();
      return height;
    },
  );
  if (!context.mounted) return;
  await ImageShareSheet.show(
    context,
    fileName: isTasbeeh ? _tasbeehShareFileName : _adhkarShareFileName,
    initialIsDark: context.brightness == Brightness.dark,
    layout: layout,
    cardBuilder: ({required fontSize, required isDark}) =>
        AdhkarDhikrShareCard(text: text, fontSize: fontSize, isDark: isDark),
  );
}

/// Shows the share-as-image sheet for a Quranic adhkar item.
Future<void> showAdhkarQuranImageShare(
  BuildContext context, {
  required AzkarItem item,
}) async {
  const measurer = ImageShareMeasurer();
  final layout = measurer.measure(
    chromeHeight: AdhkarQuranShareCard.chromeHeight(item),
    measureTextHeight: (fontSize) {
      final style = AppTextStyles.quranShareText(
        fontSize: fontSize,
        height: AppConstants.lh18,
      );
      var total = 0.0;
      if (item.prefix == AzkarItemPrefix.istiadha) {
        final painter = TextPainter(
          text: TextSpan(text: AdhkarQuranText.istiadha, style: style),
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.center,
        )..layout(maxWidth: measurer.contentWidth);
        total += painter.height + AdhkarShareConstants.ornamentGap;
        painter.dispose();
      }
      final displayText = AdhkarShareConstants.formatAyahText(
        item.text,
        item.ayahEnd,
      );
      final painter = TextPainter(
        text: TextSpan(text: displayText, style: style),
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
      )..layout(maxWidth: measurer.contentWidth);
      total += painter.height;
      painter.dispose();
      return total;
    },
  );
  if (!context.mounted) return;
  await ImageShareSheet.show(
    context,
    fileName: _adhkarShareFileName,
    initialIsDark: context.brightness == Brightness.dark,
    layout: layout,
    cardBuilder: ({required fontSize, required isDark}) =>
        AdhkarQuranShareCard(item: item, fontSize: fontSize, isDark: isDark),
  );
}

/// Shows the appropriate share-as-image sheet for an adhkar item.
Future<void> showAdhkarItemImageShare(
  BuildContext context, {
  required AzkarItem item,
}) {
  if (item.type == AzkarItemType.quran) {
    return showAdhkarQuranImageShare(context, item: item);
  }
  return showAdhkarDhikrImageShare(context, text: item.text);
}

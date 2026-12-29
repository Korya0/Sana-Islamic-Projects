import 'dart:async';

import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_action.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_bar.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_quran_block.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_card.dart';
import 'package:sana/features/adhkar/presentation/widgets/share/adhkar_image_share.dart';

/// One zikr in the reading list: its own counter, decrement, reset, and copy
/// inside the shared card. A completed card stays in place, dimmed with its
/// check, and keeps counting above the target.
class AdhkarReaderItem extends StatelessWidget {
  const AdhkarReaderItem({
    required this.item,
    required this.index,
    required this.count,
    required this.fontSize,
    required this.onIncrement,
    required this.onDecrement,
    required this.onReset,
    required this.onCopy,
    super.key,
  });

  final AzkarItem item;
  final int index;
  final int count;
  final double fontSize;

  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onReset;
  final VoidCallback onCopy;

  bool get isComplete => count >= item.targetCount;

  @override
  Widget build(BuildContext context) {
    final isQuran = item.type == AzkarItemType.quran;
    return AnimatedOpacity(
      duration: AppDurations.ms200,
      opacity: isComplete ? AppConstants.half50 : AppConstants.p1,
      child: AdhkarReaderCard(
        key: ValueKey('adhkar_item_${item.id}'),
        text: item.text,
        fontSize: fontSize,
        textStyle: isQuran
            ? AppTextStyles.fontQuranReadingW400Primary(context, fontSize)
            : null,
        header: isQuran && item.surahNumber != null
            ? AdhkarQuranHeader(item: item)
            : null,
        prefix: isQuran && item.prefix != AzkarItemPrefix.none
            ? AdhkarQuranPrefix(item: item)
            : null,
        ayahEnd: isQuran ? item.ayahEnd : null,
        onTap: onIncrement,
        footer: AdhkarCounterBar(
          count: count,
          target: item.targetCount,
          onIncrement: onIncrement,
          onDecrement: onDecrement,
          onReset: onReset,
          resetMessage: context.l10n.adhkarResetCounterMessage,
          actions: [
            AdhkarCounterAction(
              key: ValueKey('adhkar_copy_$index'),
              icon: AppIcons.copy,
              label: context.l10n.adhkarCopy,
              onPressed: onCopy,
            ),
            AdhkarCounterAction(
              key: ValueKey('adhkar_share_$index'),
              icon: AppIcons.share,
              label: context.l10n.quranShareAction,
              onPressed: () =>
                  unawaited(showAdhkarItemImageShare(context, item: item)),
            ),
          ],
        ),
      ),
    );
  }
}

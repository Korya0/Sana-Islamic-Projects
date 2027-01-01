import 'dart:async';

import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/widgets/animations/app_animated_opacity.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/controls/app_icon_button.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_tap.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_quran_block.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_card.dart';

/// One zikr in the reading list: compact counter + visible actions.
class AdhkarReaderItem extends StatelessWidget {
  const AdhkarReaderItem({
    required this.item,
    required this.index,
    required this.count,
    required this.fontSize,
    required this.onIncrement,
    required this.onDecrement,
    required this.onReset,
    super.key,
  });

  final AzkarItem item;
  final int index;
  final int count;
  final double fontSize;

  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onReset;

  bool get isComplete => count >= item.targetCount;

  bool get canCountAboveTarget => count < AdhkarLimits.countCap;

  Future<void> _confirmReset(BuildContext context) async {
    if (count <= 0) return;
    final confirmed = await AppDialog.showConfirm(
      context,
      title: context.l10n.adhkarResetCounterTitle,
      message: context.l10n.adhkarResetCounterMessage,
      confirmLabel: context.l10n.adhkarResetCounterConfirm,
      closeTooltip: context.l10n.close,
      isDestructive: true,
    );
    if (confirmed) onReset();
  }

  @override
  Widget build(BuildContext context) {
    final isQuran = item.type == AzkarItemType.quran;
    final canIncrement = canCountAboveTarget;
    return AppAnimatedOpacity(
      duration: AppDurations.ms200,
      opacity: isComplete ? AppConstants.half50 : AppConstants.one,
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
        onTap: canIncrement ? onIncrement : null,
        footer: Row(
          children: [
            Expanded(
              child: AppPressable(
                onPressed: canIncrement ? onIncrement : null,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AdhkarCounterTap(
                    key: ValueKey('adhkar_count_area_$index'),
                    count: count,
                    target: item.targetCount,
                    dimension: AppSpacing.s48,
                    onPressed: canIncrement ? onIncrement : null,
                  ),
                ),
              ),
            ),
            AppIconButton(
              key: ValueKey('adhkar_reset_$index'),
              icon: AppIcons.refresh,
              tooltip: context.l10n.adhkarResetCounter,
              onPressed: count > 0
                  ? () => unawaited(_confirmReset(context))
                  : null,
            ),
            AppIconButton(
              key: ValueKey('adhkar_decrement_$index'),
              icon: AppIcons.minus,
              tooltip: context.l10n.adhkarDecrementOne,
              onPressed: count > 0 ? onDecrement : null,
            ),
          ],
        ),
      ),
    );
  }
}

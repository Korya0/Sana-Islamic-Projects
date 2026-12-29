import 'dart:async';

import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/controls/app_icon_button.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_action.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_actions_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_tap.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_quran_block.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_card.dart';
import 'package:sana/features/adhkar/presentation/widgets/share/adhkar_image_share.dart';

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

  Future<void> _openActions(BuildContext context) async {
    final canAdjust = count > 0;
    final action = await AdhkarCounterActionsSheet.show(
      context,
      actions: [
        AdhkarCounterAction(
          key: const ValueKey('adhkar_reset_action'),
          icon: AppIcons.refresh,
          label: context.l10n.adhkarResetCounter,
          onPressed: canAdjust
              ? () async {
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
              : null,
        ),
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
    );
    if (!context.mounted) return;
    action?.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final isQuran = item.type == AzkarItemType.quran;
    final canIncrement = !isComplete;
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
              key: const ValueKey('adhkar_decrement'),
              icon: AppIcons.minus,
              tooltip: context.l10n.adhkarDecrementOne,
              onPressed: count > 0 ? onDecrement : null,
            ),
            AppIconButton(
              key: ValueKey('adhkar_actions_$index'),
              icon: AppIcons.moreVertical,
              tooltip: context.l10n.adhkarOptions,
              onPressed: () => unawaited(_openActions(context)),
            ),
          ],
        ),
      ),
    );
  }
}

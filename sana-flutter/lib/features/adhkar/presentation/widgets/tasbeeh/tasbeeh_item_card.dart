import 'dart:async';

import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/clipboard_copy.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/controls/app_icon_button.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_action.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_actions_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_tap.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_card.dart';
import 'package:sana/features/adhkar/presentation/widgets/share/adhkar_image_share.dart';

/// One saved tasbeeh as a list card: compact counter and visible actions.
class TasbeehItemCard extends StatelessWidget {
  const TasbeehItemCard({
    required this.item,
    required this.fontSize,
    required this.onIncrement,
    required this.onDecrement,
    required this.onReset,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final TasbeehItem item;
  final double fontSize;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onReset;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  Future<void> _copy(BuildContext context) async {
    final copied = await copyTextToClipboard(item.text);
    if (!context.mounted) return;
    AppToast.show(
      context,
      copied ? context.l10n.adhkarCopied : context.l10n.adhkarCopyError,
      type: copied ? AppToastType.success : AppToastType.error,
    );
  }

  Future<void> _openActions(BuildContext context) async {
    final canAdjust = item.count > 0;
    final action = await AdhkarCounterActionsSheet.show(
      context,
      actions: [
        AdhkarCounterAction(
          key: ValueKey('tasbeeh_reset_${item.id}'),
          icon: AppIcons.refresh,
          label: context.l10n.adhkarResetCounter,
          onPressed: canAdjust
              ? () async {
                  final confirmed = await AppDialog.showConfirm(
                    context,
                    title: context.l10n.adhkarResetCounterTitle,
                    message: context.l10n.tasbeehResetCounterMessage,
                    confirmLabel: context.l10n.adhkarResetCounterConfirm,
                    closeTooltip: context.l10n.close,
                    isDestructive: true,
                  );
                  if (confirmed) onReset();
                }
              : null,
        ),
        AdhkarCounterAction(
          key: ValueKey('tasbeeh_copy_${item.id}'),
          icon: AppIcons.copy,
          label: context.l10n.adhkarCopy,
          onPressed: () => unawaited(_copy(context)),
        ),
        AdhkarCounterAction(
          key: ValueKey('tasbeeh_share_${item.id}'),
          icon: AppIcons.share,
          label: context.l10n.quranShareAction,
          onPressed: () => unawaited(
            showAdhkarDhikrImageShare(
              context,
              text: item.text,
              isTasbeeh: true,
            ),
          ),
        ),
        AdhkarCounterAction(
          key: ValueKey('tasbeeh_edit_${item.id}'),
          icon: AppIcons.edit,
          label: context.l10n.edit,
          onPressed: onEdit,
        ),
        AdhkarCounterAction(
          key: ValueKey('tasbeeh_delete_${item.id}'),
          icon: AppIcons.delete,
          label: context.l10n.delete,
          isDanger: true,
          onPressed: onDelete,
        ),
      ],
    );
    if (!context.mounted) return;
    action?.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final target = item.targetCount;
    final isDone = target != null && item.count >= target;
    final canIncrement = !isDone;
    return AdhkarReaderCard(
      key: ValueKey('tasbeeh_card_${item.id}'),
      text: item.text,
      fontSize: fontSize,
      onTap: canIncrement ? onIncrement : null,
      footer: Row(
        children: [
          Expanded(
              child: AppPressable(
                onPressed: canIncrement ? onIncrement : null,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AdhkarCounterTap(
                    key: ValueKey('tasbeeh_count_area_${item.id}'),
                    count: item.count,
                    target: target,
                    dimension: AppSpacing.s48,
                    onPressed: canIncrement ? onIncrement : null,
                  ),
                ),
              ),
            ),
          const Spacer(),
          AppIconButton(
            key: ValueKey('tasbeeh_decrement_${item.id}'),
            icon: AppIcons.minus,
            tooltip: context.l10n.adhkarDecrementOne,
            onPressed: item.count > 0 ? onDecrement : null,
          ),
          AppIconButton(
            key: ValueKey('tasbeeh_actions_${item.id}'),
            icon: AppIcons.moreVertical,
            tooltip: context.l10n.adhkarOptions,
            onPressed: () => unawaited(_openActions(context)),
          ),
        ],
      ),
    );
  }
}

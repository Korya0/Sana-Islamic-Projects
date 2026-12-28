import 'package:flutter/material.dart';

import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_action.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_bar.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_card.dart';

/// One saved tasbeeh as a list card: its own counter, reset, edit, and
/// delete inside the shared reading card. Tapping the card also selects it,
/// which is what the volume buttons and the home card follow.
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

  @override
  Widget build(BuildContext context) {
    return AdhkarReaderCard(
      key: ValueKey('tasbeeh_card_${item.id}'),
      text: item.text,
      fontSize: fontSize,
      onTap: onIncrement,
      footer: AdhkarCounterBar(
        count: item.count,
        // Null target means free counting: the ring shows the actual
        // compact count and wraps at 1000.
        target: item.targetCount,
        // A tap at the target starts the next cycle; free counting runs to
        // the cap, past the 1000 wrap.
        incrementEnabled: item.hasTarget
            ? true
            : item.count < AdhkarLimits.countCap,
        onIncrement: onIncrement,
        onDecrement: onDecrement,
        onReset: onReset,
        resetMessage: context.l10n.tasbeehResetCounterMessage,
        actions: [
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
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_card.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_button.dart';

/// Focused tasbeeh card (spec Part 2): the centered text scrolls inside the
/// card, with icon-only edit/delete actions at its end side.
class TasbeehReadingCard extends StatelessWidget {
  const TasbeehReadingCard({
    required this.item,
    required this.fontSize,
    required this.onEditPressed,
    required this.onDeletePressed,
    super.key,
  });

  final TasbeehItem item;
  final double fontSize;
  final VoidCallback onEditPressed;
  final VoidCallback onDeletePressed;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s12),
      child: Stack(
        children: [
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(
                    child: Text(
                      item.text,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.fontReadingW700Primary(
                        context,
                        fontSize,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            top: 0,
            end: 0,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AdhkarCounterButton(
                  key: const ValueKey('tasbeeh_edit'),
                  icon: AppIcons.edit,
                  label: context.l10n.tasbeehEdit,
                  size: AppSpacing.icon20,
                  onPressed: onEditPressed,
                ),
                AdhkarCounterButton(
                  key: const ValueKey('tasbeeh_delete'),
                  icon: AppIcons.delete,
                  label: context.l10n.tasbeehDelete,
                  size: AppSpacing.icon20,
                  onPressed: onDeletePressed,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

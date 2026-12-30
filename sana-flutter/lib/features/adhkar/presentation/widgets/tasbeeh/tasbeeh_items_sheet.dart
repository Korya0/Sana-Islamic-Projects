import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_card.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/core/widgets/states/app_state_content.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_button.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_item_actions_sheet.dart';

/// Saved tasbeeh list (spec Part 2, A�U,OO�U.Oc OU,O3O"O-A�): selecting an item switches
/// the counter in place; each item opens its edit/delete actions from a menu.
/// The list is bounded to about five and a half items and scrolls inside its card.
class TasbeehItemsSheet extends StatelessWidget {
  const TasbeehItemsSheet({
    required this.items,
    required this.onSelect,
    required this.onEdit,
    required this.onDelete,
    this.selectedId,
    super.key,
  });

  final List<TasbeehItem> items;
  final int? selectedId;
  final ValueChanged<TasbeehItem> onSelect;
  final ValueChanged<TasbeehItem> onEdit;
  final ValueChanged<TasbeehItem> onDelete;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return AppStateContent(
        icon: AppIcons.empty,
        title: context.l10n.tasbeehEmptyList,
        variant: AppStateVariant.inline,
      );
    }
    return AppCard(
      // No outer padding: the list clips at the card border while scrolling.
      padding: EdgeInsets.zero,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: AppSpacing.icon56 * AppConstants.rows55,
        ),
        child: ListView.separated(
          shrinkWrap: true,
          padding: const EdgeInsetsDirectional.only(
            start: AppSpacing.s6,
            end: AppSpacing.s8,
            top: AppSpacing.s2,
            bottom: AppSpacing.s2,
          ),
          itemCount: items.length,
          separatorBuilder: (context, index) => const AppDivider(),
          itemBuilder: (context, index) => SizedBox(
            height: AppSpacing.icon56,
            child: _TasbeehItemTile(
              item: items[index],
              isSelected: items[index].id == selectedId,
              onSelect: () => onSelect(items[index]),
              onEdit: () => onEdit(items[index]),
              onDelete: () => onDelete(items[index]),
            ),
          ),
        ),
      ),
    );
  }
}

class _TasbeehItemTile extends StatelessWidget {
  const _TasbeehItemTile({
    required this.item,
    required this.isSelected,
    required this.onSelect,
    required this.onEdit,
    required this.onDelete,
  });

  final TasbeehItem item;
  final bool isSelected;
  final VoidCallback onSelect;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      key: ValueKey('tasbeeh_item_selected_${item.id}'),
      selected: isSelected,
      child: AppPressable(
        onPressed: onSelect,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: AppSpacing.s8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  item.text,
                  maxLines: AppConstants.max1,
                  overflow: TextOverflow.ellipsis,
                  // Selection is only a text-color change, never a card tint.
                  style: AppTextStyles.font14W700Primary(context).copyWith(
                    color: isSelected ? context.colors.textBrand : null,
                  ),
                ),
              ),
              if (item.count > 0)
                Text(
                  '${item.count}',
                  style: AppTextStyles.font12W500Secondary(context),
                ),
              AdhkarCounterButton(
                key: ValueKey('tasbeeh_item_actions_${item.id}'),
                icon: AppIcons.moreVertical,
                label: context.l10n.adhkarOptions,
                iconAlignment: AlignmentDirectional.centerEnd,
                onPressed: () async {
                  final action = await TasbeehItemActionsSheet.show(
                    context,
                    itemText: item.text,
                  );
                  if (!context.mounted) return;
                  final callback = switch (action) {
                    TasbeehItemAction.edit => onEdit,
                    TasbeehItemAction.delete => onDelete,
                    null => null,
                  };
                  callback?.call();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

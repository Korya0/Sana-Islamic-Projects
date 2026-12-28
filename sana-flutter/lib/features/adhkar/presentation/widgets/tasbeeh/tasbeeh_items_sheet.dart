import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_card.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/controls/app_icon_button.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/states/app_state_content.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_menu_tile.dart';

/// Saved tasbeeh list (spec Part 2, «قائمة السبح»): selecting an item switches
/// the counter in place; item actions are available from each item's menu.
/// The list is bounded to about five and a half items and scrolls inside its card.
class TasbeehItemsSheet extends StatelessWidget {
  const TasbeehItemsSheet({
    required this.items,
    required this.onSelect,
    required this.onEdit,
    required this.onDelete,
    required this.onCreate,
    this.selectedId,
    super.key,
  });

  final List<TasbeehItem> items;
  final int? selectedId;
  final ValueChanged<TasbeehItem> onSelect;
  final ValueChanged<TasbeehItem> onEdit;
  final ValueChanged<TasbeehItem> onDelete;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (items.isEmpty)
          AppStateContent(
            icon: AppIcons.empty,
            title: context.l10n.tasbeehEmptyList,
            variant: AppStateVariant.inline,
          )
        else
          AppCard(
            // No outer padding: the list clips at the card border while scrolling.
            padding: EdgeInsets.zero,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: AppSpacing.icon56 * AppConstants.rows55,
              ),
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s6,
                  vertical: AppSpacing.s2,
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
          ),
        AdhkarMenuTile(
          key: const ValueKey('tasbeeh_items_create'),
          icon: AppIcons.add,
          label: context.l10n.tasbeehCreate,
          onPressed: onCreate,
        ),
      ],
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
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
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
              AppIconButton(
                key: ValueKey('tasbeeh_item_actions_${item.id}'),
                icon: AppIcons.moreVertical,
                tooltip: context.l10n.adhkarOptions,
                onPressed: () => _openActions(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openActions(BuildContext context) async {
    final action = await _TasbeehItemActionsSheet.show(context);
    if (!context.mounted) return;
    switch (action) {
      case _TasbeehItemAction.edit:
        onEdit();
      case _TasbeehItemAction.delete:
        onDelete();
      case null:
        break;
    }
  }
}

enum _TasbeehItemAction { edit, delete }

abstract final class _TasbeehItemActionsSheet {
  static Future<_TasbeehItemAction?> show(BuildContext context) {
    return AppBottomSheet.show<_TasbeehItemAction>(
      context,
      title: context.l10n.adhkarOptions,
      closeTooltip: context.l10n.adhkarBack,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AdhkarMenuTile(
            key: const ValueKey('tasbeeh_item_menu_edit'),
            icon: AppIcons.edit,
            label: context.l10n.edit,
            onPressed: () => Navigator.pop(context, _TasbeehItemAction.edit),
          ),
          const AppDivider(),
          AdhkarMenuTile(
            key: const ValueKey('tasbeeh_item_menu_delete'),
            icon: AppIcons.delete,
            label: context.l10n.delete,
            isDanger: true,
            onPressed: () => Navigator.pop(context, _TasbeehItemAction.delete),
          ),
        ],
      ),
    );
  }
}

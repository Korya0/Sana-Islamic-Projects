import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/adhkar/presentation/cubits/editor/category_editor_state.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_button.dart';

/// One reorderable row in the category editor (spec Part 3): drag handle,
/// the zikr text with its target, and edit/remove actions. Bundled originals
/// expose only edit (the form then locks text to the target field) and never
/// a remove action.
class EditorItemTile extends StatelessWidget {
  const EditorItemTile({
    required this.entry,
    required this.dragIndex,
    required this.onEditPressed,
    required this.onRemovePressed,
    super.key,
  });

  final EditorItem entry;

  /// Index handed to the drag listener that wraps the handle.
  final int dragIndex;

  final VoidCallback onEditPressed;
  final VoidCallback onRemovePressed;

  @override
  Widget build(BuildContext context) {
    final item = entry.item;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s4,
        vertical: AppSpacing.s2,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.r12),
        border: Border.all(
          width: AppSpacing.bw1,
          color: context.colors.dividerColor,
        ),
      ),
      child: Row(
        children: [
          ReorderableDragStartListener(
            index: dragIndex,
            child: Semantics(
              label: context.l10n.categoryEditorReorder,
              child: Padding(
                // 24 icon + 12 + 12 = the 48 dp tap-target baseline.
                padding: const EdgeInsets.all(AppSpacing.s12),
                child: Icon(
                  AppIcons.drag,
                  size: AppSpacing.icon24,
                  color: context.colors.iconNeutral,
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.text,
                  maxLines: AppConstants.max2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.font14W700Primary(context),
                ),
                const AppGap(AppSpacing.s2),
                Text(
                  '${item.targetCount}',
                  style: AppTextStyles.font12W500Secondary(context),
                ),
              ],
            ),
          ),
          AdhkarCounterButton(
            key: const ValueKey('editor_item_edit'),
            icon: AppIcons.edit,
            label: context.l10n.categoryEditorEditItem,
            size: AppSpacing.icon20,
            onPressed: onEditPressed,
          ),
          if (!entry.isOriginal)
            AdhkarCounterButton(
              key: const ValueKey('editor_item_remove'),
              icon: AppIcons.delete,
              label: context.l10n.categoryEditorRemoveItem,
              size: AppSpacing.icon20,
              onPressed: onRemovePressed,
            ),
        ],
      ),
    );
  }
}

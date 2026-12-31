import 'package:flutter/material.dart';

import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_menu_tile.dart';

/// Actions chosen from the home category sheet.
enum AdhkarCategoryAction { pin, unpin, reminder, edit, delete, restore }

/// Category actions for the home grid (spec Part 1 lines 26-27), the same
/// set the reader menu offers: pin/unpin, reminder, edit, and restore or
/// delete when they apply. The owner performs the chosen action.
class AdhkarCategoryActionsSheet extends StatelessWidget {
  const AdhkarCategoryActionsSheet({
    required this.isFavorite,
    required this.isCustom,
    required this.isBuiltInModified,
    super.key,
  });

  final bool isFavorite;
  final bool isCustom;
  final bool isBuiltInModified;

  static Future<AdhkarCategoryAction?> show(
    BuildContext context, {
    required String categoryTitle,
    required bool isFavorite,
    required bool isCustom,
    required bool isBuiltInModified,
  }) {
    final _ = categoryTitle;
    return AppBottomSheet.show<AdhkarCategoryAction>(
      context,
      title: context.l10n.adhkarOptions,
      closeTooltip: context.l10n.back,
      body: AdhkarCategoryActionsSheet(
        isFavorite: isFavorite,
        isCustom: isCustom,
        isBuiltInModified: isBuiltInModified,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AdhkarMenuTile(
          key: const ValueKey('adhkar_favorite_action'),
          icon: AppIcons.bookmark,
          label: isFavorite
              ? context.l10n.adhkarFavoriteUnpin
              : context.l10n.adhkarFavoritePin,
          onPressed: () => Navigator.pop(
            context,
            isFavorite ? AdhkarCategoryAction.unpin : AdhkarCategoryAction.pin,
          ),
        ),
        const AppDivider(),
        AdhkarMenuTile(
          key: const ValueKey('adhkar_reminder_action'),
          icon: AppIcons.clock,
          label: context.l10n.reminderSheetTitle,
          onPressed: () =>
              Navigator.pop(context, AdhkarCategoryAction.reminder),
        ),
        const AppDivider(),
        AdhkarMenuTile(
          key: const ValueKey('adhkar_edit_action'),
          icon: AppIcons.edit,
          label: context.l10n.categoryEditorEditTitle,
          onPressed: () => Navigator.pop(context, AdhkarCategoryAction.edit),
        ),
        if (isCustom) ...[
          const AppDivider(),
          AdhkarMenuTile(
            key: const ValueKey('adhkar_delete_action'),
            icon: AppIcons.delete,
            label: context.l10n.categoryMenuDelete,
            isDanger: true,
            onPressed: () =>
                Navigator.pop(context, AdhkarCategoryAction.delete),
          ),
        ] else if (isBuiltInModified) ...[
          const AppDivider(),
          AdhkarMenuTile(
            key: const ValueKey('adhkar_restore_action'),
            icon: AppIcons.refresh,
            label: context.l10n.categoryMenuRestore,
            onPressed: () =>
                Navigator.pop(context, AdhkarCategoryAction.restore),
          ),
        ],
      ],
    );
  }
}

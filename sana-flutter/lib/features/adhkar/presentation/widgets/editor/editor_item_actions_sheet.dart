import 'package:flutter/material.dart';

import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/controls/app_menu_tile.dart';

/// The action selected for a removable category-editor item.
enum EditorItemAction { edit, remove }

/// Edit and remove actions for one removable item in the category editor.
class EditorItemActionsSheet extends StatelessWidget {
  const EditorItemActionsSheet({super.key});

  static Future<EditorItemAction?> show(
    BuildContext context, {
    required String itemText,
  }) {
    final _ = itemText;
    return AppBottomSheet.show<EditorItemAction>(
      context,
      title: context.l10n.adhkarOptions,
      closeTooltip: context.l10n.back,
      body: const EditorItemActionsSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppMenuList(
      children: [
        AppMenuTile(
          key: const ValueKey('editor_item_edit_action'),
          icon: AppIcons.edit,
          label: context.l10n.categoryEditorEditItem,
          onPressed: () => context.popRoot(EditorItemAction.edit),
        ),
        AppMenuTile(
          key: const ValueKey('editor_item_remove_action'),
          icon: AppIcons.delete,
          label: context.l10n.categoryEditorRemoveItem,
          isDanger: true,
          onPressed: () => context.popRoot(EditorItemAction.remove),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_menu_tile.dart';

/// The action selected for a saved tasbeeh item.
enum TasbeehItemAction { edit, delete }

/// Edit and delete actions for one saved tasbeeh item.
class TasbeehItemActionsSheet extends StatelessWidget {
  const TasbeehItemActionsSheet({super.key});

  static Future<TasbeehItemAction?> show(
    BuildContext context, {
    required String itemText,
  }) {
    final _ = itemText;
    return AppBottomSheet.show<TasbeehItemAction>(
      context,
      title: context.l10n.adhkarOptions,
      closeTooltip: context.l10n.adhkarBack,
      body: const TasbeehItemActionsSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AdhkarMenuTile(
          key: const ValueKey('tasbeeh_item_edit_action'),
          icon: AppIcons.edit,
          label: context.l10n.edit,
          onPressed: () => Navigator.pop(context, TasbeehItemAction.edit),
        ),
        const AppDivider(),
        AdhkarMenuTile(
          key: const ValueKey('tasbeeh_item_delete_action'),
          icon: AppIcons.delete,
          label: context.l10n.delete,
          isDanger: true,
          onPressed: () => Navigator.pop(context, TasbeehItemAction.delete),
        ),
      ],
    );
  }
}

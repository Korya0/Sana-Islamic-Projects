import 'package:flutter/material.dart';

import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_action.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_menu_tile.dart';

/// Actions available from a counter card's overflow menu.
class AdhkarCounterActionsSheet extends StatelessWidget {
  const AdhkarCounterActionsSheet({required this.actions, super.key});

  final List<AdhkarCounterAction> actions;

  static Future<AdhkarCounterAction?> show(
    BuildContext context, {
    required List<AdhkarCounterAction> actions,
  }) {
    return AppBottomSheet.show<AdhkarCounterAction>(
      context,
      title: context.l10n.adhkarOptions,
      closeTooltip: context.l10n.adhkarBack,
      body: AdhkarCounterActionsSheet(actions: actions),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, action) in actions.indexed) ...[
          if (index > 0) const AppDivider(),
          AdhkarMenuTile(
            key: action.key,
            icon: action.icon,
            label: action.label,
            isDanger: action.isDanger,
            onPressed: action.onPressed == null
                ? null
                : () => Navigator.pop(context, action),
          ),
        ],
      ],
    );
  }
}

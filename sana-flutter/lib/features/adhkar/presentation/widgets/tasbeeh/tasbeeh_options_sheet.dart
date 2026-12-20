import 'package:flutter/material.dart';

import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_menu_tile.dart';

/// Actions chosen from the tasbeeh options sheet.
enum TasbeehOptionsAction { reminder, settings, list, create }

/// Tasbeeh options menu (spec Part 2): reminder, shared settings, the saved
/// list, and create — the same sheet from the tasbeeh screen header and the
/// home section header. The owner performs the chosen action.
class TasbeehOptionsSheet extends StatelessWidget {
  const TasbeehOptionsSheet({required this.isEnabled, super.key});

  /// Tiles are disabled while the tasbeeh state has not loaded.
  final bool isEnabled;

  static Future<TasbeehOptionsAction?> show(
    BuildContext context, {
    required bool isEnabled,
  }) {
    return AppBottomSheet.show<TasbeehOptionsAction>(
      context,
      title: context.l10n.adhkarOptions,
      closeTooltip: context.l10n.adhkarBack,
      body: TasbeehOptionsSheet(isEnabled: isEnabled),
    );
  }

  @override
  Widget build(BuildContext context) {
    VoidCallback? action(TasbeehOptionsAction value) =>
        isEnabled ? () => Navigator.pop(context, value) : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AdhkarMenuTile(
          key: const ValueKey('tasbeeh_menu_reminder'),
          icon: AppIcons.clock,
          label: context.l10n.reminderSheetTitle,
          onPressed: action(TasbeehOptionsAction.reminder),
        ),
        const AppDivider(),
        AdhkarMenuTile(
          key: const ValueKey('tasbeeh_menu_settings'),
          icon: AppIcons.settings,
          label: context.l10n.adhkarSettingsTitle,
          onPressed: action(TasbeehOptionsAction.settings),
        ),
        const AppDivider(),
        AdhkarMenuTile(
          key: const ValueKey('tasbeeh_menu_list'),
          icon: AppIcons.listCheck,
          label: context.l10n.tasbeehList,
          onPressed: action(TasbeehOptionsAction.list),
        ),
        const AppDivider(),
        AdhkarMenuTile(
          key: const ValueKey('tasbeeh_menu_create'),
          icon: AppIcons.add,
          label: context.l10n.tasbeehCreate,
          onPressed: action(TasbeehOptionsAction.create),
        ),
      ],
    );
  }
}

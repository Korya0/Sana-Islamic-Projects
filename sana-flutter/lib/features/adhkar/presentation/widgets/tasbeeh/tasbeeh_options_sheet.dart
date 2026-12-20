import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';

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
        _MenuTile(
          key: const ValueKey('tasbeeh_menu_reminder'),
          icon: AppIcons.clock,
          label: context.l10n.reminderSheetTitle,
          onPressed: action(TasbeehOptionsAction.reminder),
        ),
        const AppDivider(),
        _MenuTile(
          key: const ValueKey('tasbeeh_menu_settings'),
          icon: AppIcons.settings,
          label: context.l10n.adhkarSettingsTitle,
          onPressed: action(TasbeehOptionsAction.settings),
        ),
        const AppDivider(),
        _MenuTile(
          key: const ValueKey('tasbeeh_menu_list'),
          icon: AppIcons.listCheck,
          label: context.l10n.tasbeehList,
          onPressed: action(TasbeehOptionsAction.list),
        ),
        const AppDivider(),
        _MenuTile(
          key: const ValueKey('tasbeeh_menu_create'),
          icon: AppIcons.add,
          label: context.l10n.tasbeehCreate,
          onPressed: action(TasbeehOptionsAction.create),
        ),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return AppPressable(
      onPressed: onPressed,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.s8,
          vertical: AppSpacing.s12,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: AppSpacing.icon20,
              color: enabled
                  ? context.colors.iconBrand
                  : context.colors.iconDisabled,
            ),
            const AppGap.horizontal(AppSpacing.s12),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.withOverrides(
                  AppTextStyles.font14W700Primary(context),
                  color: enabled ? null : context.colors.textDisabled,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

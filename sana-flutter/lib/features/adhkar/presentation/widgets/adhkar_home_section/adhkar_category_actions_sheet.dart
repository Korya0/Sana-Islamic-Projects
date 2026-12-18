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
    return AppBottomSheet.show<AdhkarCategoryAction>(
      context,
      title: categoryTitle,
      closeTooltip: context.l10n.adhkarBack,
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
        _ActionTile(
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
        _ActionTile(
          key: const ValueKey('adhkar_reminder_action'),
          icon: AppIcons.clock,
          label: context.l10n.reminderSheetTitle,
          onPressed: () =>
              Navigator.pop(context, AdhkarCategoryAction.reminder),
        ),
        const AppDivider(),
        _ActionTile(
          key: const ValueKey('adhkar_edit_action'),
          icon: AppIcons.edit,
          label: context.l10n.categoryMenuEdit,
          onPressed: () => Navigator.pop(context, AdhkarCategoryAction.edit),
        ),
        if (isCustom) ...[
          const AppDivider(),
          _ActionTile(
            key: const ValueKey('adhkar_delete_action'),
            icon: AppIcons.delete,
            label: context.l10n.categoryMenuDelete,
            isDanger: true,
            onPressed: () =>
                Navigator.pop(context, AdhkarCategoryAction.delete),
          ),
        ] else if (isBuiltInModified) ...[
          const AppDivider(),
          _ActionTile(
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

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isDanger = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    final color = isDanger
        ? context.colors.errorText
        : context.colors.iconBrand;
    return AppPressable(
      onPressed: onPressed,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.s8,
          vertical: AppSpacing.s12,
        ),
        child: Row(
          children: [
            Icon(icon, size: AppSpacing.icon20, color: color),
            const AppGap.horizontal(AppSpacing.s12),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.font14W700Primary(
                  context,
                ).copyWith(color: isDanger ? context.colors.errorText : null),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

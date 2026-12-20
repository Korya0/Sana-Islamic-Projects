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

/// Actions chosen from the adhkar home options sheet.
enum AdhkarHomeOptionsAction { settings, addCategory }

/// Home adhkar options menu, styled like the reader options sheet: the
/// shared reading settings and the add-category entry. The owner performs
/// the chosen action.
class AdhkarHomeOptionsSheet extends StatelessWidget {
  const AdhkarHomeOptionsSheet({super.key});

  static Future<AdhkarHomeOptionsAction?> show(BuildContext context) {
    return AppBottomSheet.show<AdhkarHomeOptionsAction>(
      context,
      title: context.l10n.adhkarOptions,
      closeTooltip: context.l10n.adhkarBack,
      body: const AdhkarHomeOptionsSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ActionTile(
          key: const ValueKey('adhkar_options_settings'),
          icon: AppIcons.settings,
          label: context.l10n.adhkarSettingsTitle,
          onPressed: () =>
              Navigator.pop(context, AdhkarHomeOptionsAction.settings),
        ),
        const AppDivider(),
        _ActionTile(
          key: const ValueKey('adhkar_options_add_category'),
          icon: AppIcons.add,
          label: context.l10n.adhkarAddCategory,
          onPressed: () =>
              Navigator.pop(context, AdhkarHomeOptionsAction.addCategory),
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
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
              color: context.colors.iconBrand,
            ),
            const AppGap.horizontal(AppSpacing.s12),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.font14W700Primary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

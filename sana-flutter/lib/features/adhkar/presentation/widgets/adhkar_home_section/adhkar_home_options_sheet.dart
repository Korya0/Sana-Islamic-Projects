import 'package:flutter/material.dart';

import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_menu_tile.dart';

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
        AdhkarMenuTile(
          key: const ValueKey('adhkar_options_settings'),
          icon: AppIcons.settings,
          label: context.l10n.adhkarSettingsTitle,
          onPressed: () =>
              Navigator.pop(context, AdhkarHomeOptionsAction.settings),
        ),
        const AppDivider(),
        AdhkarMenuTile(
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

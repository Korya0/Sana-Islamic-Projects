import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_header.dart';
import 'package:sana/core/widgets/controls/app_icon_button.dart';

/// Header shared by the adhkar screens (reader, tasbeeh): back button, a
/// centered title, and the options action at the end side.
class AdhkarScreenHeader extends StatelessWidget {
  const AdhkarScreenHeader({
    required this.title,
    required this.onBackPressed,
    required this.onOptionsPressed,
    super.key,
  });

  final String title;
  final VoidCallback onBackPressed;
  final VoidCallback onOptionsPressed;

  @override
  Widget build(BuildContext context) {
    return AppTopBar(
      title: title,
      backTooltip: context.l10n.adhkarBack,
      onBackPressed: onBackPressed,
      trailing: AppIconButton(
        icon: AppIcons.more,
        tooltip: context.l10n.adhkarOptions,
        color: context.colors.iconBrand,
        alignment: AlignmentDirectional.centerEnd,
        onPressed: onOptionsPressed,
      ),
    );
  }
}

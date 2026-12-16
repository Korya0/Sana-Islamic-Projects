import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/controls/app_back_button.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';

/// Reader header: back button, centered category title, and the options
/// action (the shared settings sheet arrives with its own task).
class AdhkarReaderHeader extends StatelessWidget {
  const AdhkarReaderHeader({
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
    return Row(
      children: [
        AppBackButton(
          tooltip: context.l10n.adhkarBack,
          onPressed: onBackPressed,
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            maxLines: AppConstants.max1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.font16W700Primary(context),
          ),
        ),
        Semantics(
          label: context.l10n.adhkarOptions,
          button: true,
          child: AppPressable(
            onPressed: onOptionsPressed,
            child: SizedBox(
              width: AppConstants.tap48,
              height: AppConstants.tap48,
              child: Icon(
                AppIcons.more,
                size: AppSpacing.icon24,
                color: context.colors.iconBrand,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

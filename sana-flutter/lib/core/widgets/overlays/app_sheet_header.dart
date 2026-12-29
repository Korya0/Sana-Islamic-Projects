import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/animations/app_circle_progress.dart';
import 'package:sana/core/widgets/controls/app_icon_button.dart';
import 'package:sana/core/widgets/controls/app_text_button.dart';
import 'package:sana/core/widgets/app_gap.dart';

class AppSheetHeader extends StatelessWidget {
  const AppSheetHeader({
    super.key,
    required this.title,
    required this.onDismiss,
    this.onSave,
    this.saveText,
    this.isSaveEnabled = false,
    this.isSaving = false,
    this.closeTooltip,
    this.saveKey,
    this.trailingActions,
  });

  final String title;
  final VoidCallback onDismiss;
  final VoidCallback? onSave;
  final String? saveText;
  final bool isSaveEnabled;
  final bool isSaving;
  final String? closeTooltip;
  final Key? saveKey;
  final List<Widget>? trailingActions;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppIconButton(
          tooltip: closeTooltip,
          icon: AppIcons.close,
          onPressed: onDismiss,
        ),
        const AppGap.horizontal(AppSpacing.s4),
        Expanded(
          child: Text(
            title,
            maxLines: AppConstants.max1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.start,
            style: AppTextStyles.font16W700Primary(context),
          ),
        ),
        ...?trailingActions,
        if (onSave != null && saveText != null)
          if (isSaving)
            AppCircleProgress(
              size: AppSpacing.s16,
              color: context.colors.textBrand,
            )
          else
            AppTextButton(
              label: saveText!,
              buttonKey: saveKey,
              textStyle: AppTextStyles.font14W700Brand(context),
              onPressed: isSaveEnabled ? onSave : null,
            ),
      ],
    );
  }
}

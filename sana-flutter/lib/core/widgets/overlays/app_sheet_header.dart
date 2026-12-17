import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/controls/app_button.dart';
import 'package:sana/core/widgets/controls/app_icon_button.dart';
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
  });

  final String title;
  final VoidCallback onDismiss;
  final VoidCallback? onSave;
  final String? saveText;
  final bool isSaveEnabled;
  final bool isSaving;
  final String? closeTooltip;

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
        if (onSave != null && saveText != null)
          AppButton(
            label: saveText!,
            variant: AppButtonVariant.text,
            isLoading: isSaving,
            onPressed: !isSaveEnabled || isSaving ? null : onSave,
          ),
      ],
    );
  }
}

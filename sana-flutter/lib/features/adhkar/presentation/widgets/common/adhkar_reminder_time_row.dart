import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/controls/app_text_button.dart';

/// Reminder time row shared by the adhkar reminder sheet and the tasbeeh
/// reminder section: clock icon, time label + [valueText], and the
/// pick-time text action. A null [onPickPressed] disables the action.
/// The picker itself stays with each owner.
class AdhkarReminderTimeRow extends StatelessWidget {
  const AdhkarReminderTimeRow({
    required this.valueText,
    required this.onPickPressed,
    this.pickKey,
    super.key,
  });

  final String valueText;
  final VoidCallback? onPickPressed;
  final Key? pickKey;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          AppIcons.clock,
          size: AppSpacing.icon24,
          color: context.colors.iconBrand,
        ),
        const AppGap.horizontal(AppSpacing.s8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.reminderTimeLabel,
                style: AppTextStyles.font12W500Secondary(context),
              ),
              Text(valueText, style: AppTextStyles.font14W700Primary(context)),
            ],
          ),
        ),
        AppTextButton(
          label: context.l10n.reminderPickTime,
          buttonKey: pickKey,
          textStyle: AppTextStyles.font12W700Brand(context),
          color: context.colors.textBrand,
          onPressed: onPickPressed,
        ),
      ],
    );
  }
}

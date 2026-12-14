import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_gap.dart';

class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final trailingWidget = trailing;
    return Row(
      children: [
        Container(
          width: AppSpacing.s4,
          height: AppSpacing.h18,
          decoration: BoxDecoration(
            color: context.colors.primary,
            borderRadius: BorderRadius.circular(AppRadius.r4),
          ),
        ),
        const AppGap.horizontal(AppSpacing.s8),
        Expanded(
          child: Text(
            title,
            maxLines: AppConstants.maxOneLine,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.font16W700Primary(context),
          ),
        ),
        if (trailingWidget != null) ...[
          const AppGap.horizontal(AppSpacing.s8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSpacing.s48),
            child: trailingWidget,
          ),
        ],
      ],
    );
  }
}

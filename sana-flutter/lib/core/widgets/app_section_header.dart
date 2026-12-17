import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_gap.dart';

class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.trailingMaxWidth = AppSpacing.s48,
  });

  final String title;
  final Widget? trailing;

  /// Caps the trailing widget (an icon by default); null leaves it at its
  /// natural width for text actions.
  final double? trailingMaxWidth;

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
            maxLines: AppConstants.max1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.font16W700Primary(context),
          ),
        ),
        if (trailingWidget != null) ...[
          const AppGap.horizontal(AppSpacing.s8),
          if (trailingMaxWidth == null)
            trailingWidget
          else
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: trailingMaxWidth!),
              child: trailingWidget,
            ),
        ],
      ],
    );
  }
}

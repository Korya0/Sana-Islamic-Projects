import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_marquee_text.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';

/// One cell in the 99 Names grid, styled to match the Home Adhkar grid cells
/// with optional end/bottom dividers and bounded internal text.
class NameOfAllahGridCard extends StatelessWidget {
  const NameOfAllahGridCard({
    required this.item,
    required this.onTap,
    this.hasEndDivider = false,
    this.hasBottomDivider = false,
    this.showNumber = true,
    super.key,
  });

  final NameOfAllahModel item;
  final VoidCallback onTap;
  final bool hasEndDivider;
  final bool hasBottomDivider;

  /// Whether the faint corner number shows; hidden while the grid bones
  /// its skeleton cells so no number is boned in place of real content.
  final bool showNumber;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: AppPressable(
            onPressed: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s12,
                vertical: AppSpacing.s12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppMarqueeText(
                    text: item.nameArabic,
                    textAlign: TextAlign.start,
                    style: AppTextStyles.font16W700Primary(context),
                  ),
                  const AppGap(AppSpacing.s4),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Text(
                        item.meaning,
                        style: AppTextStyles.font12W500Secondary(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // The order number as a faint corner watermark, never a badge that
        // pushes the name off the start edge.
        if (showNumber)
          PositionedDirectional(
            end: AppSpacing.s8,
            bottom: AppSpacing.s4,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: Text(
                  '${item.id}',
                  style: AppTextStyles.font48W800Primary(context).copyWith(
                    color: context.colors.primary.withValues(
                      alpha: AppConstants.opacity12,
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (hasEndDivider)
          PositionedDirectional(
            top: AppSpacing.s8,
            bottom: AppSpacing.s8,
            end: AppConstants.zero,
            child: const AppDivider.vertical(),
          ),
        if (hasBottomDivider)
          PositionedDirectional(
            start: AppSpacing.s8,
            end: AppSpacing.s8,
            bottom: AppConstants.zero,
            child: const AppDivider(),
          ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/app_card.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/features/qibla/presentation/constants/qibla_ui_constants.dart';

class QiblaLoadingSkeleton extends StatelessWidget {
  const QiblaLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final placeholder = context.colors.surfaceDisabled;

    return AppSkeleton(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
        child: Column(
          children: [
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.s16),
              child: Row(
                children: [
                  Container(
                    width: AppSpacing.icon32,
                    height: AppSpacing.icon32,
                    decoration: BoxDecoration(
                      color: placeholder,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const AppGap.horizontal(AppSpacing.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: AppSpacing.s16,
                          width: double.infinity,
                          color: placeholder,
                        ),
                        const AppGap(AppSpacing.s8),
                        Container(
                          height: AppSpacing.s12,
                          width: AppSpacing.w72 * 2,
                          color: placeholder,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const AppGap(AppSpacing.s32),
            Container(
              width: QiblaUiConstants.dialDiameter,
              height: QiblaUiConstants.dialDiameter,
              decoration: BoxDecoration(
                color: placeholder,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

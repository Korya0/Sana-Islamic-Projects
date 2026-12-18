import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/animations/app_animated_value.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/features/qibla/presentation/constants/qibla_ui_constants.dart';

class QiblaHelpDialog extends StatefulWidget {
  const QiblaHelpDialog({super.key});

  static Future<void> show(BuildContext context) => AppDialog.show(
    context,
    title: context.l10n.qiblaHelpTitle,
    closeTooltip: context.l10n.back,
    content: const QiblaHelpDialog(),
  );

  @override
  State<QiblaHelpDialog> createState() => _QiblaHelpDialogState();
}

class _QiblaHelpDialogState extends State<QiblaHelpDialog> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final steps = [
      (AppIcons.location, l10n.qiblaHelpStepFlat, colors.iconBrand),
      (AppIcons.compass, l10n.qiblaHelpStepRotate, colors.iconBrand),
      (AppIcons.checkCircle, l10n.qiblaHelpStepFacing, colors.successColor),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: QiblaUiConstants.helpPageHeight,
          child: PageView.builder(
            controller: _pageController,
            itemCount: QiblaUiConstants.helpStepCount,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemBuilder: (context, index) {
              final (icon, text, color) = steps[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: AppSpacing.w72,
                      height: AppSpacing.w72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.surfaceSelected,
                      ),
                      child: Icon(icon, size: AppSpacing.icon32, color: color),
                    ),
                    const AppGap(AppSpacing.s16),
                    Text(
                      text,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.font14W500Primary(context),
                      maxLines: AppConstants.max3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const AppGap(AppSpacing.s12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(QiblaUiConstants.helpStepCount, (index) {
            final isActive = index == _currentPage;
            return AppAnimatedValue(
              value: isActive ? AppConstants.p1 : AppConstants.p0,
              duration: AppDurations.ms200,
              builder: (context, t) => Container(
                margin: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
                width: AppSpacing.s8 + (AppSpacing.s12 * t),
                height: AppSpacing.s8,
                decoration: BoxDecoration(
                  color: Color.lerp(colors.dividerColor, colors.iconBrand, t),
                  borderRadius: BorderRadius.circular(AppRadius.r4),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

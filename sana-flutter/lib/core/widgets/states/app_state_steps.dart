import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/animations/app_fade_slide.dart';

// Short instruction lists; callers keep steps short or scroll the parent.
class AppStateSteps extends StatelessWidget {
  const AppStateSteps({super.key, required this.steps, this.animations});

  final List<String> steps;
  final List<Animation<double>>? animations;

  @override
  Widget build(BuildContext context) {
    final animations = this.animations;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++)
          Padding(
            padding: EdgeInsetsDirectional.only(
              bottom: i == steps.length - 1 ? 0 : AppSpacing.s12,
            ),
            child: AppFadeSlide(
              animation: animations != null && i < animations.length
                  ? animations[i]
                  : kAlwaysCompleteAnimation,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _StepBadge(number: i + 1),
                  const AppGap.horizontal(AppSpacing.s12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        top: AppSpacing.s4,
                      ),
                      child: Text(
                        steps[i],
                        style: AppTextStyles.font14W500Secondary(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _StepBadge extends StatelessWidget {
  const _StepBadge({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(
        minWidth: AppSpacing.s24,
        minHeight: AppSpacing.s24,
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: context.colors.iconBrand,
          width: AppSpacing.bw2,
        ),
      ),
      child: Text('$number', style: AppTextStyles.font12W700Brand(context)),
    );
  }
}

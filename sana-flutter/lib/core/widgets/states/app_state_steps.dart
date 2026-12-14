import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/states/app_state_reveal.dart';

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
            child: AppStateReveal(
              animation: animations?[i] ?? kAlwaysCompleteAnimation,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: AppSpacing.s24,
                    height: AppSpacing.s24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: context.colors.iconBrand,
                        width: AppSpacing.bw2,
                      ),
                    ),
                    child: Text(
                      '${i + 1}',
                      style: AppTextStyles.font12W700Brand(context),
                    ),
                  ),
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

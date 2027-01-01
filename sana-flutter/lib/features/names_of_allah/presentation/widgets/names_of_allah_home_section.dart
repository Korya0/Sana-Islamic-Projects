import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_assets.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_card.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_svg_icon.dart';
import 'package:sana/core/widgets/controls/app_arrow_button.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';

class NamesOfAllahHomeSection extends StatelessWidget {
  const NamesOfAllahHomeSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Semantics(
        button: true,
        label: l10n.namesOfAllahTitle,
        child: AppPressable(
          onPressed: () => context.pushNamed(AppRoutes.namesOfAllahName),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.s16,
              end: AppSpacing.s16,
              top: AppSpacing.s16,
              bottom: AppSpacing.s16,
            ),
            child: Row(
              children: [
                AppSvgIcon(
                  AppAssets.asmaaAllah,
                  size: AppSpacing.icon24,
                  color: colors.iconBrand,
                ),
                const AppGap.horizontal(AppSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.namesOfAllahTitle,
                        style: AppTextStyles.font14W700Primary(context),
                        maxLines: AppConstants.max1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const AppGap(AppSpacing.s2),
                      Text(
                        l10n.namesOfAllahSubtitle,
                        style: AppTextStyles.font12W500Secondary(context),
                        maxLines: AppConstants.max1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const AppGap.horizontal(AppSpacing.s8),
                AppArrowIcon(
                  direction: AppArrowDirection.forward,
                  size: AppSpacing.icon20,
                  color: colors.iconNeutral,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_assets.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_svg_icon.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';

class NamesOfAllahHomeSection extends StatelessWidget {
  const NamesOfAllahHomeSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    return Semantics(
      button: true,
      label: l10n.namesOfAllahTitle,
      child: AppPressable(
        onPressed: () => context.pushNamed(AppRoutes.namesOfAllahName),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.s8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppSvgIcon(
                AppAssets.asmaaAllah,
                size: AppSpacing.icon32,
                color: colors.iconBrand,
              ),
              const AppGap(AppSpacing.s8),
              Text(
                l10n.namesOfAllahTitle,
                style: AppTextStyles.font14W700Primary(context),
                textAlign: TextAlign.center,
                maxLines: AppConstants.max1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

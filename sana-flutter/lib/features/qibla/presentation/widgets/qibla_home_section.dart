import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_assets.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_svg_icon.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';

class QiblaHomeSection extends StatelessWidget {
  const QiblaHomeSection({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    return Semantics(
      button: true,
      label: l10n.qiblaHeader,
      child: AppPressable(
        onPressed: onTap,
        child: Column(
          children: [
            AppSvgIcon(
              AppAssets.kaaba,
              size: AppSpacing.icon24,
              color: colors.iconBrand,
            ),
            Text(
              l10n.qiblaHeader,
              style: AppTextStyles.font14W700Primary(context),
              maxLines: AppConstants.max1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

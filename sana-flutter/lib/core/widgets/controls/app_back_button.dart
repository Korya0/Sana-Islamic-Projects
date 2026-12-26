import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_assets.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/app_svg_icon.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';

class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.tooltip, this.onPressed});

  final String? tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final color = IconTheme.of(context).color ?? context.colors.iconPrimary;
    final button = MergeSemantics(
      child: Semantics(
        label: tooltip,
        button: true,
        child: AppPressable(
          onPressed: onPressed,
          child: SizedBox.square(
            dimension: AppSpacing.tap48,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppSvgIcon(
                AppAssets.quranBackArrow,
                size: AppSpacing.icon24,
                color: color,
              ),
            ),
          ),
        ),
      ),
    );
    final message = tooltip;
    return message == null ? button : Tooltip(message: message, child: button);
  }
}

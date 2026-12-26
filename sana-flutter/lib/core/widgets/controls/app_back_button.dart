import 'package:flutter/material.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/controls/app_icon_button.dart';

class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.tooltip, this.onPressed});

  final String? tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    // Mirror the Solar left arrow under RTL so it points toward the start edge
    // while keeping alignment aligned with the screen content.
    return AppIconButton(
      icon: AppIcons.back,
      tooltip: tooltip,
      alignment: AlignmentDirectional.centerStart,
      flipForRtl: true,
      onPressed: onPressed,
    );
  }
}

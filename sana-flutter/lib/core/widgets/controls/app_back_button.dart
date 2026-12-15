import 'package:flutter/material.dart';

import 'package:sana/core/theme/icons/app_icons.dart';

class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.tooltip, this.onPressed});

  final String? tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      icon: const Icon(AppIcons.back),
      onPressed: onPressed,
    );
  }
}

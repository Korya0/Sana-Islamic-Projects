import 'package:flutter/material.dart';

import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/theme/icons/app_icons.dart';

class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.tooltip});

  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      icon: const Icon(AppIcons.back),
      onPressed: context.canPop ? () => context.pop() : null,
    );
  }
}

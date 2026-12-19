import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/controls/app_back_button.dart';

/// Unified top bar for non-sliver feature screens: back button on the start
/// edge, centered title, and an optional trailing action on the end edge.
class AppTopBar extends StatelessWidget {
  const AppTopBar({
    required this.title,
    this.onBackPressed,
    this.backTooltip,
    this.trailing,
    super.key,
  });

  final String title;
  final VoidCallback? onBackPressed;
  final String? backTooltip;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppBackButton(
          tooltip: backTooltip ?? context.l10n.back,
          onPressed:
              onBackPressed ??
              () {
                if (context.canPop) context.pop();
              },
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            maxLines: AppConstants.max1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.font16W700Primary(context),
          ),
        ),
        trailing ?? const SizedBox(width: AppConstants.tap48),
      ],
    );
  }
}

/// Unified pinned sliver app bar for scrollable feature screens: back button,
/// centered title, and optional trailing actions.
class AppSliverAppBar extends StatelessWidget {
  const AppSliverAppBar({
    required this.title,
    this.onBackPressed,
    this.backTooltip,
    this.actions,
    super.key,
  });

  final String title;
  final VoidCallback? onBackPressed;
  final String? backTooltip;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      automaticallyImplyLeading: false,
      leading: AppBackButton(
        tooltip: backTooltip ?? context.l10n.back,
        onPressed:
            onBackPressed ??
            () {
              if (context.canPop) context.pop();
            },
      ),
      title: Text(
        title,
        style: AppTextStyles.font16W700Primary(context),
        maxLines: AppConstants.max1,
        overflow: TextOverflow.ellipsis,
      ),
      actions: actions,
    );
  }
}

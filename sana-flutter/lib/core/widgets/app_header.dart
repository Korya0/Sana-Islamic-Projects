import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/controls/app_back_button.dart';

/// Unified top bar for non-sliver feature screens: the card-colored surface
/// behind the status bar, then back button on the start edge, centered title,
/// and an optional trailing action on the end edge.
class AppTopBar extends StatelessWidget {
  const AppTopBar({
    required this.title,
    this.titleWidget,
    this.onBackPressed,
    this.backTooltip,
    this.trailing,
    super.key,
  });

  final String title;

  /// Replaces the title text (e.g. a search field), keeping the back button
  /// and trailing action in place.
  final Widget? titleWidget;

  final VoidCallback? onBackPressed;
  final String? backTooltip;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.secondaryScaffoldBackgroundColor,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.s16,
            AppSpacing.s4,
            AppSpacing.s16,
            AppSpacing.s4,
          ),
          child: Row(
            children: [
              AppBackButton(
                tooltip: backTooltip ?? context.l10n.back,
                onPressed: _backHandler(context, onBackPressed),
              ),
              Expanded(child: titleWidget ?? _HeaderTitle(title)),
              trailing ?? const SizedBox(width: AppSpacing.tap48),
            ],
          ),
        ),
      ),
    );
  }
}

/// Unified pinned sliver app bar for scrollable feature screens: back button,
/// centered title, and optional trailing actions. Its background is the card
/// color so it reads as one surface with the content cards.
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
      backgroundColor: context.colors.secondaryScaffoldBackgroundColor,
      surfaceTintColor: AppColorsCommon.transparent,
      elevation: AppConstants.p0,
      scrolledUnderElevation: AppConstants.p0,
      centerTitle: true,
      leading: AppBackButton(
        tooltip: backTooltip ?? context.l10n.back,
        onPressed: _backHandler(context, onBackPressed),
      ),
      title: _HeaderTitle(title),
      actions: actions,
    );
  }
}

/// Shared title treatment of both app bars.
class _HeaderTitle extends StatelessWidget {
  const _HeaderTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      textAlign: TextAlign.center,
      maxLines: AppConstants.max1,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyles.font16W700Primary(context),
    );
  }
}

VoidCallback _backHandler(BuildContext context, VoidCallback? onBackPressed) {
  return onBackPressed ??
      () {
        if (context.canPop) context.pop();
      };
}

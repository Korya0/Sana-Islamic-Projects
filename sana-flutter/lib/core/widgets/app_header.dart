import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/controls/app_arrow_button.dart';

/// Unified application [AppBar] for feature screens: inherits directly from
/// Flutter's [AppBar] with unified height (`kToolbarHeight` = 56), horizontal
/// padding (`AppSpacing.s16`), card-colored surface (via `AppTheme.appBarTheme`),
/// back button on the start edge, centered title (or custom [titleWidget]),
/// and an optional [trailing] action on the end edge.
class AppTopBar extends AppBar {
  AppTopBar({
    required String title,
    Widget? titleWidget,
    VoidCallback? onBackPressed,
    String? backTooltip,
    Widget? trailing,
    super.key,
  }) : super(
         automaticallyImplyLeading: false,
         surfaceTintColor: AppColorsCommon.transparent,
         elevation: AppConstants.zero,
         scrolledUnderElevation: AppConstants.zero,
         centerTitle: true,
         toolbarHeight: kToolbarHeight,
         titleSpacing: AppConstants.zero,
         leadingWidth: AppSpacing.s16 + AppSpacing.tap48,
         leading: _AppTopBarLeading(
           backTooltip: backTooltip,
           onBackPressed: onBackPressed,
         ),
         title: titleWidget ?? _HeaderTitle(title),
         actions: trailing == null
             ? null
             : [
                 Padding(
                   padding: const EdgeInsetsDirectional.only(
                     end: AppSpacing.s16,
                   ),
                   child: Center(child: trailing),
                 ),
               ],
       );
}

class _AppTopBarLeading extends StatelessWidget {
  const _AppTopBarLeading({this.backTooltip, this.onBackPressed});

  final String? backTooltip;
  final VoidCallback? onBackPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: AppSpacing.s16),
      child: AppArrowButton(
        tooltip: backTooltip ?? context.l10n.back,
        onPressed: _backHandler(context, onBackPressed),
      ),
    );
  }
}

/// Shared title treatment for [AppTopBar].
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

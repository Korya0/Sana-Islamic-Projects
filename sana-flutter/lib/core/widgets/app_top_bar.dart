import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/controls/app_arrow_button.dart';

/// Unified app top bar:
/// - back arrow at start (when navigation is available / explicitly enabled)
/// - centered title
/// - optional trailing/action widgets
class AppTopBar extends AppBar {
  AppTopBar({
    required String title,
    Widget? titleWidget,
    VoidCallback? onBackPressed,
    String? backTooltip,
    bool showBack = true,
    Widget? trailing,
    List<Widget>? actions,
    super.key,
  }) : super(
         automaticallyImplyLeading: false,
         surfaceTintColor: AppColorsCommon.transparent,
         elevation: AppConstants.zero,
         scrolledUnderElevation: AppConstants.zero,
         centerTitle: true,
         toolbarHeight: kToolbarHeight,
         titleSpacing: AppConstants.zero,
         leadingWidth: showBack ? AppSpacing.s16 + AppSpacing.tap48 : 0,
         leading: showBack
             ? _AppTopBarLeading(
                 backTooltip: backTooltip,
                 onBackPressed: onBackPressed,
               )
             : null,
         title: titleWidget ?? _HeaderTitle(title),
         actions: _resolveActions(trailing: trailing, actions: actions),
       );
}

List<Widget>? _resolveActions({
  required Widget? trailing,
  required List<Widget>? actions,
}) {
  final resolved = <Widget>[
    ...?actions,
    ?trailing,
  ];
  if (resolved.isEmpty) return null;
  return [
    ...resolved.map(
      (action) => Padding(
        padding: const EdgeInsetsDirectional.only(end: AppSpacing.s16),
        child: Center(child: action),
      ),
    ),
  ];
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
        onPressed: _resolveBackHandler(context, onBackPressed),
        color: context.colors.textPrimary,
      ),
    );
  }
}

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

VoidCallback _resolveBackHandler(
  BuildContext context,
  VoidCallback? onBackPressed,
) {
  if (onBackPressed != null) return onBackPressed;
  if (context.canPop) return () => context.pop();
  // For deep-link/notification entries with no back stack: return home.
  return () => context.popOrHome();
}

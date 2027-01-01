import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_assets.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_svg_icon.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';

/// Direction for [AppArrowIcon] / [AppArrowButton].
///
/// [back] keeps the base arrow as-is. [forward] flips it horizontally.
/// [up] and [down] rotate it a quarter turn.
enum AppArrowDirection { back, forward, up, down }

/// Main arrow visual used across the app (default asset: back arrow).
///
/// Use this for decorative/directional arrows. For tappable arrows use
/// [AppArrowButton].
class AppArrowIcon extends StatelessWidget {
  const AppArrowIcon({
    super.key,
    this.direction = AppArrowDirection.back,
    this.size = AppSpacing.icon24,
    this.color,
    this.assetPath = AppAssets.quranBackArrow,
    this.matchTextDirection = false,
  });

  final AppArrowDirection direction;
  final double size;
  final Color? color;

  /// SVG asset path. Defaults to the app's main arrow asset.
  final String assetPath;

  /// When true, flips horizontally in RTL (useful for start/back semantics).
  final bool matchTextDirection;

  @override
  Widget build(BuildContext context) {
    Widget icon = AppSvgIcon(assetPath, size: size, color: color);

    final flipX =
        direction == AppArrowDirection.forward ||
        (matchTextDirection &&
            direction == AppArrowDirection.back &&
            context.directionality == TextDirection.rtl);

    if (flipX) {
      icon = Transform.flip(flipX: true, child: icon);
    }

    final quarterTurns = switch (direction) {
      AppArrowDirection.up => -1,
      AppArrowDirection.down => 1,
      AppArrowDirection.back || AppArrowDirection.forward => 0,
    };

    if (quarterTurns != 0) {
      icon = Transform.rotate(angle: quarterTurns * (math.pi / 2), child: icon);
    }

    return icon;
  }
}

/// Tappable arrow button (48x48 target) built on [AppPressable].
///
/// Default direction is [AppArrowDirection.back] for app-bar/navigation back.
class AppArrowButton extends StatelessWidget {
  const AppArrowButton({
    super.key,
    this.onPressed,
    this.direction = AppArrowDirection.back,
    this.tooltip,
    this.semanticLabel,
    this.color,
    this.size = AppSpacing.icon24,
    this.alignment = AlignmentDirectional.centerStart,
    this.assetPath = AppAssets.quranBackArrow,
    this.matchTextDirection = false,
  });

  final VoidCallback? onPressed;
  final AppArrowDirection direction;
  final String? tooltip;
  final String? semanticLabel;
  final Color? color;
  final double size;
  final AlignmentGeometry alignment;
  final String assetPath;
  final bool matchTextDirection;

  @override
  Widget build(BuildContext context) {
    final resolvedColor = color ?? context.colors.iconPrimary;
    final button = MergeSemantics(
      child: Semantics(
        label: semanticLabel ?? tooltip,
        button: true,
        child: AppPressable(
          onPressed: onPressed,
          child: SizedBox.square(
            dimension: AppSpacing.tap48,
            child: Align(
              alignment: alignment,
              child: AppArrowIcon(
                direction: direction,
                size: size,
                color: resolvedColor,
                assetPath: assetPath,
                matchTextDirection: matchTextDirection,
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

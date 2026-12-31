import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';

/// Icon-only control built on [AppPressable], the app's only tap widget:
/// a 48x48 target with an optional tooltip and a screen-reader label.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.semanticLabel,
    this.color,
    this.size = AppSpacing.icon24,
    this.alignment = Alignment.center,
    this.flipForRtl = false,
    super.key,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final String? semanticLabel;
  final Color? color;
  final double size;

  /// Mirrors the glyph horizontally when the ambient directionality is RTL.
  final bool flipForRtl;

  /// Where the glyph sits inside the 48x48 target. Edge controls use the
  /// start/end alignment so the icon optically lines up with the screen
  /// content while the tap area stays 48.
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final glyph = Icon(icon, size: size, color: color);
    final mirroredGlyph =
        flipForRtl && context.directionality == TextDirection.rtl
        ? Transform.flip(flipX: true, child: glyph)
        : glyph;
    final button = MergeSemantics(
      child: Semantics(
        label: semanticLabel ?? tooltip,
        button: true,
        child: AppPressable(
          onPressed: onPressed,
          child: SizedBox.square(
            dimension: AppSpacing.tap48,
            child: Align(alignment: alignment, child: mirroredGlyph),
          ),
        ),
      ),
    );
    final message = tooltip;
    return message == null ? button : Tooltip(message: message, child: button);
  }
}

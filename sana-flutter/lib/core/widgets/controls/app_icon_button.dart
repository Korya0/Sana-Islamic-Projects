import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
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
    super.key,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final String? semanticLabel;
  final Color? color;
  final double size;

  /// Where the glyph sits inside the 48x48 target. Edge controls use the
  /// start/end alignment so the icon optically lines up with the screen
  /// content while the tap area stays 48.
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final button = MergeSemantics(
      child: Semantics(
        label: semanticLabel ?? tooltip,
        button: true,
        child: AppPressable(
          onPressed: onPressed,
          child: SizedBox.square(
            dimension: AppConstants.tap48,
            child: Align(
              alignment: alignment,
              child: Icon(icon, size: size, color: color),
            ),
          ),
        ),
      ),
    );
    final message = tooltip;
    return message == null ? button : Tooltip(message: message, child: button);
  }
}

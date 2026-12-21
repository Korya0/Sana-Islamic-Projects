import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';

/// 48x48 icon action used inside the adhkar counter pills (decrement,
/// reset, copy, audio...).
class AdhkarCounterButton extends StatelessWidget {
  const AdhkarCounterButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.size = AppSpacing.icon16,
    this.iconAlignment = Alignment.center,
    this.isDanger = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final double size;

  /// Where the glyph sits in the 48 target: edge actions align to the card's
  /// inner padding without shrinking the target.
  final AlignmentGeometry iconAlignment;

  /// Destructive actions (delete) render in the error color.
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: AppPressable(
        onPressed: onPressed,
        child: SizedBox.square(
          dimension: AppSpacing.tap48,
          child: Align(
            alignment: iconAlignment,
            child: Icon(
              icon,
              size: size,
              color: onPressed == null
                  ? context.colors.iconDisabled
                  : isDanger
                  ? context.colors.errorText
                  : context.colors.iconNeutral,
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/widgets/animations/app_animated_opacity.dart';

// Only tap target in features. Press feedback is a fade (the element
// dims while pressed, like the app buttons' pressed state) — no ink
// splash spreading around the element.
class AppPressable extends StatefulWidget {
  const AppPressable({
    super.key,
    required this.child,
    this.onPressed,
    this.onLongPress,
    this.shrinkWrap = true,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;

  /// When true (default), the pressable sizes to its child. Set false to let
  /// it fill the parent's constraints (e.g. inside [Expanded]).
  final bool shrinkWrap;

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable> {
  bool _pressed = false;
  int _activePointers = 0;

  bool get _enabled => widget.onPressed != null || widget.onLongPress != null;

  @override
  void didUpdateWidget(covariant AppPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled && (_pressed || _activePointers != 0)) {
      _activePointers = 0;
      _pressed = false;
    }
  }

  void _setPressed(bool pressed) {
    if (!_enabled || _pressed == pressed) return;
    setState(() => _pressed = pressed);
  }

  void _handlePointerDown(PointerDownEvent event) {
    _activePointers++;
    if (_activePointers == 1) _setPressed(true);
  }

  void _handlePointerRelease(PointerEvent event) {
    if (_activePointers == 0) return;
    _activePointers--;
    if (_activePointers == 0) _setPressed(false);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: _enabled ? _handlePointerDown : null,
      onPointerUp: _handlePointerRelease,
      onPointerCancel: _handlePointerRelease,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onPressed,
        onLongPress: widget.onLongPress,
        // Every pressable offers at least a 48x48 tap area (ui.md); the
        // visual child stays centered at its own size.
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: AppSpacing.tap48,
            minHeight: AppSpacing.tap48,
          ),
          child: Center(
            widthFactor: widget.shrinkWrap ? AppConstants.one : null,
            heightFactor: widget.shrinkWrap ? AppConstants.one : null,
            child: Semantics(
              button: true,
              enabled: _enabled,
              child: AppAnimatedOpacity(
                opacity: !_enabled
                    ? AppConstants.opacity40
                    : _pressed
                    ? AppConstants.pressOpacity06
                    : AppConstants.one,
                duration: AppDurations.ms100,
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

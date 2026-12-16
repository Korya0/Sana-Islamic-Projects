import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';

// Only tap target in features. Press feedback is a fade (the element
// dims while pressed, like the app buttons' pressed state) — no ink
// splash spreading around the element.
class AppPressable extends StatefulWidget {
  const AppPressable({super.key, required this.child, this.onPressed});

  final Widget child;
  final VoidCallback? onPressed;

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null;

  void _setPressed(bool pressed) {
    if (!_enabled || _pressed == pressed) return;
    setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: _enabled ? (_) => _setPressed(true) : null,
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onPressed,
        child: Semantics(
          button: true,
          enabled: _enabled,
          child: AnimatedOpacity(
            opacity: _pressed ? AppConstants.pressOpacity06 : 1,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppDurations.ms100,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

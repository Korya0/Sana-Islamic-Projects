import 'package:flutter/material.dart';

import 'package:sana/core/utils/extensions/context_extensions.dart';

/// Hosts an [AnimationController] inside the animations source folder so feature
/// widgets can drive custom motion without owning controller lifecycle.
class AppMotionControllerBuilder extends StatefulWidget {
  const AppMotionControllerBuilder({
    required this.duration,
    required this.builder,
    this.curve,
    this.onTick,
    super.key,
  });

  final Duration duration;
  final Curve? curve;
  final VoidCallback? onTick;
  final Widget Function(
    BuildContext context,
    AnimationController controller,
    Animation<double> animation,
    Widget? child,
  )
  builder;

  @override
  State<AppMotionControllerBuilder> createState() =>
      _AppMotionControllerBuilderState();
}

class _AppMotionControllerBuilderState extends State<AppMotionControllerBuilder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _animation = _curved(_controller);
    final onTick = widget.onTick;
    if (onTick != null) _controller.addListener(onTick);
  }

  @override
  void didUpdateWidget(covariant AppMotionControllerBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
    if (oldWidget.curve != widget.curve) {
      _animation = _curved(_controller);
    }
    if (oldWidget.onTick != widget.onTick) {
      final oldTick = oldWidget.onTick;
      if (oldTick != null) _controller.removeListener(oldTick);
      final newTick = widget.onTick;
      if (newTick != null) _controller.addListener(newTick);
    }
  }

  @override
  void dispose() {
    final onTick = widget.onTick;
    if (onTick != null) _controller.removeListener(onTick);
    _controller.dispose();
    super.dispose();
  }

  Animation<double> _curved(AnimationController controller) {
    final curve = widget.curve;
    if (curve == null) return controller;
    return CurvedAnimation(parent: controller, curve: curve);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = context.shouldReduceMotion;
    final targetDuration = reduceMotion ? Duration.zero : widget.duration;
    if (_controller.duration != targetDuration) {
      _controller.duration = targetDuration;
    }
    return widget.builder(context, _controller, _animation, null);
  }
}

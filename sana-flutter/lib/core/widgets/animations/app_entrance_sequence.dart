import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/extensions/context_extensions.dart';

class AppEntranceAnimations {
  const AppEntranceAnimations({
    required this.header,
    required this.icon,
    required this.steps,
    required this.button,
    required this.inline,
  });

  final Animation<double> header;
  final Animation<double> icon;
  final List<Animation<double>> steps;
  final Animation<double> button;
  final Animation<double> inline;
}

class AppEntranceSequence extends StatefulWidget {
  const AppEntranceSequence({
    super.key,
    required this.stepCount,
    required this.hasButton,
    required this.animated,
    required this.inline,
    required this.builder,
  });

  final int stepCount;
  final bool hasButton;
  final bool animated;
  final bool inline;
  final Widget Function(BuildContext context, AppEntranceAnimations animations)
  builder;

  @override
  State<AppEntranceSequence> createState() => _AppEntranceSequenceState();
}

class _AppEntranceSequenceState extends State<AppEntranceSequence>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final AppEntranceAnimations _animations;
  bool _started = false;

  Animation<double> _window(int startMs, int endMs, Curve curve, int totalMs) {
    return CurvedAnimation(
      parent: _controller,
      curve: Interval(startMs / totalMs, endMs / totalMs, curve: curve),
    );
  }

  @override
  void initState() {
    super.initState();
    final count = widget.stepCount;
    final headerMs = AppDurations.ms300.inMilliseconds;
    final stepStartMs = AppDurations.ms100.inMilliseconds;
    final stepStaggerMs = AppDurations.ms50.inMilliseconds;
    final stepDurationMs = AppDurations.ms200.inMilliseconds;
    final buttonDurationMs = AppDurations.ms200.inMilliseconds;
    final inlineDurationMs = AppDurations.ms200.inMilliseconds;
    final stepsEnd = count == 0
        ? headerMs
        : stepStartMs + (count - 1) * stepStaggerMs + stepDurationMs;
    final totalMs = widget.inline
        ? inlineDurationMs
        : widget.hasButton
        ? stepsEnd + buttonDurationMs
        : stepsEnd;
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: totalMs),
    );

    final animated = widget.animated;
    final complete = kAlwaysCompleteAnimation;
    _animations = AppEntranceAnimations(
      header: animated
          ? _window(0, headerMs, Curves.easeOut, totalMs)
          : complete,
      icon: animated
          ? _window(0, headerMs, Curves.easeOutBack, totalMs)
          : complete,
      steps: [
        for (var i = 0; i < count; i++)
          animated
              ? _window(
                  stepStartMs + i * stepStaggerMs,
                  stepStartMs + i * stepStaggerMs + stepDurationMs,
                  Curves.easeOut,
                  totalMs,
                )
              : complete,
      ],
      button: animated
          ? _window(
              stepsEnd,
              stepsEnd + buttonDurationMs,
              Curves.easeOut,
              totalMs,
            )
          : complete,
      inline: widget.inline
          ? _window(0, inlineDurationMs, Curves.easeOut, totalMs)
          : complete,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (context.shouldReduceMotion || !(widget.animated || widget.inline)) {
      _controller.value = AppConstants.p1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _animations);
}

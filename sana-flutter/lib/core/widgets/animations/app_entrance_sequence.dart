import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_curves.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';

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
  late AppEntranceAnimations _animations;
  bool _started = false;

  Animation<double> _window(int startMs, int endMs, Curve curve, int totalMs) {
    return CurvedAnimation(
      parent: _controller,
      curve: Interval(startMs / totalMs, endMs / totalMs, curve: curve),
    );
  }

  int get _totalMs {
    final headerMs = AppDurations.ms300.inMilliseconds;
    final stepStartMs = AppDurations.ms100.inMilliseconds;
    final stepStaggerMs = AppDurations.ms50.inMilliseconds;
    final stepDurationMs = AppDurations.ms200.inMilliseconds;
    final buttonDurationMs = AppDurations.ms200.inMilliseconds;
    final inlineDurationMs = AppDurations.ms200.inMilliseconds;
    final stepsEnd = widget.stepCount == 0
        ? headerMs
        : stepStartMs + (widget.stepCount - 1) * stepStaggerMs + stepDurationMs;
    return widget.inline
        ? inlineDurationMs
        : widget.hasButton
        ? stepsEnd + buttonDurationMs
        : stepsEnd;
  }

  AppEntranceAnimations _buildAnimations() {
    final totalMs = _totalMs;
    final headerMs = AppDurations.ms300.inMilliseconds;
    final stepStartMs = AppDurations.ms100.inMilliseconds;
    final stepStaggerMs = AppDurations.ms50.inMilliseconds;
    final stepDurationMs = AppDurations.ms200.inMilliseconds;
    final buttonDurationMs = AppDurations.ms200.inMilliseconds;
    final inlineDurationMs = AppDurations.ms200.inMilliseconds;
    final stepsEnd = widget.stepCount == 0
        ? headerMs
        : stepStartMs + (widget.stepCount - 1) * stepStaggerMs + stepDurationMs;
    final animated = widget.animated;
    final complete = kAlwaysCompleteAnimation;
    return AppEntranceAnimations(
      header: animated
          ? _window(0, headerMs, AppCurves.easeOut, totalMs)
          : complete,
      icon: animated
          ? _window(0, headerMs, AppCurves.easeOutBack, totalMs)
          : complete,
      steps: [
        for (var i = 0; i < widget.stepCount; i++)
          animated
              ? _window(
                  stepStartMs + i * stepStaggerMs,
                  stepStartMs + i * stepStaggerMs + stepDurationMs,
                  AppCurves.easeOut,
                  totalMs,
                )
              : complete,
      ],
      button: animated
          ? _window(
              stepsEnd,
              stepsEnd + buttonDurationMs,
              AppCurves.easeOut,
              totalMs,
            )
          : complete,
      inline: widget.inline
          ? _window(0, inlineDurationMs, AppCurves.easeOut, totalMs)
          : complete,
    );
  }

  void _begin() {
    if (_started) return;
    _started = true;
    if (context.shouldReduceMotion || !(widget.animated || widget.inline)) {
      _controller.value = AppConstants.one;
    } else {
      _controller.forward();
    }
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _totalMs),
    );
    _animations = _buildAnimations();
  }

  @override
  void didUpdateWidget(covariant AppEntranceSequence oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stepCount != widget.stepCount ||
        oldWidget.hasButton != widget.hasButton ||
        oldWidget.animated != widget.animated ||
        oldWidget.inline != widget.inline) {
      _controller
        ..duration = Duration(milliseconds: _totalMs)
        ..value = AppConstants.zero;
      _animations = _buildAnimations();
      _started = false;
      _begin();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _begin();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _animations);
}
